---
title: Usuwanie rekordu z potwierdzeniem
---

# Usuwanie rekordu z potwierdzeniem

Po testach chcemy usunąć własną tymczasową salę, np. `LAB-A1`. Odwiedzenie linku ma tylko pokazać potwierdzenie. Dopiero naciśnięcie przycisku w formularzu może usunąć wiersz.

## 1. Przygotuj dane i uprawnienie

Użyj tylko kopii `uczniowie_ZS5_php`. Najpierw dodaj przez `dodaj.php` własną salę testową o nazwie zaczynającej się od `LAB-`, np. `LAB-KOSZ`. Zapisz jej ID. Nie próbuj usuwać sali używanej w planie, takiej jak `205`.

Administrator nadaje ćwiczeniowemu kontu prawo tylko do tabeli `sale` w tej kopii:

```sql
GRANT DELETE ON uczniowie_ZS5_php.sale TO 'zs5_php'@'localhost';
```

Prawo jest ograniczone do tabeli, a nie do konkretnego wiersza. Dlatego kod dodatkowo sprawdza oznaczenie sali. Aplikacja jest lokalnym ćwiczeniem, nie publicznym panelem administracyjnym.

## 2. Pokaż salę, a potem poproś o potwierdzenie

Utwórz `usun.php` w tym samym katalogu. Z `edytuj.php` przenieś lub skopiuj pokazaną tam funkcję `pobierzNumerSali()` do pliku `odczyt-sali.php`. Plik zacznij od `<?php`. Powinien zawierać tylko definicję tej funkcji, bez wywołania, HTML ani `echo`. Jeśli przenosisz zamiast kopiować, dodaj też `require_once` do `edytuj.php`.

```php
<?php
require_once __DIR__ . "/db.php";
require_once __DIR__ . "/odczyt-sali.php";
session_start();
$_SESSION["token_formularza"] ??= bin2hex(random_bytes(32));

$czyUsunac = $_SERVER["REQUEST_METHOD"] === "POST";
$wejscie = $czyUsunac ? INPUT_POST : INPUT_GET;
$id = filter_input($wejscie, "id", FILTER_VALIDATE_INT, [
    "options" => ["min_range" => 1]
]);
$komunikat = "";

if ($id === false || $id === null) {
    http_response_code(400);
    exit("Podaj poprawny identyfikator sali.");
}

if ($czyUsunac) {
    $token = $_POST["token"] ?? "";
    if (!is_string($token) || !hash_equals($_SESSION["token_formularza"], $token)
        || ($_POST["potwierdz"] ?? "") !== "tak") {
        http_response_code(403);
        exit("Otwórz stronę potwierdzenia ponownie.");
    }
}

try {
    $db = polaczZBaza();
    $numer = pobierzNumerSali($db, $id);
} catch (mysqli_sql_exception $blad) {
    http_response_code(500);
    exit("Nie udało się odczytać sali.");
}

if ($numer === null) {
    http_response_code(404);
    exit("Nie ma takiej sali.");
}

if (preg_match('/\ALAB-[A-Za-z0-9-]{1,6}\z/i', $numer) !== 1) {
    http_response_code(403);
    exit("Ten formularz usuwa wyłącznie sale testowe LAB-.");
}

if ($czyUsunac) {
    try {
        $stmt = mysqli_prepare($db, "DELETE FROM sale WHERE id_sali = ? AND numer_sali LIKE 'LAB-%'");
        mysqli_stmt_bind_param($stmt, "i", $id);
        mysqli_stmt_execute($stmt);
        if (mysqli_stmt_affected_rows($stmt) !== 1) {
            http_response_code(409);
            exit("Nie usunięto wiersza. Odczytaj aktualną listę sal.");
        }
        header("Location: usunieto-sale.php", true, 303);
        exit;
    } catch (mysqli_sql_exception $blad) {
        $komunikat = $blad->getCode() === 1451
            ? "Nie można usunąć sali, której użyto w planie zajęć."
            : "Nie udało się usunąć sali.";
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Usuwanie sali</title></head>
<body>
<h1>Czy usunąć salę <?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>?</h1>
<?php if ($komunikat !== ""): ?>
    <p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<?php endif; ?>
<form action="usun.php" method="post">
    <input type="hidden" name="id" value="<?= $id ?>">
    <input type="hidden" name="token" value="<?= $_SESSION['token_formularza'] ?>">
    <button type="submit" name="potwierdz" value="tak">Usuń salę testową</button>
</form>
<p><a href="sala.php?id=<?= $id ?>">Anuluj</a></p>
</body>
</html>
```

Obok zapisz małą stronę `usunieto-sale.php`:

```php
<?php
header("Content-Type: text/html; charset=UTF-8");
echo "<h1>Usunięto salę testową.</h1>";
echo '<p><a href="dodaj.php">Wróć do dodawania sal</a></p>';
```

Otwórz `usun.php?id=...` z ID własnej próbnej sali. Samo otwarcie strony nic nie usuwa. Po potwierdzeniu program sprawdza ID i prefiks sali oraz usuwa najwyżej jeden wiersz. Zweryfikuj przez `SELECT`, że zniknął właśnie Twój wiersz. Odświeżenie strony z komunikatem nie uruchamia kolejnego `DELETE`.

## Ćwiczenie 1. Czy sam link zmienia dane?

Otwórz stronę potwierdzenia własnej sali testowej i wybierz **Anuluj**. Jak sprawdzisz, czy na pewno nic się nie zmieniło?

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Użyj identyfikatora, który zanotowano przed otwarciem formularza.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Karta tej sali nadal działa. Zapytanie `SELECT id_sali, numer_sali FROM sale WHERE id_sali = ...;` z tym samym ID dalej zwraca jeden wiersz. Zarówno potwierdzenie wyświetlane przez `GET`, jak i anulowanie nie wykonują `DELETE`.

</details>

## Ćwiczenie 2. Dlaczego plan blokuje usunięcie?

Wyobraź sobie salę testową, do której przypisano spotkanie w tabeli `zajecia`. Wyjaśnij, dlaczego samo uprawnienie `DELETE` nie wystarcza do jej usunięcia. Niczego nie kasuj, żeby to sprawdzić.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Zapytaj, co stałoby się z wierszem zajęć, gdyby przestała istnieć wskazywana sala.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

`DELETE` jest prawem do wykonania polecenia. Klucz obcy jest regułą danych, która nadal obowiązuje. W tej bazie odwołanie z `zajecia` blokuje usunięcie wskazywanej sali. Nie wyłącza się kontroli kluczy obcych, żeby ominąć tę regułę.

</details>

## Zadanie. Co chroni przed usunięciem niewłaściwej sali?

Opisz, jaką rolę pełnią cztery mechanizmy użyte w przykładzie: `POST`, token z sesji, warunek po `id_sali` i warunek po prefiksie `LAB-`. Wskaż, który z nich nie jest mechanizmem logowania.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Pomyśl oddzielnie o sposobie wysłania żądania, pochodzeniu formularza i wyborze wiersza.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

`POST` oddziela zapis od odczytu. Token potwierdza zgodność z formularzem przygotowanym dla tej sesji. ID zawęża zmianę do jednego wiersza, a prefiks ogranicza ją do sal testowych. Żaden z tych mechanizmów nie loguje pracownika ani nie decyduje, jakie prawa ma zalogowana osoba.

</details>
