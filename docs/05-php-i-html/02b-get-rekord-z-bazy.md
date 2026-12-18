---
title: "Rekord z MariaDB"
---

<a id="2-sprawdź-rekord-w-phpmyadmin"></a>
<a id="5-pobierz-jeden-rekord"></a>
<a id="lekcja-9b---php-i-get-wybieramy-rekord-z-bazy"></a>

# Rekord z MariaDB

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/rekord.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\rekord`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/rekord/obiekt.php`.

Znasz GET, pojedynczy rekord i połączenie z Islandią.
Otwórz `http://localhost/rekord/obiekt.php?id=46`.
Wynik ma dotyczyć wyłącznie obiektu wskazanego w adresie.

<a id="1-jeden-adres-jeden-obiekt"></a>
<a id="3-odczytaj-i-sprawdź-numer"></a>
<a id="4-użyj-numeru-w-select"></a>
<a id="6-wyświetl-dane-obiektu"></a>
<a id="7-uruchom-cały-program"></a>
<a id="8-ćwiczenia"></a>
<a id="ćwiczenie-1---zmień-obiekt"></a>
<a id="ćwiczenie-2---błędne-id-i-brak-obiektu"></a>
<a id="9-zapamiętaj"></a>

<a id="ćwiczenie-cztery-różne-wejścia"></a>

## Polecenie i wartość mają różne role

Dostajesz gotowe polecenie:

```sql
SELECT nazwa, panstwo, opis, plik FROM obiekty WHERE idObiekt=?
```

`?` to miejsce na wartość, nie nowa nazwa kolumny.
Nie wstawiamy tekstu z adresu do napisu polecenia.
Najpierw sprawdzamy, czy jest dodatnią liczbą, potem przekazujemy liczbę osobno.

```php
$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT);
if ($id === null) { exit("Brakuje parametru id."); }
if ($id === false || $id <= 0) { exit("Niepoprawny identyfikator."); }
```

```php
$polecenie = mysqli_prepare($polaczenie, "SELECT nazwa, panstwo, opis, plik FROM obiekty WHERE idObiekt=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
```

`mysqli_prepare()` przygotowuje gotowe polecenie.
`mysqli_stmt_bind_param(..., "i", $id)` wiąże jedno miejsce z liczbą całkowitą.
`i` oznacza liczbę całkowitą, nie nazwę formularza.
`mysqli_stmt_execute()` uruchamia operację z bieżącą wartością.
`mysqli_stmt_get_result()` daje znany już wynik do odczytu.
Lokalny XAMPP z mysqlnd obsługuje tę funkcję.
Sprawdzenia błędów muszą poprzedzać kolejną operację.
Parametry nie zastępują oceny, czy ID pasuje do zadania.

<details markdown="1" class="lesson-solution">
<summary>Kompletny obiekt.php</summary>

```php
<?php
$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT);
if ($id === null) { exit("Brakuje parametru id."); }
if ($id === false || $id <= 0) { exit("Niepoprawny identyfikator."); }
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
$polecenie = mysqli_prepare($polaczenie, "SELECT nazwa, panstwo, opis, plik FROM obiekty WHERE idObiekt=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
$rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
mysqli_close($polaczenie);
if ($rekord === null) { exit("Nie znaleziono obiektu."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><h2><?= h($rekord["nazwa"]) ?></h2><p><?= h($rekord["panstwo"]) ?></p><p><?= h($rekord["opis"]) ?></p></section>
</body></html>
```

</details>

**Typowy błąd:** dopisywanie surowego `$_GET["id"]` do gotowego polecenia.
Drugi błąd to uznanie poprawnej liczby za dowód istnienia obiektu.


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Pierwsza próba - trzy miejsca rozpoznania problemu

Rozróżnisz brak parametru, zły format i brak rekordu, aby żadna z tych sytuacji nie pokazywała przypadkowej karty.
Zacznij od `d1.php` z paczki warsztatu, na kopii `Islandia`.
Otwórz `http://localhost/warsztat-php/d1.php`.
Masz kompletny działający program karty.
Przed testem przypisz każdemu wejściu etap: odczyt żądania, walidacja albo szukanie rekordu; dopiero potem porównaj ekran z przewidywaniem.
Bez id: Brakuje parametru id; abc: Niepoprawny identyfikator; 999: Nie znaleziono obiektu.
Kontrolnie 46 pokazuje Strokkur.
Wskaż, które dwa błędne wejścia kończą się przed połączeniem, a które wykonuje odczyt.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Poprawna dodatnia liczba nadal może nie wskazywać wiersza.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `d1.php`:

```php
<?php
$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT);
if ($id === null) { exit("Brakuje parametru id."); }
if ($id === false || $id <= 0) { exit("Niepoprawny identyfikator."); }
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
$polecenie = mysqli_prepare($polaczenie, "SELECT nazwa, panstwo, opis, plik FROM obiekty WHERE idObiekt=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
$rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
mysqli_close($polaczenie);
if ($rekord === null) { exit("Nie znaleziono obiektu."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><h2><?= h($rekord["nazwa"]) ?></h2><p><?= h($rekord["panstwo"]) ?></p><p><?= h($rekord["opis"]) ?></p></section>
</body></html>
```

Brak i zły format zatrzymują kod przed bazą.
999 jest poprawną liczbą, więc dopiero pusty odczyt rozpoznaje brak rekordu.

</details>

<a id="ćwiczenie-nie-poprawiaj-błędnego-wejścia-rzutowaniem"></a>

## Zastosowanie - uszkodzony numer nie może stać się dobrym ID

Odróżnisz sprawdzenie danych od ich przymusowego przekształcenia, żeby błędny adres nie otwierał innego obiektu.
Zacznij od `d2.php` z paczki warsztatu, na kopii `Islandia`.
Otwórz `http://localhost/warsztat-php/d2.php`.
Program ma już gotowy odczyt z parametrem.
Napraw ocenę wejścia, nie zapytanie ani dane.
46abc nie może pokazać Strokkur.
0, -1 oraz tablica id[]=46 mają być odrzucone; poprawne 46 nadal działa.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Zbadaj, co dzieje się z literami podczas obecnego odczytu numeru.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `d2.php`:

```php
<?php
$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT);
if ($id === null) { exit("Brakuje parametru id."); }
if ($id === false || $id <= 0) { exit("Niepoprawny identyfikator."); }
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
$polecenie = mysqli_prepare($polaczenie, "SELECT nazwa, panstwo, opis, plik FROM obiekty WHERE idObiekt=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
$rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
mysqli_close($polaczenie);
if ($rekord === null) { exit("Nie znaleziono obiektu."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><h2><?= h($rekord["nazwa"]) ?></h2><p><?= h($rekord["panstwo"]) ?></p><p><?= h($rekord["opis"]) ?></p></section>
</body></html>
```

FILTER_VALIDATE_INT odrzuca cały błędny zapis, zamiast zostawić jego liczbowy początek.
Rzutowanie 46abc na int dawało 46.

</details>
