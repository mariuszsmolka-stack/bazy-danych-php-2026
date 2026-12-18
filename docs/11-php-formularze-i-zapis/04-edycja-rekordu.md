---
title: Edycja wybranego rekordu
---

# Edycja wybranego rekordu

Sala `LAB-A` ma otrzymać oznaczenie `LAB-A1`.
Nie powstaje nowa sala: ma pozostać ten sam wiersz i to samo ID.
Znasz już odczyt, formularz `POST`, token i zapis z parametrem.
Teraz złożysz je w edycję jednego istniejącego rekordu.
Pracuj na własnej sali `LAB-` w kopii `uczniowie_ZS5_php`.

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

## Ćwiczenie 1. Które wiersze obejmie zmiana?

Rozważ tylko na kartce tabelę z wierszami `(4, LAB-A)`, `(9, 32)` i `(12, 205)`.
Pierwsza wartość to ID, druga oznaczenie.
Porównaj `UPDATE sale SET numer_sali = 'LAB-X' WHERE id_sali = 4` z tym samym poleceniem bez `WHERE`.
Nie uruchamiaj wersji bez warunku.
Celem jest wskazanie zakresu, a nie poleganie na błędzie bazy.
Zaliczenie: zaznaczasz wiersze wskazane przez oba polecenia i wyjaśniasz osobno wpływ `UNIQUE`.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Warunek wybiera wiersze. Ograniczenie unikalności sprawdza, czy ich nowe wartości mogą zostać zapisane.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Z `WHERE` wskazany jest tylko wiersz o ID `4`; ID `9` i `12` pozostają poza zmianą.
Bez `WHERE` polecenie próbuje nadać `LAB-X` wszystkim trzem wierszom.
Unikalność oznaczenia odrzuciłaby taki zapis w tej tabeli.
To dodatkowa reguła, nie zastępstwo poprawnego zakresu aktualizacji.

</details>

## Ćwiczenie 2. To samo czy konflikt?

Masz własną salę `LAB-A1`, a inny wiersz ma `32`.
Najpierw wyślij w edycji `LAB-A1` bez zmiany, potem spróbuj zapisać `32`.
Celem jest odróżnienie dwóch prób bez skutecznej zmiany wartości.
Zaliczenie: zapisujesz dwa komunikaty i stan tego samego ID w bazie po każdej próbie; wskazujesz, w której próbie wykonano SQL aktualizacji.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Pierwszą sytuację rozstrzyga porównanie w PHP. W drugiej dopiero baza sprawdza unikalność.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Pierwsza próba daje „Przesłano bez zmian”; program nie wykonuje `UPDATE`.
Druga daje „Inna sala ma już takie oznaczenie”; wykonanie `UPDATE` zostaje odrzucone przez bazę.
W obu przypadkach to samo ID nadal ma `LAB-A1`.
W drugim formularz zachowuje wpisane `32`, żeby dało się je poprawić; pole formularza nie jest dowodem stanu bazy.

</details>

## Zadanie. Trzy testy i trzy oczekiwane stany

Przygotuj testy dla własnego ID `LAB-A1`: zmiana na wolne `LAB-A2`, niedozwolone `LAB A2` oraz adres z `id[]=1`.
Celem jest sprawdzenie zapisu, walidacji oznaczenia i walidacji identyfikatora.
Przed każdą próbą zapisz oczekiwany komunikat, oczekiwane oznaczenie w bazie, ID i liczbę wierszy.
Wykonuj próby w podanej kolejności w `edytuj.php`, używając dla pierwszych dwóch normalnego formularza.
Dla trzeciej otwórz `http://localhost/zs5-php/edytuj.php?id[]=1`.
Zaliczenie: tabela testów ma przewidywania i wyniki z phpMyAdmin; żadna próba nie tworzy nowego wiersza.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Po pierwszym sukcesie bazą dla następnych oczekiwań jest już nowa wartość. Błędne wejście nie cofa poprzedniej poprawnej zmiany.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

| Próba | Ekran | Stan własnego wiersza |
| --- | --- | --- |
| Wolne `LAB-A2` | „Zapisano zmianę” po przekierowaniu | `LAB-A2`, dotychczasowe ID |
| `LAB A2` | „Podaj poprawne oznaczenie sali” | Nadal `LAB-A2`, to samo ID |
| `id[]=1` | `400`, „Podaj poprawny identyfikator sali” | Nadal `LAB-A2`, to samo ID |

Liczba wszystkich wierszy jest stała.
W pierwszej próbie SQL zmienia jeden istniejący wiersz, w pozostałych dwóch walidacja zatrzymuje zapis.
Stan sprawdź przez `SELECT id_sali, numer_sali FROM sale ORDER BY id_sali;` w phpMyAdmin.

</details>

Zapisz własnym zdaniem, dlaczego zmiana napisu z drzwi nie powinna zmieniać ID sali.
