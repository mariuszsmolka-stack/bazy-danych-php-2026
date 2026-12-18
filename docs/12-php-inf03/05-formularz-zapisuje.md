---
title: "Formularz zapisuje dane"
---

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

## Ćwiczenie. Zero nie jest pustym polem

Wejście: nick PróbaZero, punkty 0; potem inny nick i puste punkty.
Zaliczenie: pierwszy dopisany, drugi nie, sprawdzone w tabeli.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Zwrócona liczba 0 różni się od false.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Zachowaj ścisłe porównania w pełnym programie.
Pierwszy POST tworzy wiersz z punktami 0 i przekierowanie 303.
Drugi pokazuje Popraw nick lub punkty, bez nowego wiersza.

</details>

## Ćwiczenie. Błędny formularz niczego nie dopisuje

Wejście: pusty nick i 5, potem poprawny nick i -1, na końcu poprawny nick i napis 4abc zamiast punktów.
Zaliczenie: po trzech próbach liczba wierszy pozostaje taka sama.
Pomiń ograniczenia przeglądarki w narzędziach, aby sprawdzić PHP.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź warunek przed prepare, nie sam atrybut required.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Wszystkie trzy POST trafiają do komunikatu błędu.
Żaden nie wykonuje INSERT.
Przed i po próbach porównaj liczbę wierszy w Przeglądaj; musi być identyczna.

</details>

## Ćwiczenie. Odświeżenie wyniku bez drugiego wpisu

Wejście: poprawny nowy nick i 7 punktów.
Wyślij raz, odśwież otrzymaną stronę dwa razy.
Zaliczenie: jeden nowy wiersz, żądanie po zapisie zmieniło się na GET.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź status 303 i następny adres w karcie Sieć.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Po INSERT program wysyła Location z nowym ID i kończy wykonanie.
Przeglądarka pobiera potwierdzenie przez GET.
Odświeżenia ponawiają tylko SELECT, więc liczba wierszy nie rośnie.

</details>

## Ćwiczenie. Sam adres nie dowodzi zapisu

Wejście: ręcznie wpisany `zapis.php?dodano=999999`.
Zaliczenie: komunikat Brak rekordu potwierdzenia, bez napisu sugerującego zapis i bez nowego wiersza.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Potwierdzenie ma korzystać z odczytanego rekordu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

GET przygotowuje wyłącznie odczyt i nie wykonuje INSERT.
Nie ma rekordu o tym ID, więc program pokazuje Brak rekordu potwierdzenia.
Samo istnienie parametru dodano nie jest dowodem operacji.

</details>
