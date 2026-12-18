---
title: Edycja wybranego rekordu
---

# Edycja wybranego rekordu

Sala `LAB-A` ma otrzymać oznaczenie `LAB-A1`.
Nie powstaje nowa sala: ma pozostać ten sam wiersz i to samo ID.
Znasz już odczyt, formularz `POST`, token i zapis z parametrem.
Teraz złożysz je w edycję jednego istniejącego rekordu.
Pracuj na własnej sali `LAB-` w kopii `uczniowie_ZS5_php`.

<a id="ćwiczenie-1-które-wiersze-obejmie-zmiana"></a>
<a id="zadanie-trzy-testy-i-trzy-oczekiwane-stany"></a>

## Co dokładnie ma zmienić SQL?

Administrator lokalnej kopii dodaje prawo zmiany jednej kolumny:

```sql
GRANT UPDATE (numer_sali) ON uczniowie_ZS5_php.sale TO 'zs5_php'@'localhost';
```

Sama aktualizacja będzie miała taką postać:

```php
$stmt = mysqli_prepare($db, "UPDATE sale SET numer_sali = ? WHERE id_sali = ?");
mysqli_stmt_bind_param($stmt, "si", $numer, $id);
mysqli_stmt_execute($stmt);
```

`SET` wskazuje nową wartość, a `WHERE` wskazuje wiersz do zmiany.
`si` opisuje parametry w kolejności znaków `?`: najpierw napis, potem liczbowe ID.
Klucz główny nie jest zmieniany.

## Najpierw odczyt, potem formularz i zapis

`GET edytuj.php?id=...` ma odczytać salę i wypełnić formularz.
`POST` ma ponownie sprawdzić ID, token i format, a dopiero później zapisać nową wartość.
Po sukcesie otwieramy własny adres przez `GET` i **ponownie czytamy bazę**.
Ukryte pole `id` nie jest zaufane tylko dlatego, że go nie widać.
W tej aplikacji nie ma logowania; w rzeczywistym systemie trzeba dodatkowo sprawdzić prawo danej osoby do zmiany rekordu.

Potrzebny odczyt zamkniemy w funkcji `pobierzNumerSali($db, $id)`.
W pełnym kodzie funkcja przygotowuje `SELECT`, wiąże ID, wykonuje go i pobiera oznaczenie.
Zwraca napis, gdy znalazła wiersz, a `null`, gdy go nie ma.
Przyjmuje połączenie jako parametr, żeby sama nie tworzyła kolejnego połączenia.
To zastosowanie funkcji zwracającej wynik z pierwszej lekcji.

Zapisz `edytuj.php` obok `sala.php` i `dodaj.php` w `C:\xampp\htdocs\zs5-php`.
Ustaw to samo hasło i port w połączeniu.
Odczytaj rzeczywiste ID `LAB-A` z karty lub phpMyAdmin.
Otwórz `http://localhost/zs5-php/edytuj.php?id=1`, zastępując `1` tym ID.

**Plik `edytuj.php` (pełny kod):**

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
$komunikat = "";
try {
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
    mysqli_set_charset($db, "utf8mb4");
    $zapisanyNumer = pobierzNumerSali($db, $id);
    if ($zapisanyNumer === null) {
        http_response_code(404);
        exit("Nie ma takiej sali.");
    }
    $numer = $zapisanyNumer;
} catch (mysqli_sql_exception $blad) {
    http_response_code(500);
    exit("Nie udało się odczytać sali.");
}
if ($czyZapis) {
    $pole = $_POST["numer_sali"] ?? "";
    $numer = is_string($pole) ? trim($pole) : "";
    if (preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) !== 1) {
        $komunikat = "Podaj poprawne oznaczenie sali.";
    } elseif ($numer === $zapisanyNumer) {
        header("Location: edytuj.php?id=" . $id . "&wynik=bez-zmian", true, 303);
        exit;
    } else {
        try {
            $stmt = mysqli_prepare($db, "UPDATE sale SET numer_sali = ? WHERE id_sali = ?");
            mysqli_stmt_bind_param($stmt, "si", $numer, $id);
            mysqli_stmt_execute($stmt);
            header("Location: edytuj.php?id=" . $id . "&wynik=zapisano", true, 303);
            exit;
        } catch (mysqli_sql_exception $blad) {
            if ($blad->getCode() === 1062) {
                $komunikat = "Inna sala ma już takie oznaczenie.";
            } else {
                $komunikat = "Nie udało się zmienić sali.";
            }
        }
    }
} else {
    if (($_GET["wynik"] ?? "") === "zapisano") {
        $komunikat = "Zapisano zmianę. Poniżej jest aktualna wartość z bazy.";
    } elseif (($_GET["wynik"] ?? "") === "bez-zmian") {
        $komunikat = "Przesłano bez zmian.";
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Edytuj salę</title></head>
<body>
<h1>Edytuj salę</h1>
<?php if ($komunikat !== ""): ?>
    <p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<?php endif; ?>
<form action="edytuj.php" method="post">
    <input type="hidden" name="id" value="<?= $id ?>">
    <input type="hidden" name="token" value="<?= $_SESSION['token_formularza'] ?>">
    <label for="numer_sali">Numer sali</label>
    <input id="numer_sali" name="numer_sali" maxlength="10" required
           value="<?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <button type="submit">Zapisz zmiany</button>
</form>
</body>
</html>
```

`$wejscie` wybiera tablicę wejściową dla `filter_input()`: ID pochodzi z adresu przy `GET`, a z ukrytego pola przy `POST`.
Wspólny odczyt następuje dopiero po poprawnym ID i, przy zapisie, po sprawdzeniu tokenu.
Przy błędzie bazy `catch` odróżnia zajęte oznaczenie od pozostałych błędów.

Sprawdź cztery różne sytuacje:

| Dane i czynność | Co ma się wydarzyć |
| --- | --- |
| Istnieje `LAB-A`; wysyłasz wolne `LAB-A1` | Zapis, przekierowanie, ponowny odczyt tego samego ID i komunikat „Zapisano zmianę”. |
| Wysyłasz dokładnie to samo oznaczenie | Bez `UPDATE`, przekierowanie i komunikat „Przesłano bez zmian”. |
| Poprawne ID nie wskazuje wiersza | `404`, bez formularza i zapisu. |
| Wysyłasz zajęte `32` | Formularz z informacją o konflikcie; stara wartość nadal jest w bazie. |

Parametr `wynik` w adresie wybiera tylko gotowy komunikat.
Nie wypisujemy jego dowolnej treści.
To informacja nawigacyjna, nie dowód zapisu: rzeczywistą wartość zawsze odczytujemy z tabeli.
Różnice wielkości liter mogą być traktowane przez regułę porównywania bazy jako to samo oznaczenie przy sprawdzaniu unikalności.

**Typowy błąd:** uznanie zera zmienionych wierszy za dowód braku rekordu.
Ta sama wartość również może dać zero zmian.
Tutaj istnienie sprawdzamy osobnym odczytem, a niezmienioną wartość rozpoznajemy przed `UPDATE`.
Drugi błąd to usunięcie `WHERE`; bez niego polecenie obejmuje wszystkie wiersze.


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Pierwsza próba - skąd pochodzi ID przy zapisie?

Wybierzesz właściwe źródło identyfikatora zależnie od żądania, aby formularz edytował właściwy istniejący wiersz.
Zacznij od `rozszerzenia/e10.php` z paczki warsztatu, na kopii `uczniowie_ZS5_php`.
Otwórz `http://localhost/warsztat-php/rozszerzenia/e10.php`.
Przy GET ID przychodzi w adresie, przy POST jest w gotowym ukrytym polu.
Napraw PHP, które zawsze szuka go w adresie; nie zmieniaj formularza ani gotowego UPDATE.
Otwórz własną LAB-A po ID, zmień ją na wolne LAB-A1.
Po zapisie ID jest takie samo, liczba sal się nie zmieniła, a zwykła sala 205 pozostała nietknięta.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź metodę i parametr wejścia przekazany do filter_input.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/e10.php`:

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
$komunikat = "";
try {
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
    mysqli_set_charset($db, "utf8mb4");
    $zapisanyNumer = pobierzNumerSali($db, $id);
    if ($zapisanyNumer === null) {
        http_response_code(404);
        exit("Nie ma takiej sali.");
    }
    $numer = $zapisanyNumer;
} catch (mysqli_sql_exception $blad) {
    http_response_code(500);
    exit("Nie udało się odczytać sali.");
}
if ($czyZapis) {
    $pole = $_POST["numer_sali"] ?? "";
    $numer = is_string($pole) ? trim($pole) : "";
    if (preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) !== 1) {
        $komunikat = "Podaj poprawne oznaczenie sali.";
    } elseif ($numer === $zapisanyNumer) {
        header("Location: e10.php?id=" . $id . "&wynik=bez-zmian", true, 303);
        exit;
    } else {
        try {
            $stmt = mysqli_prepare($db, "UPDATE sale SET numer_sali = ? WHERE id_sali = ?");
            mysqli_stmt_bind_param($stmt, "si", $numer, $id);
            mysqli_stmt_execute($stmt);
            header("Location: e10.php?id=" . $id . "&wynik=zapisano", true, 303);
            exit;
        } catch (mysqli_sql_exception $blad) {
            if ($blad->getCode() === 1062) {
                $komunikat = "Inna sala ma już takie oznaczenie.";
            } else {
                $komunikat = "Nie udało się zmienić sali.";
            }
        }
    }
} else {
    if (($_GET["wynik"] ?? "") === "zapisano") {
        $komunikat = "Zapisano zmianę. Poniżej jest aktualna wartość z bazy.";
    } elseif (($_GET["wynik"] ?? "") === "bez-zmian") {
        $komunikat = "Przesłano bez zmian.";
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Edytuj salę</title></head>
<body>
<h1>Edytuj salę</h1>
<?php if ($komunikat !== ""): ?>
    <p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<?php endif; ?>
<form action="e10.php" method="post">
    <input type="hidden" name="id" value="<?= $id ?>">
    <input type="hidden" name="token" value="<?= $_SESSION['token_formularza'] ?>">
    <label for="numer_sali">Numer sali</label>
    <input id="numer_sali" name="numer_sali" maxlength="10" required
           value="<?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <button type="submit">Zapisz zmiany</button>
</form>
</body>
</html>
```

INPUT_POST jest wybierane dla zapisu, INPUT_GET dla otwarcia karty.
Oznaczenie jest wartością do zmiany, nie nowym ID.

</details>

<a id="ćwiczenie-2-to-samo-czy-konflikt"></a>

## Zastosowanie - bez zmian to nie konflikt

Oddzielisz świadomy brak aktualizacji od odrzuconego zapisu, aby poprawnie wyjaśnić stan danych.
Zacznij od `rozszerzenia/edytuj.php` z paczki warsztatu, na kopii `uczniowie_ZS5_php`.
Otwórz `http://localhost/warsztat-php/rozszerzenia/edytuj.php`.
Użyj własnej sali LAB-A1.
Przewidź i sprawdź wysłanie tej samej wartości, potem zajętego 32; przed drugą próbą nie zmieniaj danych w bazie.
Pierwsza próba: Przesłano bez zmian, bez UPDATE.
Druga: Inna sala ma już takie oznaczenie, odrzucony UPDATE.
To samo ID w obu przypadkach nadal ma LAB-A1; pole formularza po drugim błędzie zachowuje 32.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Nie utożsamiaj treści pola formularza ze stanem bazy.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/edytuj.php`:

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
$komunikat = "";
try {
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
    mysqli_set_charset($db, "utf8mb4");
    $zapisanyNumer = pobierzNumerSali($db, $id);
    if ($zapisanyNumer === null) {
        http_response_code(404);
        exit("Nie ma takiej sali.");
    }
    $numer = $zapisanyNumer;
} catch (mysqli_sql_exception $blad) {
    http_response_code(500);
    exit("Nie udało się odczytać sali.");
}
if ($czyZapis) {
    $pole = $_POST["numer_sali"] ?? "";
    $numer = is_string($pole) ? trim($pole) : "";
    if (preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) !== 1) {
        $komunikat = "Podaj poprawne oznaczenie sali.";
    } elseif ($numer === $zapisanyNumer) {
        header("Location: edytuj.php?id=" . $id . "&wynik=bez-zmian", true, 303);
        exit;
    } else {
        try {
            $stmt = mysqli_prepare($db, "UPDATE sale SET numer_sali = ? WHERE id_sali = ?");
            mysqli_stmt_bind_param($stmt, "si", $numer, $id);
            mysqli_stmt_execute($stmt);
            header("Location: edytuj.php?id=" . $id . "&wynik=zapisano", true, 303);
            exit;
        } catch (mysqli_sql_exception $blad) {
            if ($blad->getCode() === 1062) {
                $komunikat = "Inna sala ma już takie oznaczenie.";
            } else {
                $komunikat = "Nie udało się zmienić sali.";
            }
        }
    }
} else {
    if (($_GET["wynik"] ?? "") === "zapisano") {
        $komunikat = "Zapisano zmianę. Poniżej jest aktualna wartość z bazy.";
    } elseif (($_GET["wynik"] ?? "") === "bez-zmian") {
        $komunikat = "Przesłano bez zmian.";
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Edytuj salę</title></head>
<body>
<h1>Edytuj salę</h1>
<?php if ($komunikat !== ""): ?>
    <p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<?php endif; ?>
<form action="edytuj.php" method="post">
    <input type="hidden" name="id" value="<?= $id ?>">
    <input type="hidden" name="token" value="<?= $_SESSION['token_formularza'] ?>">
    <label for="numer_sali">Numer sali</label>
    <input id="numer_sali" name="numer_sali" maxlength="10" required
           value="<?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <button type="submit">Zapisz zmiany</button>
</form>
</body>
</html>
```

Pierwsza próba jest rozpoznana w PHP przed aktualizacją.
Druga dochodzi do bazy, ale konflikt nie zmienia wiersza.

</details>

## Zastosowanie - następny test zaczyna się od nowego stanu

Ułożysz testy zmiany rekordu we właściwej kolejności, żeby błędna próba nie była mylona z cofnięciem poprzedniej.
Zacznij od `rozszerzenia/edytuj.php` z paczki warsztatu, na kopii `uczniowie_ZS5_php`.
Otwórz `http://localhost/warsztat-php/rozszerzenia/edytuj.php`.
Dla własnego ID z LAB-A1 zapisz przewidywania, potem wykonaj zmianę na wolne LAB-A2, próbę LAB A2 oraz wejście id[]=1.
Pierwsza zmienia oznaczenie przy tym samym ID.
Druga daje błąd formatu, trzecia 400; po obu nadal LAB-A2 i ta sama liczba wierszy.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Po sukcesie punkt odniesienia do następnej próby już się zmienił.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/edytuj.php`:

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
$komunikat = "";
try {
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
    mysqli_set_charset($db, "utf8mb4");
    $zapisanyNumer = pobierzNumerSali($db, $id);
    if ($zapisanyNumer === null) {
        http_response_code(404);
        exit("Nie ma takiej sali.");
    }
    $numer = $zapisanyNumer;
} catch (mysqli_sql_exception $blad) {
    http_response_code(500);
    exit("Nie udało się odczytać sali.");
}
if ($czyZapis) {
    $pole = $_POST["numer_sali"] ?? "";
    $numer = is_string($pole) ? trim($pole) : "";
    if (preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) !== 1) {
        $komunikat = "Podaj poprawne oznaczenie sali.";
    } elseif ($numer === $zapisanyNumer) {
        header("Location: edytuj.php?id=" . $id . "&wynik=bez-zmian", true, 303);
        exit;
    } else {
        try {
            $stmt = mysqli_prepare($db, "UPDATE sale SET numer_sali = ? WHERE id_sali = ?");
            mysqli_stmt_bind_param($stmt, "si", $numer, $id);
            mysqli_stmt_execute($stmt);
            header("Location: edytuj.php?id=" . $id . "&wynik=zapisano", true, 303);
            exit;
        } catch (mysqli_sql_exception $blad) {
            if ($blad->getCode() === 1062) {
                $komunikat = "Inna sala ma już takie oznaczenie.";
            } else {
                $komunikat = "Nie udało się zmienić sali.";
            }
        }
    }
} else {
    if (($_GET["wynik"] ?? "") === "zapisano") {
        $komunikat = "Zapisano zmianę. Poniżej jest aktualna wartość z bazy.";
    } elseif (($_GET["wynik"] ?? "") === "bez-zmian") {
        $komunikat = "Przesłano bez zmian.";
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Edytuj salę</title></head>
<body>
<h1>Edytuj salę</h1>
<?php if ($komunikat !== ""): ?>
    <p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<?php endif; ?>
<form action="edytuj.php" method="post">
    <input type="hidden" name="id" value="<?= $id ?>">
    <input type="hidden" name="token" value="<?= $_SESSION['token_formularza'] ?>">
    <label for="numer_sali">Numer sali</label>
    <input id="numer_sali" name="numer_sali" maxlength="10" required
           value="<?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <button type="submit">Zapisz zmiany</button>
</form>
</body>
</html>
```

Walidacja nie wycofuje poprzedniego, poprawnego żądania.
Wszystkie oczekiwania odnoszą się do jednego rzeczywistego ID.

</details>
