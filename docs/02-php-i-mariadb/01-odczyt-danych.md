---
title: "Odczytywanie danych z bazy Islandia"
---

<a id="9-diagnostyka-danych"></a>
<a id="10-ograniczanie-danych---array_slice"></a>
<a id="lekcja-2---php-i-odczytywanie-danych-z-bazy-islandia"></a>

# Odczytywanie danych z bazy Islandia

Włącz Apache i MySQL w XAMPP.
Utwórz pustą bazę `Islandia` w phpMyAdmin i użyj zakładki Import.
[Pobierz niezmieniony import baza1.sql](https://raw.githubusercontent.com/mariuszsmolka-stack/bazy-danych-php-2026/main/baza/baza1.sql).
Jeśli baza już zawiera tabele, nie importuj ich drugi raz.
W przykładzie połączenia zastąp `WPISZ_UZYTKOWNIKA` i `WPISZ_HASLO` danymi własnego lokalnego konta.
Nie przesyłaj uzupełnionych plików do Internetu.
W arkuszach spotkasz lokalne konto `root` z pustym hasłem.
To warunek konkretnego stanowiska egzaminacyjnego, nie konfiguracja aplikacji internetowej.
Jeśli Twój MySQL używa innego portu, podaj go jako piąty argument `mysqli_connect`, np. `3307`.
[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/odczyt.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\odczyt`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/odczyt/strona.php`.

Znasz już tablicę asocjacyjną.
Rekord pobrany z wyniku też ma nazwane pola, tutaj `nick` i `punkty`.
Gotowe polecenie wybiera dane; teraz uczysz się wykonać je w PHP.

```sql
SELECT idTurysta, nick, punkty FROM turysci ORDER BY idTurysta
```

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
<section id="wynik">
<?php
if (mysqli_num_rows($wynik) === 0) { echo "<p>Brak danych.</p>"; }
else {
    $rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
    echo "<p>" . h($rekord["nick"]) . ": " . (int)$rekord["punkty"] . "</p>";
}
mysqli_close($polaczenie);
?>
</section>
</body></html>
```

`mysqli_report(MYSQLI_REPORT_OFF)` pozwala w tych przykładach jawnie sprawdzać wynik operacji.
W PHP 8.1 i nowszym domyślny tryb może zamiast tego zgłosić wyjątek.
`mysqli_connect()` otwiera połączenie z wybraną bazą.
`mysqli_set_charset()` ustawia kodowanie połączenia.
`mysqli_query()` zwraca wynik odczytu albo `false`, gdy polecenie się nie wykonało.
`mysqli_num_rows()` liczy wiersze już otrzymanego wyniku.
Zero wierszy to poprawnie wykonane polecenie, nie awaria.
`mysqli_fetch_array(..., MYSQLI_ASSOC)` pobiera kolejny wiersz z nazwami pól.
Kolejne wywołanie przechodzi dalej; po końcu zwraca `null`.
`mysqli_close()` kończy pracę połączenia.

Własna funkcja `h()` skraca powtarzane `htmlspecialchars()`.
`(string)` zamienia wartość na napis, `ENT_QUOTES` uwzględnia cudzysłowy, a `ENT_SUBSTITUTE` uszkodzone znaki.
Wywołuj ją dla tekstu i wartości atrybutów pochodzących z danych.
To przygotowanie do HTML, nie sprawdzanie parametrów zapytania.

**Typowy błąd:** uznanie jednego pobranego wiersza za cały wynik.
W świeżym imporcie jest 13 turystów, lecz przykład celowo pokazuje jednego: Ewę z 23 punktami.
Zapisz, dlaczego pozostałe osoby nie pojawiły się automatycznie.

<a id="1-cel-lekcji"></a>
<a id="2-przygotowanie-środowiska"></a>
<a id="3-pierwszy-select-w-phpmyadmin"></a>
<a id="31-co-oznacza-where-1"></a>
<a id="32-dlaczego-w-przykładach-dodajemy-order-by"></a>
<a id="4-nawiązanie-połączenia---mysqli_connect"></a>
<a id="5-wykonanie-zapytania---mysqli_query"></a>
<a id="6-pobranie-jednego-rekordu---mysqli_fetch_row"></a>
<a id="7-pobranie-pozostałych-rekordów---mysqli_fetch_all"></a>
<a id="81-mysqli_num"></a>
<a id="82-mysqli_assoc"></a>
<a id="83-mysqli_both"></a>
<a id="101-a-czym-jest-limit"></a>
<a id="11-schemat-pracy-z-bazą"></a>
<a id="12-ćwiczenia-dla-uczniów"></a>
<a id="ćwiczenie-1---sprawdzenie-połączenia"></a>
<a id="ćwiczenie-2---sql-i-gwiazdka"></a>
<a id="ćwiczenie-4---tryby-pobierania"></a>
<a id="ćwiczenie-5---trzy-pierwsze-rekordy"></a>
<a id="ćwiczenie-6---liczba-rekordów"></a>
<a id="ćwiczenie-7---limit-a-array_slice"></a>
<a id="ćwiczenie-8---zrozumienie-kolejnych-odczytów"></a>
<a id="13-pytania-sprawdzające"></a>
<a id="14-podsumowanie"></a>
<a id="15-materiały-odniesienia"></a>

## Ćwiczenie. Pusty wynik czy błąd?

Wejście: kolejno gotowe polecenia `SELECT nick, punkty FROM turysci WHERE idTurysta=999` oraz `SELECT brakujaca_kolumna FROM turysci`.
Podstaw każde jako napis przekazany do `mysqli_query`.
Zaliczenie: pierwszy daje Brak danych, drugi Błąd zapytania.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdzenie `=== false` musi poprzedzać liczenie wierszy.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Nie zmieniaj obsługi wyniku.
Pierwsze polecenie działa, ale nic nie znajduje.
Drugie nie zwraca zestawu rekordów.
Nie wywołuj `mysqli_num_rows(false)`.

</details>

<a id="8-drugi-parametr-mysqli_fetch_all"></a>
<a id="ćwiczenie-3---pierwszy-i-drugi-turysta"></a>

## Ćwiczenie. Drugi odczyt to następny wiersz

Wejście: oryginalne gotowe polecenie z 13 turystami.
Przed pokazaniem rekordu pobierz jeszcze jeden rekord do `$pierwszy`.
Zaliczenie: wyświetlona Monika ma 4 punkty; wyjaśnij, gdzie podziała się Ewa.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Każdy fetch zużywa jeden wiersz bieżącego wyniku.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

W gałęzi `else`, przed dotychczasowym fetch, wstaw `$pierwszy = mysqli_fetch_array($wynik, MYSQLI_ASSOC);`.
Dotychczasowy fetch pobierze Monikę.
Ewa jest w `$pierwszy`, nie została skasowana z bazy.

</details>
