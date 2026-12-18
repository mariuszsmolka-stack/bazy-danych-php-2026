---
title: Usuwanie rekordu z potwierdzeniem
---

# Usuwanie rekordu z potwierdzeniem

Sala testowa nie jest już potrzebna.
Samo otwarcie linku nie powinno jej kasować: najpierw zobaczysz, co usuwasz, i możesz anulować.
Znasz już `GET`, `POST`, token i odczyt rekordu przez funkcję.
Teraz dodasz kontrolowane usunięcie **wyłącznie własnej sali testowej**.
Pracuj na kopii `uczniowie_ZS5_php`.

<a id="ćwiczenie-2-wskaż-spotkanie-blokujące-kasowanie"></a>
<a id="zadanie-czy-da-się-ominąć-regułę-lab-"></a>

## Dwie oddzielne czynności

`GET usun.php?id=...` czyta salę i pokazuje potwierdzenie.
Dopiero `POST` z przyciskiem „Tak, usuń”, poprawnym ID i tokenem może wykonać `DELETE`.
Link „Anuluj” prowadzi na kartę przez `GET`, więc nie usuwa danych.
Serwer dopuszcza tylko oznaczenia `LAB-` z 1-6 literami, cyframi lub łącznikami po prefiksie, bez względu na wielkość liter.
Sprawdza **aktualne oznaczenie z bazy**, także po wysłaniu formularza.
Samo ukrycie linku w liście nie powstrzymałoby ręcznie wysłanego żądania.

Administrator lokalnej kopii nadaje:

```sql
GRANT DELETE ON uczniowie_ZS5_php.sale TO 'zs5_php'@'localhost';
```

To prawo dotyczy całej tabeli, a nie tylko wierszy testowych.
Dlatego dodatkowe ograniczenie musi być sprawdzane przez kod aplikacji.

Fragment wykonujący kasowanie ma dodatkowo warunek prefiksu:

```php
$stmt = mysqli_prepare($db, "DELETE FROM sale WHERE id_sali = ? AND numer_sali LIKE 'LAB-%'");
mysqli_stmt_bind_param($stmt, "i", $id);
mysqli_stmt_execute($stmt);
```

`mysqli_stmt_affected_rows()` pozwala sprawdzić, czy rzeczywiście usunięto jeden wiersz.
Nie przekierowujemy z komunikatem sukcesu, jeśli liczba jest inna.

## Uruchom potwierdzenie i usuwanie

Zapisz oba poniższe pliki w `C:\xampp\htdocs\zs5-php`.
W `usun.php` wpisz swoje lokalne hasło i port.
Funkcja odczytująca jest taka sama jak w edycji; do wspólnego pliku przeniesiemy ją dopiero w następnej lekcji.
Użyj ID własnej wolnej sali `LAB-` z poprzednich prób, np. `LAB-A2`.
Otwórz `http://localhost/zs5-php/usun.php?id=1`, zastępując `1` rzeczywistym ID.

**Plik `usun.php` (pełny kod):**

```php
<?php
session_start();
header("Content-Type: text/html; charset=UTF-8");
if (!isset($_SESSION["token_formularza"])) {
    $_SESSION["token_formularza"] = bin2hex(random_bytes(32));
}

function pobierzNumerSali($db, $id)
{
    $stmt = mysqli_prepare($db, "SELECT numer_sali FROM sale WHERE id_sali = ?");
    mysqli_stmt_bind_param($stmt, "i", $id);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_bind_result($stmt, $numer);
    $wynik = null;
    if (mysqli_stmt_fetch($stmt) === true) {
        $wynik = $numer;
    }
    mysqli_stmt_close($stmt);
    return $wynik;
}

$czyZapis = $_SERVER["REQUEST_METHOD"] === "POST";
$wejscie = INPUT_GET;
if ($czyZapis) {
    $wejscie = INPUT_POST;
}
$id = filter_input($wejscie, "id", FILTER_VALIDATE_INT, [
    "options" => ["min_range" => 1]
]);
if ($id === false || $id === null) {
    http_response_code(400);
    exit("Podaj poprawny identyfikator sali.");
}
if ($czyZapis) {
    $token = $_POST["token"] ?? "";
    if (!is_string($token) || !hash_equals($_SESSION["token_formularza"], $token)) {
        http_response_code(403);
        exit("Otwórz formularz ponownie i spróbuj jeszcze raz.");
    }
}
if ($czyZapis && ($_POST["potwierdz"] ?? "") !== "tak") {
    http_response_code(403);
    exit("Brak wymaganego potwierdzenia.");
}
$komunikat = "";
try {
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
    mysqli_set_charset($db, "utf8mb4");
    $numer = pobierzNumerSali($db, $id);
    if ($numer === null) {
        http_response_code(404);
        exit("Nie ma takiej sali.");
    }
    if (preg_match('/\ALAB-[A-Za-z0-9-]{1,6}\z/i', $numer) !== 1) {
        http_response_code(403);
        exit("Usuwamy wyłącznie sale testowe LAB-." );
    }
    if ($czyZapis) {
        $stmt = mysqli_prepare($db, "DELETE FROM sale WHERE id_sali = ? AND numer_sali LIKE 'LAB-%'");
        mysqli_stmt_bind_param($stmt, "i", $id);
        mysqli_stmt_execute($stmt);
        if (mysqli_stmt_affected_rows($stmt) !== 1) {
            http_response_code(409);
            exit("Nie usunięto sali. Otwórz potwierdzenie ponownie.");
        }
        header("Location: usunieto-sale.php", true, 303);
        exit;
    }
} catch (mysqli_sql_exception $blad) {
    if ($blad->getCode() === 1451) {
        http_response_code(409);
        $komunikat = "Nie można usunąć sali używanej w planie zajęć.";
    } else {
        http_response_code(500);
        exit("Nie udało się obsłużyć usuwania sali.");
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Usuń salę testową</title></head>
<body>
<h1>Usuń salę testową</h1>
<p>Czy usunąć salę <?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>?</p>
<p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<form action="usun.php" method="post">
    <input type="hidden" name="id" value="<?= $id ?>">
    <input type="hidden" name="token" value="<?= $_SESSION['token_formularza'] ?>">
    <button type="submit" name="potwierdz" value="tak">Tak, usuń</button>
</form>
<p><a href="sala.php?id=<?= $id ?>">Anuluj</a></p>
</body>
</html>
```

**Plik `usunieto-sale.php` (pełny kod):**

```php
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Usunięto salę</title></head>
<body>
<h1>Usunięto salę testową</h1>
<p><a href="dodaj.php">Dodaj następną salę testową</a></p>
</body>
</html>
```

Przed potwierdzeniem sprawdź w phpMyAdmin, że wiersz istnieje.
Po kliknięciu „Tak, usuń” zobaczysz stronę `usunieto-sale.php`, a odczyt tego ID nie znajdzie już wiersza.
Jeżeli ten sam formularz otworzysz ponownie po usunięciu, dostaniesz `404`, nie kolejny sukces.
Brak pola `potwierdz=tak` albo niepoprawny token daje `403` i nie uruchamia kasowania.
Potwierdzenie oraz token ograniczają przypadkowe i obce wysłania, ale nie są systemem uprawnień użytkowników.

## Dlaczego baza może odmówić?

W `zajecia.id_sali` zapisane jest ID sali używanej przez konkretne spotkanie.
Klucz obcy łączy tę kolumnę z `sale.id_sali`.
Usunięcie używanej sali zostawiłoby zajęcia wskazujące nieistniejące miejsce.
Baza odrzuca tę operację błędem `1451`, a kod pokazuje komunikat o planie zajęć.
Nie wyłączaj kluczy obcych i nie kasuj zajęć, żeby demonstracja przeszła.
Zwykłą salę `205` nasz kod odrzuca wcześniej ze względu na brak prefiksu `LAB-`.
Żeby zobaczyć sam błąd klucza obcego, potrzebna byłaby testowa sala `LAB-` powiązana z zajęciami; poniższe ćwiczenie rozważysz na podanych danych, bez zmieniania planu.

**Typowy błąd:** `DELETE` wykonywany po samym `GET`.
Odświeżenie, przypadkowy link albo automatyczne otwarcie adresu mogłoby wtedy zmienić bazę.
Drugi błąd to ufanie dawnemu oznaczeniu z ukrytego pola; dlatego czytamy aktualny wiersz ponownie.


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

<a id="ćwiczenie-1-anulowanie-ma-niczego-nie-zmienić"></a>

## Pierwsza próba - anulowanie bez ukrytego zapisu

Wykażesz brak zmiany danych po samym podglądzie, potrzebny w formularzu potwierdzenia usunięcia.
Zacznij od `rozszerzenia/usun.php` z paczki warsztatu, na kopii `uczniowie_ZS5_php`.
Otwórz `http://localhost/warsztat-php/rozszerzenia/usun.php`.
Wybierz własną salę LAB-A2, zapisz jej rzeczywiste ID i stan listy sal.
Otwórz potwierdzenie, porównaj stan, potem Anuluj i porównaj go ponownie.
Wszystkie trzy listy z gotowego SELECT id_sali,numer_sali FROM sale ORDER BY id_sali są identyczne.
Wskaż warunek PHP, który nie pozwolił wykonać DELETE.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Kliknięcie linku GET nie jest wysłaniem potwierdzenia POST.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/usun.php`:

```php
<?php
session_start();
header("Content-Type: text/html; charset=UTF-8");
if (!isset($_SESSION["token_formularza"])) {
    $_SESSION["token_formularza"] = bin2hex(random_bytes(32));
}

function pobierzNumerSali($db, $id)
{
    $stmt = mysqli_prepare($db, "SELECT numer_sali FROM sale WHERE id_sali = ?");
    mysqli_stmt_bind_param($stmt, "i", $id);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_bind_result($stmt, $numer);
    $wynik = null;
    if (mysqli_stmt_fetch($stmt) === true) {
        $wynik = $numer;
    }
    mysqli_stmt_close($stmt);
    return $wynik;
}

$czyZapis = $_SERVER["REQUEST_METHOD"] === "POST";
$wejscie = INPUT_GET;
if ($czyZapis) {
    $wejscie = INPUT_POST;
}
$id = filter_input($wejscie, "id", FILTER_VALIDATE_INT, [
    "options" => ["min_range" => 1]
]);
if ($id === false || $id === null) {
    http_response_code(400);
    exit("Podaj poprawny identyfikator sali.");
}
if ($czyZapis) {
    $token = $_POST["token"] ?? "";
    if (!is_string($token) || !hash_equals($_SESSION["token_formularza"], $token)) {
        http_response_code(403);
        exit("Otwórz formularz ponownie i spróbuj jeszcze raz.");
    }
}
if ($czyZapis && ($_POST["potwierdz"] ?? "") !== "tak") {
    http_response_code(403);
    exit("Brak wymaganego potwierdzenia.");
}
$komunikat = "";
try {
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
    mysqli_set_charset($db, "utf8mb4");
    $numer = pobierzNumerSali($db, $id);
    if ($numer === null) {
        http_response_code(404);
        exit("Nie ma takiej sali.");
    }
    if (preg_match('/\ALAB-[A-Za-z0-9-]{1,6}\z/i', $numer) !== 1) {
        http_response_code(403);
        exit("Usuwamy wyłącznie sale testowe LAB-." );
    }
    if ($czyZapis) {
        $stmt = mysqli_prepare($db, "DELETE FROM sale WHERE id_sali = ? AND numer_sali LIKE 'LAB-%'");
        mysqli_stmt_bind_param($stmt, "i", $id);
        mysqli_stmt_execute($stmt);
        if (mysqli_stmt_affected_rows($stmt) !== 1) {
            http_response_code(409);
            exit("Nie usunięto sali. Otwórz potwierdzenie ponownie.");
        }
        header("Location: usunieto-sale.php", true, 303);
        exit;
    }
} catch (mysqli_sql_exception $blad) {
    if ($blad->getCode() === 1451) {
        http_response_code(409);
        $komunikat = "Nie można usunąć sali używanej w planie zajęć.";
    } else {
        http_response_code(500);
        exit("Nie udało się obsłużyć usuwania sali.");
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Usuń salę testową</title></head>
<body>
<h1>Usuń salę testową</h1>
<p>Czy usunąć salę <?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>?</p>
<p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<form action="usun.php" method="post">
    <input type="hidden" name="id" value="<?= $id ?>">
    <input type="hidden" name="token" value="<?= $_SESSION['token_formularza'] ?>">
    <button type="submit" name="potwierdz" value="tak">Tak, usuń</button>
</form>
<p><a href="sala.php?id=<?= $id ?>">Anuluj</a></p>
</body>
</html>
```

Podgląd i anulowanie nie wykonują gałęzi zapisu.
Sama zmiana adresu nie jest dowodem braku usunięcia; dowodem jest niezmieniony wiersz.

</details>

## Zastosowanie - komunikat o znanym błędzie

Rozróżnisz oczekiwaną odmowę bazy od innego błędu, żeby pokazać użytkownikowi właściwą informację.
Zacznij od `rozszerzenia/e14.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/rozszerzenia/e14.php`.
To autorski test samej funkcji obsługi błędu, bez kasowania sal ani zmieniania relacji.
Dostajesz kody: 1451 oznacza salę używaną w planie, inny kod wymaga komunikatu ogólnego.
Napraw funkcję wybierającą tekst.
1451 daje Sala używana w planie zajęć.
9999 daje Nie udało się usunąć sali.
Funkcja nie może sugerować sukcesu dla żadnego błędu.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź, który kod rozpoznaje warunek.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/e14.php`:

```php
<?php
function opisBledu($kod) {
    if ($kod === 1451) { return "Sala używana w planie zajęć."; }
    return "Nie udało się usunąć sali.";
}
echo opisBledu(1451) . "
";
echo opisBledu(9999) . "
";
```

Znana przyczyna ma osobny komunikat, inne błędy nie są udawane jako ta sama sytuacja.
Nie wyłączamy relacji ani nie zmieniamy SQL.

</details>

## Zastosowanie - stary formularz nie jest aktualną zgodą

Zweryfikujesz regułę na aktualnych danych, aby dawny podgląd nie pozwalał usunąć niewłaściwej sali.
Zacznij od `rozszerzenia/usun.php` z paczki warsztatu, na kopii `uczniowie_ZS5_php`.
Otwórz `http://localhost/warsztat-php/rozszerzenia/usun.php`.
Przygotuj własną wolną LAB-T.
Przewidź trzy próby: ID zwykłej 205, stare potwierdzenie po zmianie LAB-T na wolne R18 w drugiej karcie oraz POST bez decyzji potwierdz.
Ostatnią próbę wykonaj gotowym formularzem proba-bez-potwierdzenia.php, bez zmieniania HTML.
W każdej próbie ma być 403 i brak usunięcia wiersza.
Dla starego potwierdzenia to samo ID ma nadal R18; po próbie możesz przywrócić prefiks przez edycję.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Porównaj stan przy otwarciu z ponownie odczytanym stanem podczas POST.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/usun.php`:

```php
<?php
session_start();
header("Content-Type: text/html; charset=UTF-8");
if (!isset($_SESSION["token_formularza"])) {
    $_SESSION["token_formularza"] = bin2hex(random_bytes(32));
}

function pobierzNumerSali($db, $id)
{
    $stmt = mysqli_prepare($db, "SELECT numer_sali FROM sale WHERE id_sali = ?");
    mysqli_stmt_bind_param($stmt, "i", $id);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_bind_result($stmt, $numer);
    $wynik = null;
    if (mysqli_stmt_fetch($stmt) === true) {
        $wynik = $numer;
    }
    mysqli_stmt_close($stmt);
    return $wynik;
}

$czyZapis = $_SERVER["REQUEST_METHOD"] === "POST";
$wejscie = INPUT_GET;
if ($czyZapis) {
    $wejscie = INPUT_POST;
}
$id = filter_input($wejscie, "id", FILTER_VALIDATE_INT, [
    "options" => ["min_range" => 1]
]);
if ($id === false || $id === null) {
    http_response_code(400);
    exit("Podaj poprawny identyfikator sali.");
}
if ($czyZapis) {
    $token = $_POST["token"] ?? "";
    if (!is_string($token) || !hash_equals($_SESSION["token_formularza"], $token)) {
        http_response_code(403);
        exit("Otwórz formularz ponownie i spróbuj jeszcze raz.");
    }
}
if ($czyZapis && ($_POST["potwierdz"] ?? "") !== "tak") {
    http_response_code(403);
    exit("Brak wymaganego potwierdzenia.");
}
$komunikat = "";
try {
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
    mysqli_set_charset($db, "utf8mb4");
    $numer = pobierzNumerSali($db, $id);
    if ($numer === null) {
        http_response_code(404);
        exit("Nie ma takiej sali.");
    }
    if (preg_match('/\ALAB-[A-Za-z0-9-]{1,6}\z/i', $numer) !== 1) {
        http_response_code(403);
        exit("Usuwamy wyłącznie sale testowe LAB-." );
    }
    if ($czyZapis) {
        $stmt = mysqli_prepare($db, "DELETE FROM sale WHERE id_sali = ? AND numer_sali LIKE 'LAB-%'");
        mysqli_stmt_bind_param($stmt, "i", $id);
        mysqli_stmt_execute($stmt);
        if (mysqli_stmt_affected_rows($stmt) !== 1) {
            http_response_code(409);
            exit("Nie usunięto sali. Otwórz potwierdzenie ponownie.");
        }
        header("Location: usunieto-sale.php", true, 303);
        exit;
    }
} catch (mysqli_sql_exception $blad) {
    if ($blad->getCode() === 1451) {
        http_response_code(409);
        $komunikat = "Nie można usunąć sali używanej w planie zajęć.";
    } else {
        http_response_code(500);
        exit("Nie udało się obsłużyć usuwania sali.");
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Usuń salę testową</title></head>
<body>
<h1>Usuń salę testową</h1>
<p>Czy usunąć salę <?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>?</p>
<p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<form action="usun.php" method="post">
    <input type="hidden" name="id" value="<?= $id ?>">
    <input type="hidden" name="token" value="<?= $_SESSION['token_formularza'] ?>">
    <button type="submit" name="potwierdz" value="tak">Tak, usuń</button>
</form>
<p><a href="sala.php?id=<?= $id ?>">Anuluj</a></p>
</body>
</html>
```

Serwer ponownie czyta oznaczenie i sprawdza decyzję potwierdz.
Stary ekran i poprawny token nie pomijają tych dwóch warunków.

</details>
