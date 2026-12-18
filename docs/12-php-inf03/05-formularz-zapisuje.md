---
title: "Formularz zapisuje dane"
---

<a id="ćwiczenie-błędny-formularz-niczego-nie-dopisuje"></a>

# Formularz zapisuje dane

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/zapis.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\zapis`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/zapis/zapis.php`.

Masz już walidację i parametry odczytu.
Teraz formularz ma naprawdę dopisać turystę.
Utwórz w phpMyAdmin nową pustą bazę `Islandia_php` i zaimportuj do niej niezmieniony [baza1.sql](https://raw.githubusercontent.com/mariuszsmolka-stack/bazy-danych-php-2026/main/baza/baza1.sql).
Nie pracuj na podstawowej Islandii.
Uzupełnij tylko dane lokalnego konta w połączeniu.

Dostajesz dwa gotowe polecenia:

```sql
INSERT INTO turysci(nick,punkty) VALUES(?,?)
```

```sql
SELECT nick,punkty FROM turysci WHERE idTurysta=?
```

Pierwsze dostaje dwa parametry: napis nick i liczbę punktów.
Drugie pozwala odczytać właśnie dodany wiersz, zamiast ufać samemu komunikatowi.
Nick w tym zadaniu ma 1-20 znaków, punkty to liczba całkowita 0-1000.
To reguły formularza, nie zmiana tabeli.

## Od wartości do dowodu zapisu

Najpierw odczytaj wartości z POST i sprawdź je.
Niepoprawne wejście kończy się przed przygotowaniem zapisu.
Przy poprawnym wejściu `si` w `bind_param` oznacza napis oraz liczbę całkowitą.
`execute` uruchamia gotowe polecenie z tymi dwiema wartościami.
`mysqli_insert_id()` odczytuje ID utworzone na tym połączeniu.
Po zapisie przekierowanie 303 otwiera stronę metodą GET.
To wzorzec POST/Redirect/GET: odświeżenie wyniku ponawia odczyt, nie formularz.
`header` musi być przed jakimkolwiek wypisaniem odpowiedzi; po nim używamy `exit`.
To nie blokuje celowego powtórnego wysłania takiego samego formularza.
W tej lekcji pracujesz lokalnie; ochronę formularzy zmieniających dane przez sesję poznasz w rozszerzeniu.

<details markdown="1" class="lesson-solution">
<summary>Kompletny zapis.php</summary>

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "Islandia_php");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $pole = $_POST["nick"] ?? "";
    $nick = is_string($pole) ? trim($pole) : "";
    $punkty = filter_input(INPUT_POST, "punkty", FILTER_VALIDATE_INT,
        ["options" => ["min_range" => 0, "max_range" => 1000]]);
    if (!is_string($pole) || $nick === "" || mb_strlen($nick, "UTF-8") > 20 || $punkty === false || $punkty === null) {
        $komunikat = "Popraw nick lub punkty.";
    } else {
        $polecenie = mysqli_prepare($polaczenie, "INSERT INTO turysci(nick,punkty) VALUES(?,?)");
        if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
        if (!mysqli_stmt_bind_param($polecenie, "si", $nick, $punkty) || !mysqli_stmt_execute($polecenie)) {
            mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd zapisu.");
        }
        $noweId = mysqli_insert_id($polaczenie);
        mysqli_stmt_close($polecenie);
        mysqli_close($polaczenie);
        header("Location: zapis.php?dodano=" . $noweId, true, 303);
        exit;
    }
} else {
    $id = filter_input(INPUT_GET, "dodano", FILTER_VALIDATE_INT);
    if ($id !== false && $id !== null && $id > 0) {
$polecenie = mysqli_prepare($polaczenie, "SELECT nick,punkty FROM turysci WHERE idTurysta=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
        $rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
        if ($rekord !== null) { $komunikat = "Odczytano: " . $rekord["nick"] . ", punkty: " . $rekord["punkty"]; }
        else { $komunikat = "Brak rekordu potwierdzenia."; }
    }
}
mysqli_close($polaczenie);
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<form action="zapis.php" method="post"><label>Nick <input name="nick" maxlength="20" required></label><label>Punkty <input name="punkty" type="number" min="0" max="1000" required></label><button>Zapisz</button></form>
<section id="komunikat"><?= h($komunikat) ?></section>
</body></html>
```

</details>

Otwórz formularz: nie ma nowego wiersza.
Wyślij `Nowa` i `0`: odczytane potwierdzenie ma wskazywać Nowa, punkty 0.
W phpMyAdmin wybierz `Islandia_php`, tabelę `turysci`, zakładkę Przeglądaj i odszukaj otrzymane ID.
Zobaczysz 14 wierszy zamiast początkowych 13.
Odśwież stronę wyniku: nadal 14.
Zapisz, który dowód pochodzi z bazy, a który tylko z widoku strony.
**Typowy błąd:** `empty($punkty)` odrzuca poprawne zero.
Sprawdzamy `=== false` i `=== null`, nie ogólną prawdziwość wartości.


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Pierwsza próba - puste pole i poprawne zero

Rozpoznasz poprawne zero podczas walidacji, potrzebne np. przy bezpłatnej ofercie lub nowym wyniku.
Zacznij od `s1.php` z paczki warsztatu, na kopii `Islandia_php`.
Otwórz `http://localhost/warsztat-php/s1.php`.
Korzystaj wyłącznie z kopii Islandia_php przygotowanej w pokazie.
Napraw PHP, aby nick z punktami 0 został zapisany, ale puste punkty nie.
Gotowego INSERT i formularza nie zmieniaj.
PróbaZero i 0 tworzą jeden wiersz z punktami 0.
Inny nick z pustymi punktami niczego nie dopisuje; sprawdź oba fakty w Przeglądaj.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Porównaj typ wyniku walidacji, nie tylko jego prawdziwość.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `s1.php`:

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "Islandia_php");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $pole = $_POST["nick"] ?? "";
    $nick = is_string($pole) ? trim($pole) : "";
    $punkty = filter_input(INPUT_POST, "punkty", FILTER_VALIDATE_INT,
        ["options" => ["min_range" => 0, "max_range" => 1000]]);
    if (!is_string($pole) || $nick === "" || mb_strlen($nick, "UTF-8") > 20 || $punkty === false || $punkty === null) {
        $komunikat = "Popraw nick lub punkty.";
    } else {
        $polecenie = mysqli_prepare($polaczenie, "INSERT INTO turysci(nick,punkty) VALUES(?,?)");
        if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
        if (!mysqli_stmt_bind_param($polecenie, "si", $nick, $punkty) || !mysqli_stmt_execute($polecenie)) {
            mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd zapisu.");
        }
        $noweId = mysqli_insert_id($polaczenie);
        mysqli_stmt_close($polecenie);
        mysqli_close($polaczenie);
        header("Location: s1.php?dodano=" . $noweId, true, 303);
        exit;
    }
} else {
    $id = filter_input(INPUT_GET, "dodano", FILTER_VALIDATE_INT);
    if ($id !== false && $id !== null && $id > 0) {
$polecenie = mysqli_prepare($polaczenie, "SELECT nick,punkty FROM turysci WHERE idTurysta=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
        $rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
        if ($rekord !== null) { $komunikat = "Odczytano: " . $rekord["nick"] . ", punkty: " . $rekord["punkty"]; }
        else { $komunikat = "Brak rekordu potwierdzenia."; }
    }
}
mysqli_close($polaczenie);
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<form action="s1.php" method="post"><label>Nick <input name="nick" maxlength="20" required></label><label>Punkty <input name="punkty" type="number" min="0" max="1000" required></label><button>Zapisz</button></form>
<section id="komunikat"><?= h($komunikat) ?></section>
</body></html>
```

Ścisłe porównania rozróżniają 0, false i null.
empty odrzucało także poprawną liczbę zero.

</details>

## Walidacja ma zatrzymać wykonanie zapisu

Naprawisz przepływ po błędzie, aby poprawny komunikat nie maskował niepoprawnego zapisu.
Zacznij od `s2.php` z paczki warsztatu, na kopii `Islandia_php`.
Otwórz `http://localhost/warsztat-php/s2.php`.
W pliku s2.php komunikat błędu już jest, lecz późniejszy kod mimo niego może przejść do zapisu.
Zatrzymaj tę drogę; używasz dostarczonego INSERT na tej samej kopii ćwiczeniowej.
Pusty nick i 5 oraz nick Błąd i -1 nie zmieniają liczby wierszy.
Poprawny nick i 0 nadal tworzą dokładnie jeden wpis.
Oceniaj stan tabeli, a nie sam napis na ekranie.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Prześledź instrukcje wykonywane po ustawieniu komunikatu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `s2.php`:

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "Islandia_php");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $pole = $_POST["nick"] ?? "";
    $nick = is_string($pole) ? trim($pole) : "";
    $punkty = filter_input(INPUT_POST, "punkty", FILTER_VALIDATE_INT,
        ["options" => ["min_range" => 0, "max_range" => 1000]]);
    if (!is_string($pole) || $nick === "" || mb_strlen($nick, "UTF-8") > 20 || $punkty === false || $punkty === null) {
        $komunikat = "Popraw nick lub punkty.";
    } else {
        $polecenie = mysqli_prepare($polaczenie, "INSERT INTO turysci(nick,punkty) VALUES(?,?)");
        if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
        if (!mysqli_stmt_bind_param($polecenie, "si", $nick, $punkty) || !mysqli_stmt_execute($polecenie)) {
            mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd zapisu.");
        }
        $noweId = mysqli_insert_id($polaczenie);
        mysqli_stmt_close($polecenie);
        mysqli_close($polaczenie);
        header("Location: s2.php?dodano=" . $noweId, true, 303);
        exit;
    }
} else {
    $id = filter_input(INPUT_GET, "dodano", FILTER_VALIDATE_INT);
    if ($id !== false && $id !== null && $id > 0) {
$polecenie = mysqli_prepare($polaczenie, "SELECT nick,punkty FROM turysci WHERE idTurysta=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
        $rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
        if ($rekord !== null) { $komunikat = "Odczytano: " . $rekord["nick"] . ", punkty: " . $rekord["punkty"]; }
        else { $komunikat = "Brak rekordu potwierdzenia."; }
    }
}
mysqli_close($polaczenie);
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<form action="s2.php" method="post"><label>Nick <input name="nick" maxlength="20" required></label><label>Punkty <input name="punkty" type="number" min="0" max="1000" required></label><button>Zapisz</button></form>
<section id="komunikat"><?= h($komunikat) ?></section>
</body></html>
```

Zapis znajduje się wyłącznie w gałęzi poprawnych danych.
Samo przypisanie tekstu błędu nie kończy funkcji ani żądania.

</details>

<a id="ćwiczenie-odświeżenie-wyniku-bez-drugiego-wpisu"></a>

## Zastosowanie - ponowne otwarcie wyniku bez zapisu

Oddzielisz zapis od późniejszego odczytu strony, aby odświeżenie nie powtarzało formularza.
Zacznij od `s3.php` z paczki warsztatu, na kopii `Islandia_php`.
Otwórz `http://localhost/warsztat-php/s3.php`.
Napraw s3.php tak, żeby po jednym poprawnym dodaniu można było odświeżać wynik bez kolejnego wpisu.
Miejsce komunikatu i gotowe operacje bazy pozostają te same.
Wyślij nowy nick Raz i 7, sprawdź jeden nowy wiersz, odśwież dwa razy.
Adres wyniku ma być pobrany metodą GET, a liczba wierszy nie rośnie.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź, jaka metoda jest ponawiana przy odświeżeniu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `s3.php`:

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "Islandia_php");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $pole = $_POST["nick"] ?? "";
    $nick = is_string($pole) ? trim($pole) : "";
    $punkty = filter_input(INPUT_POST, "punkty", FILTER_VALIDATE_INT,
        ["options" => ["min_range" => 0, "max_range" => 1000]]);
    if (!is_string($pole) || $nick === "" || mb_strlen($nick, "UTF-8") > 20 || $punkty === false || $punkty === null) {
        $komunikat = "Popraw nick lub punkty.";
    } else {
        $polecenie = mysqli_prepare($polaczenie, "INSERT INTO turysci(nick,punkty) VALUES(?,?)");
        if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
        if (!mysqli_stmt_bind_param($polecenie, "si", $nick, $punkty) || !mysqli_stmt_execute($polecenie)) {
            mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd zapisu.");
        }
        $noweId = mysqli_insert_id($polaczenie);
        mysqli_stmt_close($polecenie);
        mysqli_close($polaczenie);
        header("Location: s3.php?dodano=" . $noweId, true, 303);
        exit;
    }
} else {
    $id = filter_input(INPUT_GET, "dodano", FILTER_VALIDATE_INT);
    if ($id !== false && $id !== null && $id > 0) {
$polecenie = mysqli_prepare($polaczenie, "SELECT nick,punkty FROM turysci WHERE idTurysta=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
        $rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
        if ($rekord !== null) { $komunikat = "Odczytano: " . $rekord["nick"] . ", punkty: " . $rekord["punkty"]; }
        else { $komunikat = "Brak rekordu potwierdzenia."; }
    }
}
mysqli_close($polaczenie);
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<form action="s3.php" method="post"><label>Nick <input name="nick" maxlength="20" required></label><label>Punkty <input name="punkty" type="number" min="0" max="1000" required></label><button>Zapisz</button></form>
<section id="komunikat"><?= h($komunikat) ?></section>
</body></html>
```

Po sukcesie POST przekierowuje przez 303 na GET i kończy kod przez exit.
Późniejsze odświeżenia wykonują tylko odczyt potwierdzenia.

</details>

<a id="ćwiczenie-zero-nie-jest-pustym-polem"></a>
<a id="ćwiczenie-sam-adres-nie-dowodzi-zapisu"></a>

## Sam komunikat nie jest dowodem zapisu

Zweryfikujesz potwierdzenie na podstawie danych, żeby ręcznie wpisany adres nie udawał udanej operacji.
Zacznij od `s4.php` z paczki warsztatu, na kopii `Islandia_php`.
Otwórz `http://localhost/warsztat-php/s4.php`.
Napraw s4.php bez zmiany gotowego odczytu rekordu.
Brak rekordu wskazanego przez dodano ma dać informację o braku potwierdzenia, nie sukces.
Ręcznie wpisane ?dodano=999999 nie tworzy wiersza i pokazuje Brak rekordu potwierdzenia.
Po rzeczywistym zapisie potwierdzenie musi zawierać odczytany nick i punkty.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź, co program uznał za dowód: parametr czy wiersz wyniku.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `s4.php`:

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "Islandia_php");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $pole = $_POST["nick"] ?? "";
    $nick = is_string($pole) ? trim($pole) : "";
    $punkty = filter_input(INPUT_POST, "punkty", FILTER_VALIDATE_INT,
        ["options" => ["min_range" => 0, "max_range" => 1000]]);
    if (!is_string($pole) || $nick === "" || mb_strlen($nick, "UTF-8") > 20 || $punkty === false || $punkty === null) {
        $komunikat = "Popraw nick lub punkty.";
    } else {
        $polecenie = mysqli_prepare($polaczenie, "INSERT INTO turysci(nick,punkty) VALUES(?,?)");
        if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
        if (!mysqli_stmt_bind_param($polecenie, "si", $nick, $punkty) || !mysqli_stmt_execute($polecenie)) {
            mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd zapisu.");
        }
        $noweId = mysqli_insert_id($polaczenie);
        mysqli_stmt_close($polecenie);
        mysqli_close($polaczenie);
        header("Location: s4.php?dodano=" . $noweId, true, 303);
        exit;
    }
} else {
    $id = filter_input(INPUT_GET, "dodano", FILTER_VALIDATE_INT);
    if ($id !== false && $id !== null && $id > 0) {
$polecenie = mysqli_prepare($polaczenie, "SELECT nick,punkty FROM turysci WHERE idTurysta=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
        $rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
        if ($rekord !== null) { $komunikat = "Odczytano: " . $rekord["nick"] . ", punkty: " . $rekord["punkty"]; }
        else { $komunikat = "Brak rekordu potwierdzenia."; }
    }
}
mysqli_close($polaczenie);
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<form action="s4.php" method="post"><label>Nick <input name="nick" maxlength="20" required></label><label>Punkty <input name="punkty" type="number" min="0" max="1000" required></label><button>Zapisz</button></form>
<section id="komunikat"><?= h($komunikat) ?></section>
</body></html>
```

Dopiero odczytany rekord pozwala pokazać potwierdzenie.
Sama obecność numeru w adresie nie dowodzi istnienia danych.

</details>
