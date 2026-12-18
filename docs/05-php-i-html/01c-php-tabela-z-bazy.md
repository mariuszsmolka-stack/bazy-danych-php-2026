---
title: "Tabela danych z MariaDB"
---

<a id="lekcja-8c---php-i-mariadb-tabela-danych-z-bazy"></a>

# Tabela danych z MariaDB

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/tabela.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\tabela`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/tabela/strona.php`.
Dane i polecenie pozostają takie jak w liście.
Gotowy szkielet zawiera nagłówki i sekcję `tbody`.
Jeden przebieg PHP ma wstawić do niej jeden wiersz z dwiema wartościami tego samego rekordu.
Licznik na boku korzysta z otrzymanego wyniku, nie z liczby powtórzeń wypisanego tekstu.

```php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo "<tr><td>" . h($rekord["nick"]) . "</td><td>" . (int)$rekord["punkty"] . "</td></tr>";
}
```

<details markdown="1" class="lesson-solution">
<summary>Kompletny strona.php</summary>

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
$wynik = mysqli_query($polaczenie, "SELECT idTurysta, nick, punkty FROM turysci ORDER BY idTurysta");
if ($wynik === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><table><thead><tr><th>Turysta</th><th>Punkty</th></tr></thead><tbody>
<?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo "<tr><td>" . h($rekord["nick"]) . "</td><td>" . (int)$rekord["punkty"] . "</td></tr>";
}
?>
</tbody></table></section>
<aside id="licznik"><?php echo "Osoby: " . mysqli_num_rows($wynik); mysqli_close($polaczenie); ?></aside>
</body></html>
```

</details>

Po uruchomieniu widzisz 13 wierszy danych i osobny licznik 13.
**Typowy błąd:** jeden długi wiersz, bo początek i koniec `tr` znalazły się poza pętlą.

<a id="1-pobierz-dwie-kolumny"></a>
<a id="2-jeden-rekord-to-jeden-wiersz"></a>
<a id="3-zastąp-element-listy-wierszem"></a>
<a id="4-utwórz-jedną-tabelę"></a>
<a id="5-uruchom-cały-program"></a>
<a id="6-ćwiczenia"></a>
<a id="ćwiczenie-1---ranking-turystów"></a>
<a id="ćwiczenie-2---wybierz-rekordy"></a>
<a id="7-sprawdź-czy-rozumiesz"></a>


<a id="ćwiczenie-dwie-wartości-muszą-pochodzić-od-tej-samej-osoby"></a>

## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Pierwsza próba - para pól jednego rekordu

Zachowasz związek osoby z jej punktami, potrzebny w każdym raporcie z kilkoma kolumnami.
Zacznij od `t1.php` z paczki warsztatu, na kopii `Islandia`.
Otwórz `http://localhost/warsztat-php/t1.php`.
W gotowej tabeli pojawiają się cudze punkty i brakuje części osób.
Napraw odczyt tak, żeby nick i punkty należały do tego samego wiersza; nie zmieniaj danych ani SQL.
Ma być 13 wierszy danych.
Sprawdź pary Ewa/23, Monika/4 i Adam/11; sam poprawny pierwszy nick nie wystarcza do zaliczenia.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Policz pobrania rekordów w jednym przebiegu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `t1.php`:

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
$wynik = mysqli_query($polaczenie, "SELECT idTurysta, nick, punkty FROM turysci ORDER BY idTurysta");
if ($wynik === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><table><thead><tr><th>Turysta</th><th>Punkty</th></tr></thead><tbody>
<?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo "<tr><td>" . h($rekord["nick"]) . "</td><td>" . (int)$rekord["punkty"] . "</td></tr>";
}
?>
</tbody></table></section>
<aside id="licznik"><?php echo "Osoby: " . mysqli_num_rows($wynik); mysqli_close($polaczenie); ?></aside>
</body></html>
```

Obie wartości są odczytane z jednego rekordu.
Dodatkowy fetch dla punktów pobierał już następną osobę.

</details>

<a id="ćwiczenie-dwa-niezależne-wyniki"></a>

## Zastosowanie - dwa wyniki w dwóch miejscach

Rozdzielisz wyniki dwóch odczytów, żeby poprawna tabela nie dawała fałszywego licznika w innym bloku.
Zacznij od `t2.php` z paczki warsztatu, na kopii `Islandia`.
Otwórz `http://localhost/warsztat-php/t2.php`.
Plik zawiera oba gotowe polecenia oraz tabelę i aside licznik.
Tabela ma pokazać turystów, a aside liczbę obiektów Islandii; wybierz właściwe dane, bez nowych zapytań.
Tabela ma 13 osób, a aside Obiekty: 9.
Po zamianie samych nazw w tekście na ekranie wynik nadal musi odpowiadać rzeczywistym danym.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Prześledź osobno zmienną każdego wyniku i pobrany z niego rekord.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `t2.php`:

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
$wynik = mysqli_query($polaczenie, "SELECT idTurysta, nick, punkty FROM turysci ORDER BY idTurysta");
if ($wynik === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$wynikObiektow = mysqli_query($polaczenie, "SELECT COUNT(*) AS ile FROM obiekty WHERE panstwo='Islandia'");
if ($wynikObiektow === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><table><thead><tr><th>Turysta</th><th>Punkty</th></tr></thead><tbody>
<?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo "<tr><td>" . h($rekord["nick"]) . "</td><td>" . (int)$rekord["punkty"] . "</td></tr>";
}
?>
</tbody></table></section>
<aside id="licznik"><?php $licznik = mysqli_fetch_array($wynikObiektow, MYSQLI_ASSOC); echo "Obiekty: " . (int)$licznik["ile"]; mysqli_close($polaczenie); ?></aside>
</body></html>
```

Tabela korzysta z wyniku turystów, a aside z rekordu wyniku obiektów.
Liczba 13 nie staje się liczbą obiektów po zmianie podpisu.

</details>
