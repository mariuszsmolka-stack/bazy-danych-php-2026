---
title: "Lista danych z MariaDB"
---

<a id="lekcja-8b---php-i-mariadb-lista-danych-z-bazy"></a>

<a id="ćwiczenie-dlaczego-lista-ma-jedną-osobę"></a>

# Lista danych z MariaDB

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/lista.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\lista`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/lista/strona.php`.
Używasz tego samego importu, połączenia i gotowego polecenia co poprzednio.
Zamiast pojedynczego odczytu użyj pętli.
Gotowa sekcja `wynik` zawiera miejsce na elementy listy.
Wklej tam tylko blok PHP z poniższego programu.

```php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo "<li>" . h($rekord["nick"]) . "</li>";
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
<section id="wynik"><ul>
<?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo "<li>" . h($rekord["nick"]) . "</li>";
}
mysqli_close($polaczenie);
?>
</ul></section>
</body></html>
```

</details>

`while` próbuje pobrać kolejny rekord przed każdym przebiegiem.
Każdy rekord tworzy jeden element listy.
W świeżym imporcie zobaczysz 13 nicków.
**Typowy błąd:** jednorazowe pobranie przed pętlą i wielokrotne wypisywanie tego samego wiersza.

<a id="1-sprawdź-dane-w-phpmyadmin"></a>
<a id="2-pobierz-jeden-rekord"></a>
<a id="3-pobieraj-rekordy-w-pętli-while"></a>
<a id="4-utwórz-listę-z-rekordów"></a>
<a id="5-uruchom-cały-program"></a>
<a id="6-ćwiczenia"></a>
<a id="ćwiczenie-1---wybierz-część-turystów"></a>
<a id="ćwiczenie-2---zmień-tekst-elementu"></a>


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

<a id="ćwiczenie-ten-sam-wynik-w-drugim-miejscu"></a>

## Pierwsza próba - wynik ma 13 wierszy, ekran tylko jeden

Ustalisz, czy lista jest krótka przez dane, czy przez sposób ich odczytu w PHP.
Zacznij od `l1.php` z paczki warsztatu, na kopii `Islandia`.
Otwórz `http://localhost/warsztat-php/l1.php`.
Gotowy plik ma poprawny wynik z 13 osób, ale pokazuje tylko jedną.
Napraw odczyt bez zmiany zapytania i bez kopiowania trzynastu instrukcji wyświetlania.
Lista ma 13 różnych pozycji, od Ewy do Adama.
Porównaj liczbę wierszy wyniku z liczbą elementów listy i wyjaśnij, co wcześniej zatrzymywało odczyt.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź, czy program w ogóle wraca po następny rekord.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `l1.php`:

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
<section id="wynik"><ul>
<?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo "<li>" . h($rekord["nick"]) . "</li>";
}
mysqli_close($polaczenie);
?>
</ul></section>
</body></html>
```

Pętla pobiera kolejny wiersz przed każdym wyświetleniem.
Jednorazowy warunek odczytywał tylko Ewę.

</details>

## Zastosowanie - lista może być pusta

Obsłużysz poprawnie pustą listę, aby użytkownik wiedział, że odczyt się udał, lecz nie znalazł uczestników.
Zacznij od `l2.php` z paczki warsztatu, na kopii `Islandia`.
Otwórz `http://localhost/warsztat-php/l2.php`.
Dwa dostarczone warianty, l2.php i l2-pusto.php, różnią się wyłącznie gotowym poleceniem.
Przy braku osób pokaż jeden komunikat w istniejącej liście; przy danych pokaż osoby bez tego komunikatu.
Pełny wariant ma 13 osób i zero komunikatów Brak uczestników.
Pusty ma dokładnie jeden taki komunikat, bez ostrzeżeń PHP; nie ma wymyślonej osoby.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Brak przebiegów pętli także jest wynikiem, który trzeba obsłużyć.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `l2.php`:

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
<section id="wynik"><ul>
<?php
if (mysqli_num_rows($wynik) === 0) { echo "<li>Brak uczestników.</li>"; }
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo "<li>" . h($rekord["nick"]) . "</li>";
}
mysqli_close($polaczenie);
?>
</ul></section>
</body></html>
```

Liczbę wierszy sprawdzono przed odczytem listy.
Nie można wypisać komunikatu o braku rekordów wewnątrz pętli, która w takim przypadku nie wykona się ani razu.

</details>
