---
title: Usuwanie rekordu z potwierdzeniem
---

# Usuwanie rekordu z potwierdzeniem

Sala testowa nie jest już potrzebna.
Samo otwarcie linku nie powinno jej kasować: najpierw zobaczysz, co usuwasz, i możesz anulować.
Znasz już `GET`, `POST`, token i odczyt rekordu przez funkcję.
Teraz dodasz kontrolowane usunięcie **wyłącznie własnej sali testowej**.
Pracuj na kopii `uczniowie_ZS5_php`.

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

## Ćwiczenie 1. Anulowanie ma niczego nie zmienić

Wybierz istniejącą własną salę testową, zapisz jej ID, oznaczenie i liczbę wszystkich sal.
Otwórz jej potwierdzenie usunięcia, a potem kliknij „Anuluj”.
Celem jest wykazanie braku zmiany, nie tylko powrotu na stronę.
Zaliczenie: porównanie `SELECT id_sali, numer_sali FROM sale ORDER BY id_sali;` przed otwarciem, na potwierdzeniu i po anulowaniu daje te same wiersze.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Znajdź w kodzie warunek, bez którego blok DELETE nie zostanie wykonany.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Wszystkie trzy odczyty są identyczne.
Wejście na potwierdzenie oraz anulowanie to `GET`; `$czyZapis` ma wartość `false`.
Blok `if ($czyZapis)` nie wykonuje `DELETE`.
Karta po anulowaniu pokazuje to samo ID i oznaczenie.

</details>

## Ćwiczenie 2. Wskaż spotkanie blokujące kasowanie

To przykład do rozumowania, nie dane do importu.
Tabela `sale` ma `(id_sali=40, numer_sali=LAB-P)` i `(id_sali=41, numer_sali=LAB-Q)`.
Tabela `zajecia` ma `(id_zajec=8, id_sali=40)` oraz `(id_zajec=9, id_sali=32)`.
Celem jest ustalenie, którą z dwóch sal testowych blokuje klucz obcy i jaki konkretny wiersz jest tego powodem.
Zaliczenie: dla obu sal podajesz decyzję bazy, a dla blokady numer spotkania; nie proponujesz wyłączenia relacji.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Porównuj wartości ID, a nie oznaczenia z drzwi. Szukasz wskazania do kasowanego wiersza.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Salę `40` blokuje wiersz zajęć o ID `8`, bo ma `id_sali=40`.
W przypadku `41` w podanych zajęciach nie ma odwołania, więc ta relacja nie blokuje kasowania.
Wiersz zajęć o ID `9` dotyczy sali `32`, a nie żadnej z tych dwóch sal testowych.
Zablokowany `DELETE` nie usuwa sali `40`.

</details>

## Zadanie. Czy da się ominąć regułę LAB-?

Przygotuj trzy testy bez kasowania zwykłych sal.
Do drugiej próby dodaj przez `dodaj.php` własną wolną salę `LAB-T`; jeśli takie oznaczenie już zajmują Twoje wcześniejsze dane, użyj innego wolnego oznaczenia `LAB-`.
Pierwszy: otwórz bezpośrednio `usun.php` z rzeczywistym ID sali `205`.
Drugi: dla własnej `LAB-T` otwórz potwierdzenie, w drugiej karcie zmień jej nazwę przez edycję na wolne `R18`, a dopiero potem wyślij stare potwierdzenie.
Trzeci: wyślij żądanie dla własnej sali testowej bez pola potwierdzenia, np. usuń atrybut `name` przycisku w narzędziach przeglądarki przed kliknięciem.
Celem jest sprawdzenie reguł serwera mimo starego lub zmienionego formularza.
Zaliczenie: przed próbą zapisujesz oczekiwanie, po próbie komunikat i odczyt rzeczywistego stanu; żadna z trzech prób nie usuwa wiersza.
Po drugim teście możesz przez edycję przywrócić swojej sali prefiks `LAB-`.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Jedno sprawdzenie dotyczy aktualnych danych w bazie, drugie obecności wymaganej decyzji w POST. Sam widok formularza nie rozstrzyga żadnego z nich.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

| Próba | Wynik | Stan danych |
| --- | --- | --- |
| Bezpośrednie ID sali `205` | `403`, usuwamy wyłącznie sale testowe | `205` nadal istnieje. |
| Stare potwierdzenie po zmianie `LAB-T` na `R18` | `403`, ta sama odmowa | Własne ID nadal ma `R18`. |
| Brak `potwierdz=tak` | `403`, brak wymaganego potwierdzenia | Sala testowa nadal istnieje. |

Pierwszych dwóch prób pilnuje ponowny odczyt i sprawdzenie oznaczenia.
Trzecią zatrzymuje warunek wymagający pola z przycisku.
Nawet poprawny token nie pomija tych warunków.

</details>

Zapisz, co zabezpiecza przed usunięciem niewłaściwej sali: sprawdzenie w PHP czy sam wygląd listy?
Wskaż też, jaka odrębna reguła bazy chroni plan zajęć.
