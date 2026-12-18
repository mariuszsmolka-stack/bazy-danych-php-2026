---
title: "Sprawdzian autorski - formularz i zapis"
---

# Sprawdzian autorski - formularz i zapis


<a id="zadanie"></a>
<a id="kryteria-przed-otwarciem-rozwiązania"></a>
<a id="uczestnicyphp"></a>

## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Sprawdzian autorski - sprawdzenie to jeszcze nie zapis

Rozdzielisz podgląd i zapis tych samych pól, żeby weryfikacja formularza nie tworzyła niechcianych wpisów.
Zacznij od `sprawdzian-b.php` z paczki warsztatu, na kopii `Islandia_sprawdzian`.
Otwórz `http://localhost/warsztat-php/sprawdzian-b.php`.
Utwórz świeżą kopię Islandia_sprawdzian z niezmienionego baza1.sql.
To zadanie autorskie, nie arkusz CKE.
Jeden gotowy formularz ma dwa przyciski: akcja=sprawdz oraz akcja=zapisz.
Dla obu sprawdź nick 1-20 znaków po trim i punkty całkowite 0-1000.
Pierwszy przycisk ma pokazać podgląd bez zapisu, drugi zapisać tylko poprawne dane i otworzyć potwierdzenie przez GET.
Nie ufaj temu, że użytkownik wcześniej wybrał podgląd; zapisz musi samodzielnie sprawdzić dane.
SQL i gotowy formularz pozostają niezmienione.
Zaliczenie wymaga wszystkich punktów:

- [ ] GET: 13 wierszy i brak komunikatu błędu.
- [ ] Podgląd Autorski/0: pokazuje dane oraz Nie zapisano; nadal 13 wierszy.
- [ ] Zapis Autorski/0: jeden nowy wiersz, punkty 0; potwierdzenie pochodzi z odczytu.
- [ ] Dwukrotne odświeżenie wyniku nie tworzy kolejnego wpisu.
- [ ] Puste punkty, -1 i pusty nick nie zapisują, także bez wcześniejszego podglądu.
- [ ] Podgląd poprawnych danych, a następnie zapis zmienionych na błędne, jest odrzucony.
- [ ] Nieznana akcja nie zapisuje.

Sprawdź rzeczywiste wiersze w phpMyAdmin i zapisz plan testów przed otwarciem rozwiązania.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Oddziel ocenę pól od decyzji, czy w ogóle wykonać zapis.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `sprawdzian-b.php`:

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
    $pole = $_POST["nick"] ?? "";
    $nick = is_string($pole) ? trim($pole) : "";
    $punkty = filter_input(INPUT_POST, "punkty", FILTER_VALIDATE_INT,
        ["options" => ["min_range" => 0, "max_range" => 1000]]);
    if (!in_array($akcja, ["sprawdz","zapisz"], true) || !is_string($pole) || $nick === "" || mb_strlen($nick, "UTF-8") > 20 || $punkty === false || $punkty === null) {
        $komunikat = "Popraw nick lub punkty.";
    } elseif ($akcja === "sprawdz") {
        $komunikat = "Podgląd: " . $nick . ", punkty: " . $punkty . ". Nie zapisano.";
    } else {
        $polecenie = mysqli_prepare($polaczenie, "INSERT INTO turysci(nick,punkty) VALUES(?,?)");
        if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
        if (!mysqli_stmt_bind_param($polecenie, "si", $nick, $punkty) || !mysqli_stmt_execute($polecenie)) {
            mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd zapisu.");
        }
        $noweId = mysqli_insert_id($polaczenie);
        mysqli_stmt_close($polecenie);
        mysqli_close($polaczenie);
        header("Location: sprawdzian-b.php?dodano=" . $noweId, true, 303);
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
<form action="sprawdzian-b.php" method="post"><label>Nick <input name="nick" maxlength="20" required></label><label>Punkty <input name="punkty" type="number" min="0" max="1000" required></label><button name="akcja" value="sprawdz">Sprawdź bez zapisu</button><button name="akcja" value="zapisz">Zapisz</button></form>
<section id="komunikat"><?= h($komunikat) ?></section>
</body></html>
```

Obie akcje przechodzą tę samą walidację, ale tylko zapisz wykonuje INSERT.
Podgląd nie stanowi uprawnienia do późniejszego przesłania dowolnych danych.

</details>
