---
title: "Gry - dwa formularze i zapis"
---

# Gry - dwa formularze i zapis

To opracowanie części PHP, a nie odtworzenie całego arkusza wraz z grafiką i oceną wyglądu.
Układ i CSS są autorskimi pomocami; oryginalnych załączników nie publikujemy w kursie.

- [Arkusz i materiały źródłowe](https://arkusze.pl/egzamin-zawodowy-inf-03-2025-czerwiec/).
- [Oryginalny zestaw danych i obrazów](https://arkusze.pl/zawodowy/inf03-2025-czerwiec-egzamin-zawodowy-praktyczny-zalaczniki.zip).
- [Gotowy autorski szkielet]({{ '/12-php-inf03/pliki/arkusz-gry.zip' | relative_url }}).

Włącz Apache i MySQL w XAMPP.
Rozpakuj własny szkielet do `C:\xampp\htdocs\arkusz-gry`.
Z oryginalnego archiwum znajdź plik importu i obrazy, nawet jeśli są w zagnieżdżonych katalogach.
Archiwa udostępnione w archiwum arkusze.pl mogą być już rozpakowane; hasło do materiału stanowiskowego znajdziesz w arkuszu.
W phpMyAdmin utwórz nową pustą bazę `gry` z kodowaniem obsługującym polskie znaki i zaimportuj oryginalny plik SQL.
Nie przerabiaj struktury ani zawartości importu.
Import to `baza.sql`.
Skopiuj wszystkie pliki JPG obok programu, w tym `zamczysko.jpg`.
Zadania zapisu wykonuj na tej osobnej, świeżej kopii, nie na bazie używanej do wcześniejszych prac.
Uzupełnij dane własnego lokalnego konta w połączeniu PHP.
Wszystkie rozwiązania stosują proceduralne mysqli.
W arkuszu konto root bez hasła opisuje lokalne stanowisko egzaminacyjne; to nie wzór wdrażania aplikacji.
Jeżeli masz inny port MySQL, dopisz go jako piąty argument po nazwie bazy.
Otwórz `http://localhost/arkusz-gry/gry.php`.
Najpierw szkielet ma się wyświetlić z pustymi miejscami wyników.
Gotowe rozwiązanie możesz później wkleić do wskazanego pliku bez zmiany szkieletu i stylu.

Arkusz **INF.03-01-25.06-SG** ma dwa formularze na tej samej stronie i dwa skrypty wyświetlające dane niezależnie od formularzy.
Pracujemy nad częścią PHP na świeżym imporcie: początkowo jest 8 gier.
W pełnym arkuszu osobna wcześniejsza czynność SQL dopisuje Zamczysko.
Nie wykonujemy tu ponownie części SQL; dlatego świeży ranking nie zawiera jeszcze tego wpisu i różni się od ilustracji arkusza.
Nie przerabiamy importu, żeby uzyskać obrazek z dokumentu.

| Część | Wejście | Co robi PHP | Kontrola |
| --- | --- | --- | --- |
| Lewy blok przy każdym wejściu | Gotowy wynik top 5 | Nazwy i punkty w li, punkty w span | 5 pozycji; na świeżym imporcie pierwszy Mag |
| Środkowy blok przy każdym wejściu | Wynik wszystkich gier | Obraz, alt z nazwy, title z ID, podpis pod obrazem | Początkowo 8 obrazów; ID widoczne po najechaniu |
| Formularz w stopce | POST akcja=opis i id | Odczyt parametryzowany, nagłówek i krótki opis | Dla 6 Mag, 357 punktów, 150 zł; opis 100 znaków |
| Formularz dodawania | POST akcja=dodaj i 4 pola | Walidacja, parametry zapisu, punkty zawsze 0 | Nowy wiersz ma przesłane pola i punkty 0 |

<a id="przenieś-mechanizm"></a>

## Dostajesz polecenia

```sql
SELECT nazwa,punkty FROM gry ORDER BY punkty DESC LIMIT 5
```

```sql
SELECT id,nazwa,zdjecie FROM gry
```

```sql
SELECT nazwa,LEFT(opis,100) AS opis,punkty,cena FROM gry WHERE id=?
```

```sql
INSERT INTO gry(nazwa,opis,punkty,cena,zdjecie) VALUES(?,?,0,?,?)
```

Nie obliczaj punktów nowej gry z formularza.
Stałe zero jest już częścią dostarczonego polecenia; formularz nie ma pola punkty.
Przy zapisie `ssds` oznacza kolejno dwa napisy, liczbę zmiennoprzecinkową i napis.
`filter_var` sprawdza otrzymany napis ceny; `0` jest poprawną ceną, pusty napis nie.
Przyjęte tu granice ceny i kontrola istniejącego pliku są dodatkowymi regułami ćwiczenia, nie osobnymi kryteriami CKE.
`__DIR__` wskazuje katalog bieżącego pliku; dzięki temu kontrola zdjęcia dotyczy właściwego folderu.

## Uruchamiaj kolejne części

1. Wykonaj dwa odczyty i wstaw dwie pętle. Uruchom GET: top 5 i 8 obrazów; stopka nie ma szczegółów, nic nie zostało zapisane.
2. Dodaj gałąź POST `opis`. Wstaw ID 6 w formularzu stopki. Sprawdź nagłówek i opis. Liczba gier ma nadal wynosić 8.
3. Sprawdź `abc`, 0 i 999 jako ID. Dwa pierwsze dają błąd formatu, ostatnie brak gry. Lista i galeria nadal działają.
4. Dodaj gałąź `dodaj`. Wyślij nazwę Próba, opis Test, cenę 0 i zdjęcie Mag.jpg. W phpMyAdmin, w tabeli gry, sprawdź faktyczny nowy wiersz: te cztery pola i punkty 0. Galeria ma teraz 9 obrazów.
5. Odśwież po przekierowaniu. Nadal 9 gier. Wyślij pustą nazwę, pustą cenę i cenę ujemną w osobnych próbach. Każda ma pozostawić liczbę gier bez zmian.

Każdy formularz ma własne pole `akcja`.
Obsługa jednego nie sprawdza pól drugiego.
Pierwsze GET wykonuje tylko odczyty.
POST opisu wykonuje dodatkowy odczyt, nigdy zapis.
Poprawny POST dodawania wykonuje zapis i przekierowanie, po którym nowy GET odczytuje potwierdzenie i odświeża zawartość.
POST nie szyfruje danych i nie zastępuje walidacji.

**Typowe błędy:** zapis podczas każdego odświeżenia, dwa warunki POST bez rozróżnienia akcji, nadpisanie wyniku szczegółów rekordem galerii i `empty()` odrzucające cenę 0.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Najpierw uzyskaj poprawne pierwsze GET, potem dodaj tylko formularz opisu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

### gry.php

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "gry");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
$komunikat = "";
$szczegoly = null;
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $akcja = $_POST["akcja"] ?? "";
    if ($akcja === "opis") {
        $id = filter_input(INPUT_POST, "id", FILTER_VALIDATE_INT);
        if ($id === false || $id === null || $id <= 0) { $komunikat = "Podaj dodatnie ID gry."; }
        else {
$polecenie = mysqli_prepare($polaczenie, "SELECT nazwa,LEFT(opis,100) AS opis,punkty,cena FROM gry WHERE id=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
            $szczegoly = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
            if ($szczegoly === null) { $komunikat = "Nie znaleziono gry."; }
        }
    } elseif ($akcja === "dodaj") {
        $pola = [];
        foreach (["nazwa","opis","cena","zdjecie"] as $klucz) {
            $wartosc = $_POST[$klucz] ?? "";
            $pola[$klucz] = is_string($wartosc) ? trim($wartosc) : "";
        }
        $nazwa = $pola["nazwa"]; $opis = $pola["opis"]; $zdjecie = $pola["zdjecie"];
        $cena = filter_var($pola["cena"], FILTER_VALIDATE_FLOAT);
        if ($nazwa === "" || mb_strlen($nazwa,"UTF-8") > 20 || $opis === "" ||
            $pola["cena"] === "" || $cena === false || !is_finite($cena) || $cena < 0 || $cena > 1000000 ||
            strlen($zdjecie) > 50 || preg_match('/\A[A-Za-z0-9_-]+\.jpg\z/', $zdjecie) !== 1 || !is_file(__DIR__ . "/" . $zdjecie)) {
            $komunikat = "Popraw cztery pola gry; zdjęcie musi istnieć obok programu.";
        } else {
            $polecenie = mysqli_prepare($polaczenie, "INSERT INTO gry(nazwa,opis,punkty,cena,zdjecie) VALUES(?,?,0,?,?)");
            if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania zapisu."); }
            if (!mysqli_stmt_bind_param($polecenie,"ssds",$nazwa,$opis,$cena,$zdjecie) || !mysqli_stmt_execute($polecenie)) {
                mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd zapisu.");
            }
            $noweId = mysqli_insert_id($polaczenie);
            mysqli_stmt_close($polecenie); mysqli_close($polaczenie);
            header("Location: gry.php?dodano=" . $noweId, true, 303); exit;
        }
    } else { $komunikat = "Nieznana operacja."; }
} else {
    $id = filter_input(INPUT_GET, "dodano", FILTER_VALIDATE_INT);
    if ($id !== false && $id !== null && $id > 0) {
$polecenie = mysqli_prepare($polaczenie, "SELECT nazwa,punkty FROM gry WHERE id=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
        $potwierdzenie = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
        $komunikat = $potwierdzenie === null ? "Brak rekordu potwierdzenia." : "Odczytano: " . $potwierdzenie["nazwa"] . ", punkty: " . $potwierdzenie["punkty"];
    }
}
$ranking = mysqli_query($polaczenie, "SELECT nazwa,punkty FROM gry ORDER BY punkty DESC LIMIT 5");
if ($ranking === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$galeria = mysqli_query($polaczenie, "SELECT id,nazwa,zdjecie FROM gry");
if ($galeria === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Ranking gier komputerowych</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Ranking gier komputerowych</h1>
<main><aside><h2>Top 5 gier</h2><ul id="ranking"><?php
while ($gra = mysqli_fetch_array($ranking, MYSQLI_ASSOC)) {
    echo "<li>" . h($gra["nazwa"]) . ' <span class="punkty">' . (int)$gra["punkty"] . "</span></li>";
}
?></ul></aside>
<section id="galeria"><?php
while ($gra = mysqli_fetch_array($galeria, MYSQLI_ASSOC)) {
    echo '<figure><img src="' . h($gra["zdjecie"]) . '" alt="' . h($gra["nazwa"]) . '" title="' . (int)$gra["id"] . '"><p>' . h($gra["nazwa"]) . '</p></figure>';
}
?></section>
<aside><h2>Dodaj grę</h2><form method="post" action="gry.php">
<input type="hidden" name="akcja" value="dodaj">
<label>Nazwa <input name="nazwa" maxlength="20" required></label>
<label>Opis <input name="opis" required></label>
<label>Cena <input name="cena" type="number" min="0" max="1000000" step="0.01" required></label>
<label>Zdjęcie <input name="zdjecie" maxlength="50" required></label><button>DODAJ</button></form></aside></main>
<footer><form method="post" action="gry.php"><input type="hidden" name="akcja" value="opis"><label>ID gry <input name="id" type="number" min="1" required></label><button>Pokaż opis</button></form>
<section id="szczegoly"><?php
if ($szczegoly !== null) {
    echo "<h2>" . h($szczegoly["nazwa"]) . ", " . (int)$szczegoly["punkty"] . " punktów, " . h($szczegoly["cena"]) . " zł</h2><p>" . h($szczegoly["opis"]) . "</p>";
}
?></section><p id="komunikat"><?= h($komunikat) ?></p></footer>
<?php mysqli_close($polaczenie); ?>
</body></html>
```

</details>

## Kontrola według rzeczywistych kryteriów

[Dokument oceniania, R.5.1-R.5.10](https://arkusze.pl/zawodowy/inf03-2025-czerwiec-egzamin-zawodowy-praktyczny-zasady-oceniania.pdf) sprawdza połączenie i zamknięcie, właściwe polecenia, warunkową obsługę formularzy i odczyt POST, ranking, obrazy z nazwami, wynik opisu, zapis z punktami 0 i znaczące nazwy.
Sprawdzaj każde zachowanie osobno, nie sam brak błędów składni.
Przekierowanie i parametryzacja to dodatkowe dobre praktyki w rozwiązaniu.
W naszym układzie `akcja=opis` jest wysyłana tylko z formularza opisu, a `akcja=dodaj` z formularza dodania.


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Autorskie zastosowanie po arkuszu

Dopasujesz wartości do gotowych parametrów zapisu, aby dodatkowe pole żądania nie zmieniało danych kontrolowanych przez serwer.
Zacznij od `arkusz-gry/gry.php` z paczki warsztatu, na kopii `gry`.
Otwórz `http://localhost/warsztat-php/arkusz-gry/gry.php`.
To autorska próba po wymaganiach arkusza.
Gotowy INSERT nadaje punkty 0; użytkownik podaje cenę osobno.
Napraw PHP wiążące parametry tak, aby wysłane dodatkowo punkty nie zastępowały ceny; SQL pozostaje bez zmian.
Z formularza proba-punkty.html wyślij nową grę z ceną 0 i punkty=999.
W nowym wierszu zarówno cena, jak i punkty mają wynosić 0.
Kontrolnie cena 12 ma zostać zapisana jako 12, punkty wciąż 0.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Porównaj kolejność czterech miejsc w INSERT z czterema przekazanymi wartościami.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `arkusz-gry/gry.php`:

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "gry");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
$komunikat = "";
$szczegoly = null;
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $akcja = $_POST["akcja"] ?? "";
    if ($akcja === "opis") {
        $id = filter_input(INPUT_POST, "id", FILTER_VALIDATE_INT);
        if ($id === false || $id === null || $id <= 0) { $komunikat = "Podaj dodatnie ID gry."; }
        else {
$polecenie = mysqli_prepare($polaczenie, "SELECT nazwa,LEFT(opis,100) AS opis,punkty,cena FROM gry WHERE id=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
            $szczegoly = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
            if ($szczegoly === null) { $komunikat = "Nie znaleziono gry."; }
        }
    } elseif ($akcja === "dodaj") {
        $pola = [];
        foreach (["nazwa","opis","cena","zdjecie"] as $klucz) {
            $wartosc = $_POST[$klucz] ?? "";
            $pola[$klucz] = is_string($wartosc) ? trim($wartosc) : "";
        }
        $nazwa = $pola["nazwa"]; $opis = $pola["opis"]; $zdjecie = $pola["zdjecie"];
        $cena = filter_var($pola["cena"], FILTER_VALIDATE_FLOAT);
        if ($nazwa === "" || mb_strlen($nazwa,"UTF-8") > 20 || $opis === "" ||
            $pola["cena"] === "" || $cena === false || !is_finite($cena) || $cena < 0 || $cena > 1000000 ||
            strlen($zdjecie) > 50 || preg_match('/\A[A-Za-z0-9_-]+\.jpg\z/', $zdjecie) !== 1 || !is_file(__DIR__ . "/" . $zdjecie)) {
            $komunikat = "Popraw cztery pola gry; zdjęcie musi istnieć obok programu.";
        } else {
            $polecenie = mysqli_prepare($polaczenie, "INSERT INTO gry(nazwa,opis,punkty,cena,zdjecie) VALUES(?,?,0,?,?)");
            if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania zapisu."); }
            if (!mysqli_stmt_bind_param($polecenie,"ssds",$nazwa,$opis,$cena,$zdjecie) || !mysqli_stmt_execute($polecenie)) {
                mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd zapisu.");
            }
            $noweId = mysqli_insert_id($polaczenie);
            mysqli_stmt_close($polecenie); mysqli_close($polaczenie);
            header("Location: gry.php?dodano=" . $noweId, true, 303); exit;
        }
    } else { $komunikat = "Nieznana operacja."; }
} else {
    $id = filter_input(INPUT_GET, "dodano", FILTER_VALIDATE_INT);
    if ($id !== false && $id !== null && $id > 0) {
$polecenie = mysqli_prepare($polaczenie, "SELECT nazwa,punkty FROM gry WHERE id=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
        $potwierdzenie = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
        $komunikat = $potwierdzenie === null ? "Brak rekordu potwierdzenia." : "Odczytano: " . $potwierdzenie["nazwa"] . ", punkty: " . $potwierdzenie["punkty"];
    }
}
$ranking = mysqli_query($polaczenie, "SELECT nazwa,punkty FROM gry ORDER BY punkty DESC LIMIT 5");
if ($ranking === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$galeria = mysqli_query($polaczenie, "SELECT id,nazwa,zdjecie FROM gry");
if ($galeria === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Ranking gier komputerowych</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Ranking gier komputerowych</h1>
<main><aside><h2>Top 5 gier</h2><ul id="ranking"><?php
while ($gra = mysqli_fetch_array($ranking, MYSQLI_ASSOC)) {
    echo "<li>" . h($gra["nazwa"]) . ' <span class="punkty">' . (int)$gra["punkty"] . "</span></li>";
}
?></ul></aside>
<section id="galeria"><?php
while ($gra = mysqli_fetch_array($galeria, MYSQLI_ASSOC)) {
    echo '<figure><img src="' . h($gra["zdjecie"]) . '" alt="' . h($gra["nazwa"]) . '" title="' . (int)$gra["id"] . '"><p>' . h($gra["nazwa"]) . '</p></figure>';
}
?></section>
<aside><h2>Dodaj grę</h2><form method="post" action="gry.php">
<input type="hidden" name="akcja" value="dodaj">
<label>Nazwa <input name="nazwa" maxlength="20" required></label>
<label>Opis <input name="opis" required></label>
<label>Cena <input name="cena" type="number" min="0" max="1000000" step="0.01" required></label>
<label>Zdjęcie <input name="zdjecie" maxlength="50" required></label><button>DODAJ</button></form></aside></main>
<footer><form method="post" action="gry.php"><input type="hidden" name="akcja" value="opis"><label>ID gry <input name="id" type="number" min="1" required></label><button>Pokaż opis</button></form>
<section id="szczegoly"><?php
if ($szczegoly !== null) {
    echo "<h2>" . h($szczegoly["nazwa"]) . ", " . (int)$szczegoly["punkty"] . " punktów, " . h($szczegoly["cena"]) . " zł</h2><p>" . h($szczegoly["opis"]) . "</p>";
}
?></section><p id="komunikat"><?= h($komunikat) ?></p></footer>
<?php mysqli_close($polaczenie); ?>
</body></html>
```

Do trzeciego parametru trafia zweryfikowana cena, a punkty pozostają stałym zerem z gotowego polecenia.
Dodatkowe pole POST nie staje się automatycznie wartością bazy.

</details>
