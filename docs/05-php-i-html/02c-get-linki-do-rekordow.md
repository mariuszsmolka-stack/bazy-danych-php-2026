---
title: "Linki do rekordów"
---

# Linki do rekordów

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/linki.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\linki`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/linki/lista_obiektow.php`.

Skopiuj `obiekt.php` z poprzedniej lekcji do tego samego katalogu.
To gotowy odbiorca parametru; nie piszesz go drugi raz.
Dostajesz gotowe polecenie z ID, nazwą i plikiem obrazu:

```sql
SELECT idObiekt, nazwa, plik FROM obiekty WHERE panstwo='Islandia' ORDER BY idObiekt
```

Zwróć uwagę na `idObiekt` tego samego rekordu co nazwa.
Strokkur ma tu ID 46, choć jest pierwszy na ekranie.

<details markdown="1" class="lesson-solution">
<summary>Kompletny lista_obiektow.php</summary>

```php
<?php
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "Islandia");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
$wynik = mysqli_query($polaczenie, "SELECT idObiekt, nazwa, plik FROM obiekty WHERE panstwo='Islandia' ORDER BY idObiekt");
if ($wynik === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><ul><?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo '<li><a href="obiekt.php?id=' . (int)$rekord["idObiekt"] . '">' . h($rekord["nazwa"]) . '</a></li>';
}
mysqli_close($polaczenie);
?></ul></section>
</body></html>
```

</details>

Kliknij Strokkur, wróć przyciskiem przeglądarki i kliknij Heklę.
Sprawdź adresy 46 i 52 oraz odpowiednie nazwy na kartach.
**Typowy błąd:** podawanie pozycji pętli jako ID.

<a id="1-zobacz-jeden-link"></a>
<a id="2-pobierz-numer-i-nazwę-z-bazy"></a>
<a id="3-z-jednego-rekordu-zbuduj-link"></a>
<a id="4-utwórz-link-dla-każdego-rekordu"></a>
<a id="5-uruchom-program-listy"></a>
<a id="6-przejdź-od-listy-do-szczegółów"></a>
<a id="7-ćwiczenia"></a>
<a id="ćwiczenie-1---sprawdź-adresy-linków"></a>
<a id="ćwiczenie-2---pokaż-tylko-wodospady"></a>
<a id="ćwiczenie-3---wróć-do-listy"></a>
<a id="8-zapamiętaj"></a>
<a id="lekcja-9c---php-i-get-od-listy-do-szczegółów"></a>


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

<a id="ćwiczenie-sortowanie-nie-zmienia-tożsamości"></a>

## Zastosowanie - nazwa kolumny nie jest nazwą parametru

Prześledzisz umowę między nadawcą i odbiorcą ID, żeby poprawny link rzeczywiście wybierał rekord.
Zacznij od `k1.php` z paczki warsztatu, na kopii `Islandia`.
Otwórz `http://localhost/warsztat-php/k1.php`.
Odbiorca jest gotowy w d1.php i odczytuje parametr id.
Lista ma dobre numery obiektów, ale jej linki nie otwierają kart; popraw PHP tworzące adres.
Kliknij Strokkur i Heklę: adresy muszą zawierać id=46 i id=52, a karty właściwe nazwy.
Nie zmieniaj odbiorcy ani nazw kolumn SQL.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Porównaj nazwę pola w href z nazwą odczytywaną przez odbiorcę.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `k1.php`:

```php
<?php
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "Islandia");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
$wynik = mysqli_query($polaczenie, "SELECT idObiekt, nazwa, plik FROM obiekty WHERE panstwo='Islandia' ORDER BY idObiekt");
if ($wynik === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><ul><?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo '<li><a href="d1.php?id=' . (int)$rekord["idObiekt"] . '">' . h($rekord["nazwa"]) . '</a></li>';
}
mysqli_close($polaczenie);
?></ul></section>
</body></html>
```

W bazie pole nazywa się idObiekt, ale w adresie odbiorca oczekuje id.
Poprawiono nazwę przekazywanego parametru, zachowując wartość z rekordu.

</details>

Pierwszą samodzielną próbę oceny adresu wykonaj w [karcie rekordu]({{ '/05-php-i-html/02b-get-rekord-z-bazy.html' | relative_url }}).
Poniższe zastosowanie dokłada nową odpowiedzialność: poprawny parametr musi jeszcze powstać po stronie nadawcy linku.
