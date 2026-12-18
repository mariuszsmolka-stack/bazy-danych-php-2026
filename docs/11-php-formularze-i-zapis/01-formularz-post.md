---
title: Formularz HTML, POST i walidacja
---

# Formularz HTML, POST i walidacja

Dyżurny wpisuje oznaczenie sali na stronie.
Zanim cokolwiek trafi do bazy, sprawdzimy samą podróż napisu z przeglądarki do PHP.
Znasz już link z parametrem `GET` i wyświetlanie danych w HTML.
Teraz wyślesz wartość z formularza i oddzielisz jej odczyt, ocenę i wyświetlenie.

Dostajesz kompletne formularze i układ strony.
Nie pisz HTML od początku i nie zmieniaj wyglądu.
Pracujesz nad odczytem, walidacją i umieszczeniem wyniku.

<a id="ćwiczenie-2-ustal-granice"></a>

## Najpierw zobacz, co wysyła formularz

Włącz Apache w XAMPP.
W `C:\xampp\htdocs\zs5-php` zapisz dwa poniższe pliki.
Baza nie jest potrzebna.
Otwórz `http://localhost/zs5-php/pierwszy-formularz.html`, wpisz `32A` i wyślij.
Przeglądarka przejdzie do `odbierz.php`, a strona pokaże `Odebrano: 32A`.
To na razie odczyt, nie sprawdzenie formatu numeru.

**Plik `pierwszy-formularz.html` (pełny kod):**

```html
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Oznaczenie sali</title></head>
<body>
<form action="odbierz.php" method="post">
    <label for="drzwi">Numer sali</label>
    <input id="drzwi" name="numer_sali">
    <button type="submit">Wyślij</button>
</form>
</body>
</html>
```

**Plik `odbierz.php` (pełny kod):**

```php
<?php
header("Content-Type: text/html; charset=UTF-8");
$pole = $_POST["numer_sali"] ?? "";
if (!is_string($pole)) {
    exit("Oczekiwano jednego napisu.");
}
echo "Odebrano: " . htmlspecialchars($pole, ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
```

`action` wskazuje plik odbierający formularz.
`method="post"` powoduje przesłanie pól w treści żądania.
PHP odczytuje je z tablicy `$_POST`.
Zapis `?? ""` daje pusty napis, gdy podanego klucza nie ma.

| Element | Do czego służy |
| --- | --- |
| `id="drzwi"` | Łączy pole z etykietą `for="drzwi"`; służy też CSS i JavaScript. |
| `name="numer_sali"` | Jest nazwą wysyłanego pola. To jej szuka PHP. |
| Wpisane `32A` | Jest wartością pola `numer_sali`. |

We wcześniejszym `GET` identyfikator był częścią adresu, np. `?id=1`.
Taki adres można zapisać jako link do karty.
`POST` wykorzystamy do przesyłania formularzy zmieniających dane.
Nie dopisuje pól do adresu, ale nie szyfruje ich i nie czyni ich zaufanymi.
W obu przypadkach PHP musi sprawdzić wejście.

## Odczyt, walidacja, wyświetlenie

Umówmy się: oznaczenie zawiera od 1 do 10 liter A-Z bez polskich znaków, cyfr lub łączników.
Małe litery też dopuszczamy.
`32A` pasuje; `32 A` nie pasuje.
To reguła tego formularza, nie zmiana schematu szkolnej bazy.
Zapisz `formularz.php` w tym samym folderze i otwórz go przez `http://localhost/zs5-php/formularz.php`.
Ten plik zarówno wyświetla formularz przy `GET`, jak i obsługuje jego wysłanie przy `POST`.

**Plik `formularz.php` (pełny kod):**

```php
<?php
header("Content-Type: text/html; charset=UTF-8");
$numer = "";
$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $pole = $_POST["numer_sali"] ?? "";
    if (!is_string($pole)) {
        $komunikat = "Oczekiwano jednego napisu.";
    } else {
        $numer = trim($pole);
        if (preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) === 1) {
            $komunikat = "Sprawdzony numer: " . $numer;
        } else {
            $komunikat = "Wpisz od 1 do 10 liter A-Z, cyfr lub łączników.";
        }
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Sprawdź salę</title></head>
<body>
<h1>Sprawdź salę</h1>
<?php if ($komunikat !== ""): ?>
    <p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<?php endif; ?>
<form action="formularz.php" method="post">
    <label for="numer_sali">Numer sali</label>
    <input id="numer_sali" name="numer_sali" maxlength="10" required
           value="<?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <button type="submit">Sprawdź</button>
</form>
</body>
</html>
```

1. **Odczyt:** bierzemy pole z `$_POST` i sprawdzamy `is_string()`. Przeglądarka może przesłać także tablicę, choć normalne pole daje napis.
2. **Przygotowanie i walidacja:** `trim()` usuwa skrajne spacje. `preg_match()` sprawdza wzorzec; wynik `1` oznacza dopasowanie.
3. **Wyświetlenie:** `htmlspecialchars()` sprawia, że wartość pozostaje tekstem w HTML. Nie zastępuje walidacji ani późniejszych parametrów SQL.

We wzorcu `\A` i `\z` oznaczają początek i koniec całego napisu.
`[A-Za-z0-9-]` podaje dozwolone znaki, a `{1,10}` ich liczbę.
Nie musisz jeszcze tworzyć innych wzorców.
`<?= wyrażenie ?>` jest krótszym zapisem wypisania wartości w HTML.
`if (...):` oraz `endif;` obejmują warunkowy fragment HTML, tak jak klamry obejmują kod PHP.
`ENT_QUOTES` uwzględnia cudzysłowy, `ENT_SUBSTITUTE` zastępuje uszkodzone znaki; kodowanie to UTF-8.

Wpisz kolejno `32A`, `32 A` i same spacje.
Pierwsza próba daje komunikat `Sprawdzony numer: 32A`.
Dwie pozostałe dają informację o dozwolonych znakach, a pole pozostaje na stronie.
Przy pustym polu przeglądarka zwykle zatrzyma wysłanie dzięki `required`.
Wyłącz `required` w narzędziach przeglądarki i wyślij pustą wartość: PHP również ma ją odrzucić.
**Typowy błąd:** samo `required` bez sprawdzania po stronie serwera.
Przeglądarka pomaga użytkownikowi, lecz można wysłać żądanie z pominięciem jej formularza.

## Gdy sprawdzasz liczbę

W zadaniu dodasz liczbę miejsc, wyłącznie w formularzu, bez bazy.
Do tego użyj innego sprawdzenia:

```php
$miejsca = filter_input(INPUT_POST, "miejsca", FILTER_VALIDATE_INT, [
    "options" => ["min_range" => 1, "max_range" => 40]
]);
```

To fragment wykonywany po wysłaniu `POST`.
`filter_input()` odczytuje wskazane pole i sprawdza liczbę całkowitą w zakresie 1-40.
Dla `12` otrzymasz liczbę `12`, dla `4abc` lub `41` wartość `false`, a przy braku pola `null`.
Sprawdzaj `=== false` oraz `=== null`, żeby nie mieszać błędu z wartością liczbową.
Do odtworzenia pola po błędzie zachowaj także pierwotny napis z `$_POST`.


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

<a id="ćwiczenie-1-pole-znika-po-wysłaniu"></a>

## Pierwsza próba - pole nie dociera do programu

Rozpoznasz przerwaną drogę pola formularza, żeby nie zmieniać walidacji, która jeszcze nie dostała wartości.
Zacznij od `post1-formularz.html` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/post1-formularz.html`.
Otwórz gotowy post1-formularz.html; wysyła POST do post1.php.
Napraw wyłącznie odczyt PHP, aby odebrać numer_sali z istniejącego formularza.
Wyślij 205 i 32A: zobacz odpowiednio Odebrano: 205 oraz Odebrano: 32A.
W karcie Sieć wykaż, że pole dochodziło do serwera także przed poprawką.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Porównaj klucz w danych żądania z kluczem czytanym przez PHP.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `post1.php`:

```php
<?php
header("Content-Type: text/html; charset=UTF-8");
$pole = $_POST["numer_sali"] ?? "";
if (!is_string($pole)) {
    exit("Oczekiwano jednego napisu.");
}
echo "Odebrano: " . htmlspecialchars($pole, ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
```

PHP czyta numer_sali, które faktycznie wysyła gotowy formularz.
Samo id kontrolki nie decyduje o nazwie pola.

</details>

## Zastosowanie - sprawdzaj obie strony granicy

Dobierzesz przypadki graniczne walidacji, żeby poprawne 32A nie było jedynym dowodem działania reguły.
Zacznij od `post2.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/post2.php`.
Gotowy post2.php nie ogranicza wpisu po stronie przeglądarki; sprawdzasz PHP, nie required.
Przed wysłaniem przewidź akceptację A, ABCDEFGHIJ, ABCDEFGHIJK, 32 A, Ż1 i pustej wartości.
Pierwsze dwa wpisy przechodzą, pozostałe nie.
Dodaj własny test 10 znaków z łącznikiem oraz taki sam napis wydłużony do 11; wyjaśnij różnicę.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Rozpatrz długość i dozwolone znaki niezależnie.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `post2.php`:

```php
<?php
header("Content-Type: text/html; charset=UTF-8");
$numer = "";
$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $pole = $_POST["numer_sali"] ?? "";
    if (!is_string($pole)) {
        $komunikat = "Oczekiwano jednego napisu.";
    } else {
        $numer = trim($pole);
        if (preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) === 1) {
            $komunikat = "Sprawdzony numer: " . $numer;
        } else {
            $komunikat = "Wpisz od 1 do 10 liter A-Z, cyfr lub łączników.";
        }
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Sprawdź salę</title></head>
<body>
<h1>Sprawdź salę</h1>
<?php if ($komunikat !== ""): ?>
    <p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<?php endif; ?>
<form action="post2.php" method="post">
    <label for="numer_sali">Numer sali</label>
    <input id="numer_sali" name="numer_sali"
           value="<?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <button type="submit">Sprawdź</button>
</form>
</body>
</html>
```

Walidacja po trim wymaga 1-10 znaków z podanego zestawu.
Przejście jednego przykładu nie sprawdza górnej granicy ani błędnego znaku.

</details>

<a id="zadanie-popraw-jedno-pole-bez-utraty-drugiego"></a>

## Zastosowanie - popraw jedno pole bez utraty drugiego

Zachowasz wpis użytkownika po błędzie drugiego pola, żeby poprawka nie wymagała ponownego wypełnienia formularza.
Zacznij od `post3.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/post3.php`.
Gotowy post3.php ma oba pola i miejsca komunikatów.
Napraw PHP tak, aby błąd miejsc nie usuwał numeru sali, a każdy komunikat dotyczył właściwego pola.
Dla 32A i 4abc zachowaj oba napisy, pokaż tylko błąd miejsc.
Po zmianie na 12: Sala 32A: 12 miejsc.
Dla 32 A i 12 zachowaj 12 oraz pokaż tylko błąd numeru.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź, skąd widok bierze odtwarzane wartości, niezależnie od wyniku walidacji.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `post3.php`:

```php
<?php
header("Content-Type: text/html; charset=UTF-8");
$numer = "";
$tekstMiejsc = "";
$bladNumeru = "";
$bladMiejsc = "";
$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $pole = $_POST["numer_sali"] ?? "";
    if (is_string($pole)) {
        $numer = trim($pole);
    }
    if (!is_string($pole) || preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) !== 1) {
        $bladNumeru = "Popraw numer sali: od 1 do 10 liter A-Z, cyfr lub łączników.";
    }
    $poleMiejsc = $_POST["miejsca"] ?? "";
    if (is_string($poleMiejsc)) {
        $tekstMiejsc = $poleMiejsc;
    }
    $miejsca = filter_input(INPUT_POST, "miejsca", FILTER_VALIDATE_INT, [
        "options" => ["min_range" => 1, "max_range" => 40]
    ]);
    if ($miejsca === false || $miejsca === null) {
        $bladMiejsc = "Popraw liczbę miejsc: liczba całkowita od 1 do 40.";
    }
    if ($bladNumeru === "" && $bladMiejsc === "") {
        $komunikat = "Sala " . $numer . ": " . $miejsca . " miejsc.";
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Miejsca w sali</title></head>
<body>
<h1>Miejsca w sali</h1>
<p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<form action="post3.php" method="post">
    <label for="numer_sali">Numer sali</label>
    <input id="numer_sali" name="numer_sali" maxlength="10" required
           value="<?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <p><?= htmlspecialchars($bladNumeru, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
    <label for="miejsca">Liczba miejsc</label>
    <input id="miejsca" name="miejsca" inputmode="numeric" required
           value="<?= htmlspecialchars($tekstMiejsc, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <p><?= htmlspecialchars($bladMiejsc, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
    <button type="submit">Sprawdź</button>
</form>
</body>
</html>
```

Pierwotne napisy pozostają w zmiennych formularza.
Ocena poprawności steruje komunikatem, nie kasowaniem drugiego pola.

</details>
