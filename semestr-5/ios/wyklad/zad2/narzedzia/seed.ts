// Wgrywa przykładowe dane do lokalnego backendu zmykamy.pl, z których powstają zrzuty ekranu.
// Uruchomienie: bun narzedzia/seed.ts <katalog ze zdjęciami> [adres API]
// Katalog ze zdjęciami: meta.json (lista zdjęć), full/*.jpg, thumbs/*.jpg, dolomity.jpg.

const PHOTOS = process.argv[2];
const API = process.argv[3] ?? "http://localhost:3000";
if (!PHOTOS) throw new Error("Podaj katalog ze zdjęciami");

const PASSWORD = "Zmykamy-demo-2026";

type User = { id: string; name: string; token: string };

async function call<T = any>(user: User | null, method: string, path: string, body?: unknown): Promise<T> {
  const res = await fetch(`${API}${path}`, {
    method,
    headers: {
      "Content-Type": "application/json",
      "X-Device-Name": "seed",
      ...(user ? { Authorization: `Bearer ${user.token}` } : {}),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (!res.ok) throw new Error(`${method} ${path}: ${res.status} ${await res.text()}`);
  return (res.status === 204 ? null : await res.json()) as T;
}

async function account(name: string, email: string, extra: Record<string, unknown> = {}): Promise<User> {
  const tryAuth = (path: string, body: unknown) =>
    fetch(`${API}${path}`, {
      method: "POST",
      headers: { "Content-Type": "application/json", "X-Device-Name": "seed" },
      body: JSON.stringify(body),
    });
  let res = await tryAuth("/auth/sign-in/email", { email, password: PASSWORD });
  if (!res.ok) res = await tryAuth("/auth/sign-up/email", { name, email, password: PASSWORD });
  if (!res.ok) throw new Error(`auth ${email}: ${res.status} ${await res.text()}`);
  const json: any = await res.json();
  const user = { id: json.user.id, name, token: res.headers.get("set-auth-token")! };
  await call(user, "POST", "/auth/update-user", { termsVersion: "2025-10", ...extra });
  return user;
}

async function putFile(url: string, file: string) {
  const res = await fetch(url, { method: "PUT", headers: { "Content-Type": "image/jpeg" }, body: Bun.file(file) });
  if (!res.ok) throw new Error(`PUT ${url}: ${res.status} ${await res.text()}`);
}

async function cover(user: User, tripId: string, file: string) {
  const { uploadUrl, key } = await call(user, "POST", `/trips/${tripId}/cover/upload-url`, {});
  await putFile(uploadUrl, file);
  await call(user, "PATCH", `/trips/${tripId}`, { coverImageKey: key });
}

async function join(user: User, owner: User, tripId: string) {
  const invite = await call(owner, "GET", `/trips/${tripId}/invite`);
  const slug = invite.slug ?? invite.code ?? new URL(invite.url).pathname.split("/").pop();
  await call(user, "POST", `/invites/${slug}/join`, {});
}

// Konta. Zalogowany na zrzutach jest Kuba.
const kuba = await account("Kuba", "kuba@demo.zmykamy.pl", {
  firstName: "Jakub",
  lastName: "Nowak",
  themePalette: "ocean",
  blikPhone: "+48500000000",
});
const ola = await account("Ola", "ola@demo.zmykamy.pl", { firstName: "Aleksandra", lastName: "Wiśniewska" });
const michal = await account("Michał", "michal@demo.zmykamy.pl", { firstName: "Michał", lastName: "Zieliński" });
const zosia = await account("Zosia", "zosia@demo.zmykamy.pl", { firstName: "Zofia", lastName: "Kamińska" });

// Czyścimy wyjazdy z poprzedniego uruchomienia.
for (const user of [kuba, ola, michal, zosia]) {
  for (const trip of await call<any[]>(user, "GET", "/trips")) {
    if (trip.myRole === "organizer") await call(user, "DELETE", `/trips/${trip.id}`);
  }
}

// ─── Lizbona: wyjazd w trakcie (dzisiaj = 16.12.2026, dzień 3/7) ───
const lisbon = await call(kuba, "POST", "/trips", {
  name: "Lizbona z ekipą",
  destination: { name: "Lizbona", country: "Portugalia", latitude: 38.7223, longitude: -9.1393 },
  startDate: "2026-12-14",
  endDate: "2026-12-20",
  currency: "PLN",
});
for (const u of [ola, michal, zosia]) await join(u, kuba, lisbon.id);
await cover(kuba, lisbon.id, `${PHOTOS}/full/02.jpg`);

const lisbonPlan: [string, string, string, string, string | null, number | null, number | null, string | null][] = [
  ["2026-12-14", "10:35", "flight_land", "Przylot do Lizbony", "Lotnisko Humberto Delgado", 38.7742, -9.1342, "Lot TP 1251, terminal 1"],
  ["2026-12-14", "13:00", "key", "Zameldowanie w mieszkaniu", "Rua dos Remédios, Alfama", 38.7117, -9.13, "Klucze w skrytce przy drzwiach"],
  ["2026-12-14", "19:30", "restaurant", "Kolacja w Taberna da Rua das Flores", "Rua das Flores 103", 38.7097, -9.1427, null],
  ["2026-12-15", "10:00", "tram", "Tramwaj 28 przez Alfamę", "Martim Moniz", 38.7166, -9.1356, "Wsiadamy na pętli, żeby mieć miejsca siedzące"],
  ["2026-12-15", "12:30", "castle", "Zamek św. Jerzego", "Castelo de São Jorge", 38.7139, -9.1335, null],
  ["2026-12-15", "18:00", "music_note", "Wieczór fado", "Clube de Fado, Alfama", 38.711, -9.129, null],
  ["2026-12-16", "09:30", "bakery_dining", "Pastéis de Belém", "Rua de Belém 84", 38.6975, -9.2032, "Kolejka idzie szybko, bierzemy na wynos"],
  ["2026-12-16", "11:00", "castle", "Klasztor Hieronimitów", "Mosteiro dos Jerónimos", 38.6979, -9.2068, null],
  ["2026-12-16", "14:00", "photo_camera", "Wieża Belém", "Torre de Belém", 38.6916, -9.216, null],
  ["2026-12-16", "18:30", "star", "Zachód słońca na punkcie widokowym", "Miradouro da Senhora do Monte", 38.7192, -9.1328, null],
  ["2026-12-17", "09:15", "train", "Pociąg do Sintry", "Dworzec Rossio", 38.7142, -9.141, "Bilety kupujemy na miejscu kartą Viva Viagem"],
  ["2026-12-17", "11:00", "castle", "Pałac Pena", "Parque da Pena, Sintra", 38.7876, -9.3906, null],
  ["2026-12-17", "16:30", "park", "Cabo da Roca", "Cabo da Roca", 38.7804, -9.4989, null],
  ["2026-12-18", "10:00", "coffee", "Śniadanie w Time Out Market", "Mercado da Ribeira", 38.7069, -9.1459, null],
  ["2026-12-18", "14:00", "park", "Plaża w Cascais", "Praia da Rainha, Cascais", 38.6979, -9.4215, null],
  ["2026-12-19", "11:00", "storefront", "LX Factory", "Rua Rodrigues de Faria 103", 38.7036, -9.1784, null],
  ["2026-12-19", "20:00", "restaurant", "Pożegnalna kolacja", "Bairro Alto", 38.7139, -9.1446, null],
  ["2026-12-20", "08:30", "luggage", "Wymeldowanie", "Rua dos Remédios, Alfama", 38.7117, -9.13, null],
  ["2026-12-20", "11:45", "flight_takeoff", "Wylot do Warszawy", "Lotnisko Humberto Delgado", 38.7742, -9.1342, "Lot TP 1250"],
];
const lisbonPoints: Record<string, string> = {};
for (const [date, time, icon, title, place, latitude, longitude, description] of lisbonPlan) {
  const point = await call(kuba, "POST", `/trips/${lisbon.id}/plan/points`, {
    date, time, icon, title, place, latitude, longitude, description,
  });
  lisbonPoints[title] = point.id;
}
await call(kuba, "POST", `/trips/${lisbon.id}/plan/info`, {
  title: "Mieszkanie",
  icon: "bed",
  text: "Rua dos Remédios 12, 2. piętro. Gospodarz: João, +351 912 345 678. Zameldowanie od 13:00, wymeldowanie do 10:00.",
});
await call(kuba, "POST", `/trips/${lisbon.id}/plan/info`, {
  title: "Komunikacja",
  icon: "tram",
  text: "Karta Viva Viagem (zapping) działa w metrze, tramwajach i pociągach do Sintry i Cascais.",
});

await call(ola, "POST", `/trips/${lisbon.id}/notes`, {
  title: "Kod do mieszkania i Wi-Fi",
  text: "Skrytka na klucze: 4821\nWi-Fi: Alfama_Guest / azulejo2026",
  pinned: true,
});
await call(michal, "POST", `/trips/${lisbon.id}/notes`, {
  title: "Gdzie zjeść",
  text: "Cervejaria Ramiro (owoce morza), Time Out Market, A Cevicheria. Bifana w O Trevo przy Camões.",
});

await call(ola, "POST", `/trips/${lisbon.id}/documents`, {
  title: "Karty pokładowe WAW → LIS",
  category: "ticket",
  kind: "link",
  url: "https://www.flytap.com/pl-pl/odprawa",
  planPointId: lisbonPoints["Przylot do Lizbony"],
});
await call(kuba, "POST", `/trips/${lisbon.id}/documents`, {
  title: "Rezerwacja mieszkania w Alfamie",
  category: "reservation",
  kind: "link",
  url: "https://www.booking.com",
  planPointId: lisbonPoints["Zameldowanie w mieszkaniu"],
});
await call(zosia, "POST", `/trips/${lisbon.id}/documents`, {
  title: "Bilety do Pałacu Pena",
  category: "ticket",
  kind: "link",
  url: "https://www.parquesdesintra.pt",
  planPointId: lisbonPoints["Pałac Pena"],
});

const all = [kuba.id, ola.id, michal.id, zosia.id];
const lisbonExpenses = [
  { by: ola, title: "Loty WAW ⇄ LIS", amount: 279600, date: "2026-12-14", icon: "flight", participants: all },
  { by: kuba, title: "Mieszkanie w Alfamie (6 nocy)", amount: 72000, currency: "EUR", date: "2026-12-14", icon: "bed", participants: all },
  { by: michal, title: "Taksówka z lotniska", amount: 2350, currency: "EUR", date: "2026-12-14", icon: "local_taxi", participants: [michal.id, ola.id] },
  { by: michal, title: "Kolacja w Taberna", amount: 9640, currency: "EUR", date: "2026-12-14", icon: "restaurant", participants: all },
  { by: zosia, title: "Karty Viva Viagem", amount: 4200, currency: "EUR", date: "2026-12-15", icon: "tram", participants: all },
  { by: ola, title: "Bilety do zamku", amount: 6000, currency: "EUR", date: "2026-12-15", icon: "castle", participants: all },
  { by: kuba, title: "Fado i wino", amount: 8800, currency: "EUR", date: "2026-12-15", icon: "music_note", participants: all },
  { by: michal, title: "Pastéis de Belém", amount: 1480, currency: "EUR", date: "2026-12-16", icon: "bakery_dining", participants: all },
  { by: zosia, title: "Zakupy w Pingo Doce", amount: 3725, currency: "EUR", date: "2026-12-16", icon: "shopping_cart", participants: all },
  { by: kuba, title: "Klasztor Hieronimitów", amount: 7200, currency: "EUR", date: "2026-12-16", icon: "castle", participants: all },
];
for (const { by, ...expense } of lisbonExpenses) {
  await call(by, "POST", `/trips/${lisbon.id}/expenses`, { ...expense, paidBy: by.id });
}

const lisbonPoll = await call(michal, "POST", `/trips/${lisbon.id}/polls`, {
  question: "Gdzie jemy pożegnalną kolację?",
  options: [
    { name: "Cervejaria Ramiro", description: "Owoce morza, trzeba odstać w kolejce" },
    { name: "Taberna da Rua das Flores", description: "Mała knajpka, bez rezerwacji" },
    { name: "A Cevicheria", description: "Ceviche i pisco sour" },
  ],
  closesAt: "2026-12-18T20:00:00+00:00",
});
await call(michal, "PUT", `/trips/${lisbon.id}/polls/${lisbonPoll.id}/vote`, { optionId: lisbonPoll.options[0].id });
await call(zosia, "PUT", `/trips/${lisbon.id}/polls/${lisbonPoll.id}/vote`, { optionId: lisbonPoll.options[0].id });
await call(ola, "PUT", `/trips/${lisbon.id}/polls/${lisbonPoll.id}/vote`, { optionId: lisbonPoll.options[2].id });

for (const [scope, name, assignee, packed] of [
  ["shared", "Adapter do gniazdek", michal, true],
  ["shared", "Powerbank", zosia, true],
  ["personal", "Paszport / dowód", null, true],
  ["personal", "Wygodne buty", null, true],
  ["personal", "Kurtka przeciwdeszczowa", null, true],
] as const) {
  const item = await call(kuba, "POST", `/trips/${lisbon.id}/packing`, { scope, name, assigneeId: assignee?.id ?? null });
  if (packed) await call(kuba, "PATCH", `/trips/${lisbon.id}/packing/${item.id}`, { isPacked: true });
}

// Galeria: zdjęcia od różnych osób z pierwszych trzech dni.
const photos: { file: string; w: number; h: number }[] = await Bun.file(`${PHOTOS}/meta.json`).json();
const uploaders = [ola, kuba, zosia, michal];
const takenAt = [
  "2026-12-15T13:10:00+00:00", "2026-12-16T12:05:00+00:00", "2026-12-15T12:40:00+00:00",
  "2026-12-15T16:20:00+00:00", "2026-12-15T11:30:00+00:00", "2026-12-14T16:45:00+00:00",
  "2026-12-14T17:30:00+00:00", "2026-12-14T18:10:00+00:00", "2026-12-14T17:50:00+00:00",
  "2026-12-16T11:20:00+00:00", "2026-12-14T15:20:00+00:00", "2026-12-16T08:40:00+00:00",
  "2026-12-16T14:15:00+00:00",
];
for (const [i, photo] of photos.entries()) {
  const user = uploaders[i % uploaders.length]!;
  const upload = await call(user, "POST", `/trips/${lisbon.id}/media/upload-url`, { kind: "photo", contentType: "image/jpeg" });
  await putFile(upload.uploadUrl, `${PHOTOS}/full/${photo.file}`);
  await putFile(upload.thumbnailUploadUrl, `${PHOTOS}/thumbs/${photo.file}`);
  await call(user, "POST", `/trips/${lisbon.id}/media`, {
    kind: "photo",
    contentType: "image/jpeg",
    key: upload.key,
    thumbnailKey: upload.thumbnailKey,
    width: photo.w,
    height: photo.h,
    takenAt: takenAt[i] ?? "2026-12-16T10:00:00+00:00",
  });
}

// ─── Dolomity: wyjazd przed nami (za 38 dni) ───
const ski = await call(kuba, "POST", "/trips", {
  name: "Narty w Dolomitach",
  destination: { name: "Canazei", country: "Włochy", latitude: 46.4769, longitude: 11.7711 },
  startDate: "2027-01-23",
  endDate: "2027-01-30",
  currency: "PLN",
});
for (const u of [ola, michal]) await join(u, kuba, ski.id);
await cover(kuba, ski.id, `${PHOTOS}/full/dolomity.jpg`);

for (const [date, time, icon, title, place, latitude, longitude] of [
  ["2027-01-23", "05:30", "directions_car", "Wyjazd z Wrocławia", "Wrocław", 51.1079, 17.0385],
  ["2027-01-23", "17:00", "key", "Zameldowanie w apartamencie", "Canazei", 46.4769, 11.7711],
  ["2027-01-24", "08:30", "confirmation_number", "Odbiór skipassów", "Kasa Belvedere, Canazei", 46.4744, 11.7714],
  ["2027-01-25", "09:00", "star", "Sella Ronda", "Passo Pordoi", 46.4876, 11.8126],
  ["2027-01-27", "10:00", "photo_camera", "Marmolada i Punta Rocca", "Malga Ciapela", 46.4247, 11.9104],
  ["2027-01-30", "10:00", "directions_car", "Powrót do Wrocławia", "Canazei", 46.4769, 11.7711],
] as const) {
  await call(kuba, "POST", `/trips/${ski.id}/plan/points`, { date, time, icon, title, place, latitude, longitude });
}

for (const [scope, name, assignee, packed] of [
  ["personal", "Gogle", null, true],
  ["personal", "Kask", null, true],
  ["personal", "Rękawice narciarskie", null, false],
  ["personal", "Bielizna termoaktywna", null, false],
  ["personal", "Krem z filtrem SPF 50", null, false],
  ["personal", "Ładowarka i powerbank", null, false],
  ["shared", "Apteczka", ola, true],
  ["shared", "Głośnik", michal, false],
  ["shared", "Gry planszowe", kuba, false],
  ["shared", "Łańcuchy na koła", michal, true],
] as const) {
  const item = await call(kuba, "POST", `/trips/${ski.id}/packing`, { scope, name, assigneeId: assignee?.id ?? null });
  if (packed) await call(kuba, "PATCH", `/trips/${ski.id}/packing/${item.id}`, { isPacked: true });
}

for (const [title, assignee, dueDate, done] of [
  ["Zarezerwować apartament", ola, "2026-12-01", true],
  ["Kupić ubezpieczenie z opcją narciarską", kuba, "2027-01-10", false],
  ["Kupić winietę na Austrię", michal, "2027-01-20", false],
  ["Serwis nart i snowboardu", kuba, "2027-01-15", false],
  ["Sprawdzić opony w aucie", michal, "2027-01-18", true],
] as const) {
  const task = await call(kuba, "POST", `/trips/${ski.id}/tasks`, { title, assigneeId: assignee.id, dueDate });
  if (done) await call(kuba, "PATCH", `/trips/${ski.id}/tasks/${task.id}`, { isDone: true });
}

const skiPoll = await call(ola, "POST", `/trips/${ski.id}/polls`, {
  question: "Który skipass bierzemy?",
  options: [
    { name: "Dolomiti Superski, 6 dni", description: "Cały region, 1200 km tras" },
    { name: "Val di Fassa, 6 dni", description: "Taniej, wystarczy na Sellę" },
  ],
  closesAt: "2027-01-10T20:00:00+00:00",
});
await call(ola, "PUT", `/trips/${ski.id}/polls/${skiPoll.id}/vote`, { optionId: skiPoll.options[0].id });
await call(michal, "PUT", `/trips/${ski.id}/polls/${skiPoll.id}/vote`, { optionId: skiPoll.options[0].id });

await call(ola, "POST", `/trips/${ski.id}/expenses`, {
  title: "Zaliczka za apartament", amount: 120000, date: "2026-12-01", icon: "bed", paidBy: ola.id, participants: [kuba.id, ola.id, michal.id],
});

// ─── Kolejne i zakończone wyjazdy na liście ───
const gdansk = await call(zosia, "POST", "/trips", {
  name: "Weekend w Gdańsku",
  destination: { name: "Gdańsk", country: "Polska", latitude: 54.352, longitude: 18.6466 },
  startDate: "2027-03-12",
  endDate: "2027-03-14",
  currency: "PLN",
});
await join(kuba, zosia, gdansk.id);
await join(ola, zosia, gdansk.id);

const bieszczady = await call(kuba, "POST", "/trips", {
  name: "Majówka w Bieszczadach",
  destination: { name: "Wetlina", country: "Polska", latitude: 49.1472, longitude: 22.4889 },
  startDate: "2026-05-01",
  endDate: "2026-05-04",
  currency: "PLN",
});
for (const u of [ola, michal, zosia]) await join(u, kuba, bieszczady.id);

console.log("Gotowe. Logowanie w aplikacji: kuba@demo.zmykamy.pl /", PASSWORD);
console.log({ lisbon: lisbon.id, ski: ski.id });
