#!/usr/bin/env python3
"""Lab09 pkt 4.3 orchestration via UTM guest agent (utmctl exec/file).
Settings: 1 AES-256-GCM/SHA512, 2 AES-128-CBC/SHA1, 3 DES-EDE-CBC/MD5, 4 DES-CBC/MD5
File: /home/konrad/Desktop/FILES/ubuntu.iso on Ubuntu B -> netcat via VPN -> Ubuntu A
"""
import subprocess, sys, os, json, pathlib

K="E9853E12-EA7A-479E-8AC0-F1E2257317FC"
A="63BF9392-9535-4D5B-85FF-0A4520B797AC"
B="CD7CEC65-0BCD-42F3-8C42-E91B220FFA73"
SETTINGS={1:("AES-256-GCM","SHA512"),2:("AES-128-CBC","SHA1"),3:("DES-EDE-CBC","MD5"),4:("DES-CBC","MD5")}
ROOT=pathlib.Path(__file__).resolve().parent

def guest(vm, script, timeout=120):
    return subprocess.run(["utmctl","exec",vm,"--cmd","bash","-c",script],capture_output=True,text=True,timeout=timeout)
def show(vm, script, timeout=120, label=""):
    r=guest(vm,script,timeout)
    out=(r.stdout or "")+(r.stderr or "")
    print(f"--- {label} rc={r.returncode} ---\n{out}", flush=True)
    return out
def push(vm, remote, content):
    if isinstance(content,str): content=content.encode()
    r=subprocess.run(["utmctl","file","push",vm,remote],input=content,capture_output=True,timeout=120)
    print(f"push {remote} rc={r.returncode} {r.stderr.decode(errors='replace')[:500]}",flush=True)
    if r.returncode!=0: raise RuntimeError(f"push failed {remote}: {r.stderr}")
def pull_text(vm, remote):
    r=subprocess.run(["utmctl","file","pull",vm,remote],capture_output=True,timeout=120)
    if r.returncode!=0: raise RuntimeError(f"pull failed {remote}: {r.stderr[:500]}")
    return r.stdout.decode(errors="replace")
def pull_bytes(vm, remote, local):
    r=subprocess.run(["utmctl","file","pull",vm,remote],capture_output=True,timeout=180)
    if r.returncode!=0: raise RuntimeError(f"pull failed {remote}: {r.stderr[:500]}")
    pathlib.Path(local).write_bytes(r.stdout)
    print(f"pulled {remote} -> {local} ({len(r.stdout)} B)",flush=True)

SERVER_TMPL="""port 1194
proto udp
dev tun
topology subnet
server 10.88.88.0 255.255.255.0
ca /etc/openvpn/server/ca.crt
cert /etc/openvpn/server/kali-vpn-server.crt
key /etc/openvpn/server/kali-vpn-server.key
dh none
tls-crypt-v2 /etc/openvpn/server/tc2-server.key
tls-version-min 1.2
data-ciphers {cipher}
auth {auth}
providers legacy default
client-to-client
keepalive 10 120
user nobody
group nogroup
persist-tun
status /var/log/openvpn/lab09-status.log
status-version 3
disable-dco
verb 3
explicit-exit-notify 1
"""
def client_cfg(who,cipher,auth):
    tmpl="""client
dev tun
proto udp
remote 192.168.64.4 1194
nobind
persist-tun
ca /home/konrad/Desktop/VPN/{who}/ca.crt
cert /home/konrad/Desktop/VPN/{who}/{who}.crt
key /home/konrad/Desktop/VPN/{who}/{who}.key
tls-crypt-v2 /home/konrad/Desktop/VPN/{who}/{who}-tc2.key
remote-cert-tls server
verify-x509-name kali-vpn-server name
tls-version-min 1.2
data-ciphers {cipher}
auth {auth}
providers legacy default
disable-dco
verb 3
"""
    return tmpl.format(who=who,cipher=cipher,auth=auth)

SENDER="""import subprocess,time,json,sys,os
src='/home/konrad/Desktop/FILES/ubuntu.iso'
setting=int(sys.argv[1]); cipher=sys.argv[2]; auth=sys.argv[3]
size=os.path.getsize(src)
t0=time.perf_counter()
with open(src,'rb') as f:
    p=subprocess.run(['nc','-N','10.88.88.2','7777'],stdin=f)
elapsed=time.perf_counter()-t0
result={'setting':setting,'cipher':cipher,'auth_config':auth,'file':'ubuntu.iso','bytes':size,'seconds':elapsed,'MiB_per_s':size/elapsed/1048576,'Mbit_per_s':size*8/elapsed/1000000,'exit_code':p.returncode}
out='/home/konrad/lab09/transfer-setting'+str(setting)+'.json'
json.dump(result,open(out,'w'),indent=2)
print(json.dumps(result,indent=2),flush=True)
"""

def prep_iso():
    show(B,"ls -lh /home/konrad/Desktop/FILES/; cat /home/konrad/lab09/iso-download.done; file /home/konrad/Desktop/FILES/ubuntu.iso; sha256sum /home/konrad/Desktop/FILES/ubuntu.iso; grep ubuntu-16.04.7-server-amd64.iso /home/konrad/Desktop/FILES/SHA256SUMS-16.04.7; stat -c '%s %n' /home/konrad/Desktop/FILES/ubuntu.iso",label="iso-verify")
    show(B,"mkdir -p /home/konrad/lab09/archive; if [ -f /home/konrad/Desktop/FILES/transfer-900MiB.bin ]; then mv /home/konrad/Desktop/FILES/transfer-900MiB.bin /home/konrad/lab09/archive/transfer-900MiB.bin.random-not-used; fi; chown -R konrad:konrad /home/konrad/lab09 /home/konrad/Desktop/FILES 2>/dev/null; chmod 644 /home/konrad/Desktop/FILES/ubuntu.iso; ls -lh /home/konrad/Desktop/FILES/ /home/konrad/lab09/archive/",label="move-random-B")
    show(A,"mkdir -p /home/konrad/lab09/archive; if [ -f /home/konrad/lab09/received-900MiB.bin ]; then mv /home/konrad/lab09/received-900MiB.bin /home/konrad/lab09/archive/received-900MiB.bin.random-not-used; fi; chown -R konrad:konrad /home/konrad/lab09 2>/dev/null; ls -lh /home/konrad/lab09/archive/ 2>/dev/null",label="move-random-A")

def configs(n):
    cipher,auth=SETTINGS[n]
    server=SERVER_TMPL.format(cipher=cipher,auth=auth)
    push(K,f"/etc/openvpn/server/lab09-setting{n}.conf",server)
    (ROOT/"texts").mkdir(exist_ok=True)
    (ROOT/f"texts/setting{n}-server.conf").write_text(server)
    for vm,who,label in [(A,"clientA","a"),(B,"clientB","b")]:
        cfg=client_cfg(who,cipher,auth)
        d=f"/home/konrad/Desktop/VPN/{who}"
        show(vm,f"cp -n {d}/client.ovpn {d}/client.ovpn.orig-aes256-backup 2>/dev/null; ls -l {d}",label=f"backup-{label}")
        push(vm,f"{d}/client.ovpn",cfg)
        (ROOT/f"texts/setting{n}-ubuntu-{label}.ovpn").write_text(cfg)
        show(vm,f"cat {d}/client.ovpn",label=f"client-{label}-setting{n}")
    show(K,f"cat /etc/openvpn/server/lab09-setting{n}.conf",label="server-cfg")

def kill_openvpn():
    for vm,label in [(K,"kali"),(A,"A"),(B,"B")]:
        show(vm,"pkill -x openvpn || true; sleep 1; ps aux | grep -w openvpn | grep -v grep || echo no-openvpn; ip -brief address | grep tun0 || echo no-tun0",label=f"kill-{label}")

def start(n):
    kill_openvpn()
    show(K,f"mkdir -p /var/log/openvpn; nohup openvpn --config /etc/openvpn/server/lab09-setting{n}.conf > /var/log/openvpn/lab09-setting{n}-server.log 2>&1 & echo started $!; sleep 3; tail -n 30 /var/log/openvpn/lab09-setting{n}-server.log; ss -lunp | grep 1194 || true",label="server-start")
    for vm,who,label in [(A,"clientA","A"),(B,"clientB","B")]:
        show(vm,f"nohup openvpn --config /home/konrad/Desktop/VPN/{who}/client.ovpn > /home/konrad/lab09/openvpn-setting{n}.log 2>&1 & echo started $!; sleep 2; tail -n 5 /home/konrad/lab09/openvpn-setting{n}.log",label=f"client{label}-start")

def verify(n, tries=40):
    cipher,auth=SETTINGS[n]
    okA=okB=False
    for i in range(tries):
        outA=show(A,f"grep -E \"Data Channel:|Initialization Sequence|Exiting due\" /home/konrad/lab09/openvpn-setting{n}.log | tail -n 5; ip -brief address | grep tun0 || true",label=f"verifyA-{i}")
        outB=show(B,f"grep -E \"Data Channel:|Initialization Sequence|Exiting due\" /home/konrad/lab09/openvpn-setting{n}.log | tail -n 5; ip -brief address | grep tun0 || true",label=f"verifyB-{i}")
        okA=("Data Channel: cipher '"+cipher+"'") in outA and "Initialization Sequence Completed" in outA
        okB=("Data Channel: cipher '"+cipher+"'") in outB and "Initialization Sequence Completed" in outB
        fatalA="Exiting due to fatal error" in outA; fatalB="Exiting due to fatal error" in outB
        print(f"try {i} okA={okA} okB={okB} fatalA={fatalA} fatalB={fatalB}",flush=True)
        if okA and okB: break
        if fatalA or fatalB:
            show(A,f"tail -n 60 /home/konrad/lab09/openvpn-setting{n}.log",label="fatalA-log")
            show(B,f"tail -n 60 /home/konrad/lab09/openvpn-setting{n}.log",label="fatalB-log")
            show(K,f"tail -n 60 /var/log/openvpn/lab09-setting{n}-server.log",label="fatalK-log")
            raise RuntimeError("fatal openvpn error")
    if not (okA and okB):
        show(K,f"tail -n 80 /var/log/openvpn/lab09-setting{n}-server.log",label="timeoutK")
        raise RuntimeError("verify timeout")
    show(K,"cat /var/log/openvpn/lab09-status.log 2>/dev/null || echo no-status-yet",label="server-status")
    show(B,"ping -c 3 -W 2 10.88.88.2; ping -c 2 -W 2 10.88.88.1",label="ping-smoke-B")
    show(A,"ping -c 3 -W 2 10.88.88.3",label="ping-smoke-A")

def transfer(n):
    cipher,auth=SETTINGS[n]
    push(B,"/home/konrad/lab09/send-timed.py",SENDER)
    show(A,f"rm -f /home/konrad/lab09/received-ubuntu.iso.setting{n} /home/konrad/lab09/capture-setting{n}.pcap; nohup nc -l -p 7777 > /home/konrad/lab09/received-ubuntu.iso.setting{n} 2>/home/konrad/lab09/nc-recv-setting{n}.log & echo $! > /home/konrad/lab09/nc-recv-setting{n}.pid; sleep 1; ss -ltnp | grep 7777; cat /home/konrad/lab09/nc-recv-setting{n}.pid",label="receiver-start")
    show(A,f"nohup tcpdump -i enp0s1 -c 300 -s 256 -w /home/konrad/lab09/capture-setting{n}.pcap 'udp port 1194' > /home/konrad/lab09/tcpdump-setting{n}.log 2>&1 & echo tcpdump_started; sleep 1; cat /home/konrad/lab09/tcpdump-setting{n}.log",label="tcpdump-start")
    show(B,f"rm -f /home/konrad/lab09/transfer-setting{n}.json; nohup python3 /home/konrad/lab09/send-timed.py {n} {cipher} {auth} > /home/konrad/lab09/transfer-setting{n}.log 2>&1 & echo sender_started $!",label="sender-start")
    done=False
    for i in range(1500):
        out=show(B,f"if [ -f /home/konrad/lab09/transfer-setting{n}.json ]; then echo DONE_JSON; cat /home/konrad/lab09/transfer-setting{n}.json; elif [ -f /home/konrad/lab09/transfer-setting{n}.log ]; then echo RUNNING; tail -n 3 /home/konrad/lab09/transfer-setting{n}.log; fi",label=f"poll-send-{i}")
        if "DONE_JSON" in out:
            done=True; break
        show(A,f"ls -l /home/konrad/lab09/received-ubuntu.iso.setting{n} 2>/dev/null; ss -ltn | grep 7777 || echo receiver-gone",label=f"poll-recv-{i}")
    if not done: raise RuntimeError("transfer timeout")
    for i in range(30):
        out=show(A,f"pid=$(cat /home/konrad/lab09/nc-recv-setting{n}.pid); if kill -0 $pid 2>/dev/null; then echo recv-running; else echo recv-done; fi; pgrep -a tcpdump || echo tcpdump-done; ls -lh /home/konrad/lab09/received-ubuntu.iso.setting{n} /home/konrad/lab09/capture-setting{n}.pcap 2>/dev/null",label=f"wait-recv-{i}")
        if "recv-done" in out and "tcpdump-done" in out: break
    show(A,f"ls -l /home/konrad/lab09/received-ubuntu.iso.setting{n}; sha256sum /home/konrad/lab09/received-ubuntu.iso.setting{n} | tee /home/konrad/lab09/received-setting{n}.sha256",label="recv-hash")
    show(B,f"sha256sum /home/konrad/Desktop/FILES/ubuntu.iso | tee /home/konrad/lab09/source-setting{n}.sha256; cat /home/konrad/lab09/transfer-setting{n}.log",label="src-hash")
    collect(n)

def collect(n):
    (ROOT/"texts").mkdir(exist_ok=True); (ROOT/"captures").mkdir(exist_ok=True)
    jobs=[(A,f"/home/konrad/lab09/openvpn-setting{n}.log",ROOT/f"texts/setting{n}-openvpn-ubuntu-a.log"),
          (B,f"/home/konrad/lab09/openvpn-setting{n}.log",ROOT/f"texts/setting{n}-openvpn-ubuntu-b.log"),
          (K,f"/var/log/openvpn/lab09-setting{n}-server.log",ROOT/f"texts/setting{n}-openvpn-server.log"),
          (K,"/var/log/openvpn/lab09-status.log",ROOT/f"texts/setting{n}-server-status.tsv"),
          (B,f"/home/konrad/lab09/transfer-setting{n}.json",ROOT/f"texts/setting{n}-transfer.json"),
          (B,f"/home/konrad/lab09/source-setting{n}.sha256",ROOT/f"texts/setting{n}-source.sha256"),
          (A,f"/home/konrad/lab09/received-setting{n}.sha256",ROOT/f"texts/setting{n}-received.sha256")]
    for vm,remote,local in jobs:
        try:
            txt=pull_text(vm,remote); local.write_text(txt); print(f"collected {local} {len(txt)}B",flush=True)
        except Exception as e: print(f"collect failed {remote}: {e}",flush=True)
    try:
        pull_bytes(A,f"/home/konrad/lab09/capture-setting{n}.pcap",ROOT/f"captures/transfer-setting{n}.pcap")
    except Exception as e: print(f"pcap pull failed: {e}",flush=True)

if __name__=="__main__":
    cmd=sys.argv[1] if len(sys.argv)>1 else ""
    if cmd=="prep-iso": prep_iso()
    elif cmd=="configs": configs(int(sys.argv[2]))
    elif cmd=="start": start(int(sys.argv[2]))
    elif cmd=="verify": verify(int(sys.argv[2]))
    elif cmd=="transfer": transfer(int(sys.argv[2]))
    elif cmd=="stop": kill_openvpn()
    elif cmd=="collect": collect(int(sys.argv[2]))
    elif cmd=="all":
        n=int(sys.argv[2]); configs(n); start(n); verify(n); transfer(n); kill_openvpn(); print(f"ALL_SETTING_{n}_OK",flush=True)
    else: print("usage: prep-iso|configs N|start N|verify N|transfer N|stop|collect N|all N")
