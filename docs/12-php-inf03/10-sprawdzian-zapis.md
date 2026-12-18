---
title: "Sprawdzian autorski - formularz i zapis"
---

# Sprawdzian autorski - formularz i zapis

To autorski sprawdzian PHP, nie arkusz CKE.
Biuro wycieczek ma dwa niezależne zadania: dopisać uczestnika i sprawdzić istniejącego po ID.
Obie czynności obsłuży jedna strona, lecz wyszukiwanie nie może dodawać osoby.

Utwórz osobną pustą bazę `Islandia_sprawdzian` i zaimportuj niezmieniony [baza1.sql](https://raw.githubusercontent.com/mariuszsmolka-stack/bazy-danych-php-2026/main/baza/baza1.sql).
Nie używaj kopii z ćwiczeń zapisu, bo ma już dodatkowe wpisy.
[Pobierz kompletny szkielet]({{ '/12-php-inf03/pliki/sprawdzian-zapis.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\sprawdzian-zapis`.
Uzupełnij PHP w `uczestnicy.php` i otwórz `http://localhost/sprawdzian-zapis/uczestnicy.php`.

## Zadanie

Gotowy formularz dodania wysyła `akcja=dodaj`, `nick`, `punkty`.
Formularz wyszukania wysyła `akcja=znajdz`, `id`.
Oba używają POST i tej samej strony w action.
Nick: 1-20 znaków po trim, punkty: liczba całkowita 0-1000, ID: dodatnia liczba całkowita.
Pierwszy GET nie zapisuje i nie szuka brakującego ID.
Po błędzie pokaż komunikat w gotowej sekcji komunikat, bez zapisu.
Po poprawnym zapisie przekieruj na GET z ID utworzonego wiersza, odczytaj potwierdzenie i sprawdź je w phpMyAdmin.
Wyszukiwanie ma pokazać nick i punkty albo brak turysty; nigdy INSERT.

Dostajesz gotowe polecenia:

```sql
INSERT INTO turysci(nick,punkty) VALUES(?,?)
```

```sql
SELECT nick,punkty FROM turysci WHERE idTurysta=?
```

## Kryteria przed otwarciem rozwiązania

- [ ] Pierwsze otwarcie: 13 wierszy, pusty komunikat.
- [ ] Wyszukanie ID 7: Ela, 51; nadal 13 wierszy.
- [ ] ID abc i 0: błąd formatu; ID 999: brak turysty; żadnego zapisu.
- [ ] Nick Autorski i punkty 0: dokładnie jeden nowy wiersz z punktami 0.
- [ ] Puste punkty, -1, 4abc i pusty nick: brak dodatkowych wierszy.
- [ ] Odświeżenie potwierdzenia dwa razy nie zwiększa liczby rekordów.
- [ ] Wyszukanie dopisanego ID pokazuje Autorski i 0, bez kolejnego dopisania.
- [ ] Parametry i sprawdzenia błędów są poprawne; połączenie jest zamknięte, tekst wyświetlany bezpiecznie.

Zaliczenie: wszystkie kontrole przechodzą na oddzielnej świeżej kopii.
Nie oceniaj HTML/CSS, które już dostałeś.
Zapisz własnymi słowami, dlaczego `0`, pusty napis i nieznany rekord oznaczają trzy różne sytuacje.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Najpierw rozdziel akcje, uruchom odczyt, dopiero potem dodaj zapis z przekierowaniem.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

### uczestnicy.php

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "Islandia_sprawdzian");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $akcja = $_POST["akcja"] ?? "";
    if ($akcja === "znajdz") {
        $id = filter_input(INPUT_POST, "id", FILTER_VALIDATE_INT);
        if ($id === false || $id === null || $id <= 0) { $komunikat = "Podaj dodatnie ID."; }
        else {
$polecenie = mysqli_prepare($polaczenie, "SELECT nick,punkty FROM turysci WHERE idTurysta=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
            $turysta = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
            $komunikat = $turysta === null ? "Brak turysty." : "Znaleziono: " . $turysta["nick"] . ", punkty: " . $turysta["punkty"];
        }
    } elseif ($akcja === "dodaj") {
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
        header("Location: uczestnicy.php?dodano=" . $noweId, true, 303);
        exit;
    }
    } else { $komunikat = "Nieznana operacja."; }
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
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Autorski sprawdzian - obsługa uczestników</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Autorski sprawdzian - obsługa uczestników</h1>
<form action="uczestnicy.php" method="post"><input type="hidden" name="akcja" value="dodaj"><label>Nick <input name="nick" maxlength="20" required></label><label>Punkty <input name="punkty" type="number" min="0" max="1000" required></label><button>Zapisz</button></form>
<section id="komunikat"><?= h($komunikat) ?></section>
<form action="uczestnicy.php" method="post"><input type="hidden" name="akcja" value="znajdz"><label>ID <input name="id" type="number" min="1" required></label><button>Znajdź</button></form>
</body></html>
```

Po jednej poprawnej próbie jest 14 wierszy.
Wyszukiwanie i odświeżenia nie zwiększają tej liczby.

</details>

**Typowe błędy:** wymaganie pól nick i punkty przy wyszukiwaniu, `empty` odrzucające 0 oraz brak exit po przekierowaniu.

To koniec obowiązkowej ścieżki.
Jeżeli samodzielnie przeszedłeś oba sprawdziany, spróbuj części PHP innego arkusza bez otwierania gotowych programów.
Sesje, edycję, usuwanie i podział na pliki znajdziesz w rozszerzeniach PHP w spisie.
