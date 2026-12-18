---
title: Edycja wybranego rekordu
---

# Edycja wybranego rekordu

W poprzedniej lekcji doszła sala `LAB-A`. Teraz dyżurny chce zmienić jej oznaczenie na `LAB-A1`. Ma pozostać **ten sam wiersz i ten sam identyfikator**. Drugiego `INSERT` tu nie wykonujemy.

## 1. GET pokazuje, POST zapisuje

Administrator nadaje lokalnemu kontu prawo zmiany tylko kolumny z oznaczeniem sali:

```sql
GRANT UPDATE (numer_sali) ON uczniowie_ZS5_php.sale TO 'zs5_php'@'localhost';
```

Poniższy skrypt działa w dwóch trybach:

1. Wejście na `edytuj.php?id=...` przez `GET` odczytuje salę i wypełnia formularz.
2. Wysłanie `POST` przekazuje identyfikator i nowe oznaczenie. Kod sprawdza ponownie identyfikator, token i format, wykonuje `UPDATE` oraz otwiera kartę.

Pole `hidden` przenosi wartość między żądaniami, ale nie jest zabezpieczeniem: wartość w ukrytym polu nadal pochodzi od przeglądarki. Aplikacja używa poprawnego identyfikatora oraz zapytania z warunkiem po kluczu głównym. Gdyby to nie było lokalne ćwiczenie, serwer musiałby jeszcze upewnić się, że **zalogowana osoba** ma prawo zmienić ten rekord.

## 2. Uruchom edycję i porównaj stan przed i po

Zapisz jako `edytuj.php` obok poprzednich plików. Rzeczywiste ID sali `LAB-A` odczytaj z karty sali lub z phpMyAdmin.

```php
<?php
require_once __DIR__ . "/db.php";
session_start();
$_SESSION["token_formularza"] ??= bin2hex(random_bytes(32));

function pobierzNumerSali($db, $id)
{
    $stmt = mysqli_prepare($db, "SELECT numer_sali FROM sale WHERE id_sali = ?");
    mysqli_stmt_bind_param($stmt, "i", $id);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_bind_result($stmt, $numer);
    $wynik = mysqli_stmt_fetch($stmt) === true ? $numer : null;
    mysqli_stmt_close($stmt);
    return $wynik;
}

$czyZapis = $_SERVER["REQUEST_METHOD"] === "POST";
$wejscie = $czyZapis ? INPUT_POST : INPUT_GET;
$id = filter_input($wejscie, "id", FILTER_VALIDATE_INT, [
    "options" => ["min_range" => 1]
]);
$komunikat = "";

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

try {
    $db = polaczZBaza();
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
    } else {
        try {
            $stmt = mysqli_prepare($db, "UPDATE sale SET numer_sali = ? WHERE id_sali = ?");
            mysqli_stmt_bind_param($stmt, "si", $numer, $id);
            mysqli_stmt_execute($stmt);
            header("Location: sala.php?id=" . $id, true, 303);
            exit;
        } catch (mysqli_sql_exception $blad) {
            if ($blad->getCode() === 1062) {
                $komunikat = "Inna sala ma już takie oznaczenie.";
            } else {
                $komunikat = "Nie udało się zmienić sali.";
            }
        }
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

`si` opisuje parametry **w kolejności znaków `?`**: nowy numer jest napisem (`s`), ID jest liczbą (`i`). Warunek `WHERE id_sali = ?` ogranicza zapis do jednego rekordu. Przed zmianą w bazie jest `LAB-A`, po zmianie `LAB-A1`, lecz ID i liczba wierszy się nie zmieniają. Jeżeli formularz przesłał to samo oznaczenie, baza może zgłosić zero zmienionych wierszy, mimo że rekord istnieje.

## Ćwiczenie 1. Jeden wiersz albo wszystkie

Programista zmienił zapytanie na `UPDATE sale SET numer_sali = ?`. Nie uruchamiaj go. Wyjaśnij, jak zmienił się zbiór wierszy wskazywanych przez polecenie i co w tej tabeli może je dodatkowo zatrzymać.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Oddziel pytanie „które wiersze SQL próbuje zmienić?” od „czy reguły tabeli na to pozwalają?”.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Bez `WHERE` polecenie próbuje nadać tę samą nazwę wszystkim salom. `UNIQUE` może odrzucić operację na naszej tabeli, ale nie zastępuje warunku. Poprawka: `WHERE id_sali = ?` i powiązanie właściwego ID jako drugiego parametru.

</details>

## Ćwiczenie 2. Poprawny format, niepoprawna zmiana

Spróbuj zmienić własną salę testową na oznaczenie `32`. Czy błąd wykryje walidacja w PHP czy baza? Sprawdź, co zostało w bazie.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

`32` pasuje do dopuszczonych znaków. Sprawdź, czy jednak ktoś już używa tego oznaczenia.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Walidacja formatu przechodzi. Baza odrzuca zmianę, bo inny wiersz ma `32`. Formularz pokazuje informację o powtórzeniu. Poprzednie oznaczenie własnej sali pozostaje w bazie.

</details>

## Zadanie. Rozróżnij trzy sytuacje

Dla własnej sali testowej przygotuj i wykonaj trzy próby: nieistniejące ID, zapis tej samej wartości i zapis nowej wartości. Do każdej dopisz: czy ID wskazywało salę, czy odczyt/zapis był możliwy i co zobaczyła przeglądarka.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Brak rekordu można sprawdzić, zanim pojawi się formularz. Niezmieniona wartość nie oznacza braku rekordu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

| Próba | Oczekiwany efekt |
| --- | --- |
| Dodatnie ID, którego nie ma w `sale` | Odczyt nie znajduje wiersza, strona odpowiada `404`. Nic nie zapisujesz. |
| Wysyłasz to samo oznaczenie dla swojej sali | Wiersz istnieje i strona wraca na jego kartę. Wartość pozostaje taka sama. |
| Wysyłasz wolne, poprawne oznaczenie | Strona wraca na kartę tego samego ID. W bazie widnieje nowe oznaczenie. |

</details>
