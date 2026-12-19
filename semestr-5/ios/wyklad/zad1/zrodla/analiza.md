# Analiza projektu UI: Zmykamy

<p class="meta">Konrad Guzek</p>

Zaczynam od szkicu AI czterech ekranów: przeglądu wyjazdu, planu dnia, wydatków i inspiracji. Na pierwszy rzut oka wygląda dobrze, ale jak przyjrę się konkretniejszym rzeczom, to sporo się nie zgadza. Połowę takiego szkicu trzeba od razu wyrzucić.

Interfejs jest po angielsku, kwoty są w dolarach, a znajomi nazywają się Sofia i Mike. Aplikacja rezerwuje hotele i bilety, pokazuje oceny miejsc i ma czat grupowy, choć nic takiego nie planuję. Zakładki są cztery i po angielsku (Home, Itinerary, Wallet, Photos), a w projekcie ma ich być pięć po polsku. Karty ze zdjęciami są puste, tekst jest mały, a przyciski za małe, żeby wygodnie je trafiać. Widać, że model nie zna odbiorców ani zakresu aplikacji, tylko dopisuje to, co zwykle jest w aplikacjach podróżniczych.

W projekcie trzymam się więc polskiego interfejsu, kwot w złotych i euro z przecinkiem tak jak u nas i tylko tych funkcji, które planuję: planu z pogodą, wydatków, rozliczenia, galerii, pakowania i inspiracji. Zakładki to Przegląd, Plan, Wydatki, Galeria i Ekipa. Do tego dochodzą zasady iOS: przyciski co najmniej 44 pt, większy tekst i statusy pisane słowem, na przykład Oczekuje przy przelewach, a nie tylko kolorem.

Kilka rzeczy jeszcze bym poprawił przed wdrożeniem. Na przykład ekranów nie testuję z żadną osobą, oceniam je tylko sam. W galerii autora oznacza sama kropka koloru i przy daltonizmie słabo to działa, lepiej dopisać inicjał. Chip z pogodą w planie ucina adres po wielokropku i przy większej czcionce systemowej będzie jeszcze gorzej. Przelew oznacza się długim przytrzymaniem, napis pod listą to tłumaczy, ale zwykły przycisk jest prostszy.

AI nadaje się do pierwszego szkicu układu ekranów. Wszystko konkretne, czyli odbiorcy, kwoty i zasady iOS, ustalam sam.