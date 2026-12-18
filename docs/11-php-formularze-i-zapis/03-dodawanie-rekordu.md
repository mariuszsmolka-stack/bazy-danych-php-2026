---
title: Dodawanie rekordu z formularza
---

# Dodawanie rekordu z formularza

Sekretariat chce dodać tymczasową salę `LAB-A`. Formularz ma sprawdzić oznaczenie, zapisać tylko jeden nowy wiersz, a potem otworzyć kartę tej sali.

## 1. Nadaj tylko prawo potrzebne do dodawania

Pracuj na lokalnej kopii `uczniowie_ZS5_php` przygotowanej w poprzedniej lekcji. Na koncie administratora nadaj istniejącemu kontu aplikacji dodatkowe prawo:

```sql
GRANT INSERT ON uczniowie_ZS5_php.sale TO 'zs5_php'@'localhost';
```

Odczyt `SELECT` już działa. Nie nadajemy prawa do zmian całej bazy.

## 2. Formularz i INSERT

Zapisz `dodaj.php` obok `db.php` i `sala.php`. Otwórz `http://localhost/zs5-php/dodaj.php`.

```php
<?php
require_once __DIR__ . "/db.php";
session_start();
$_SESSION["token_formularza"] ??= bin2hex(random_bytes(32));

$numer = "";
$komunikat = "";

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $token = $_POST["token"] ?? "";
    if (!is_string($token) || !hash_equals($_SESSION["token_formularza"], $token)) {
        http_response_code(403);
        exit("Otwórz formularz ponownie i spróbuj jeszcze raz.");
    }

    $pole = $_POST["numer_sali"] ?? "";
    $numer = is_string($pole) ? trim($pole) : "";

    if (preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) !== 1) {
        $komunikat = "Podaj poprawne oznaczenie sali.";
    } else {
        try {
            $db = polaczZBaza();
            $stmt = mysqli_prepare($db, "INSERT INTO sale (numer_sali) VALUES (?)");
            mysqli_stmt_bind_param($stmt, "s", $numer);
            mysqli_stmt_execute($stmt);
            $idNowejSali = mysqli_insert_id($db);
            header("Location: sala.php?id=" . $idNowejSali, true, 303);
            exit;
        } catch (mysqli_sql_exception $blad) {
            if ($blad->getCode() === 1062) {
                $komunikat = "Sala o tym oznaczeniu już istnieje.";
            } else {
                $komunikat = "Nie udało się zapisać sali.";
            }
        }
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Dodaj salę</title></head>
<body>
<h1>Dodaj salę</h1>
<?php if ($komunikat !== ""): ?>
    <p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<?php endif; ?>
<form action="dodaj.php" method="post">
    <input type="hidden" name="token" value="<?= $_SESSION['token_formularza'] ?>">
    <label for="numer_sali">Numer sali</label>
    <input id="numer_sali" name="numer_sali" maxlength="10" required
           value="<?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <button type="submit">Dodaj</button>
</form>
</body>
</html>
```

**Kolejność:** `POST`, sprawdzenie napisu, `INSERT`, odczyt nowego ID, przekierowanie na kartę przez `GET`. Klucza `id_sali` nie wpisujemy, bo nadaje go baza. Przekierowanie `303` powoduje, że po udanym zapisie odświeżasz kartę, a nie ponawiasz formularz. Nagłówek musi zostać wysłany **przed** HTML, a `exit` kończy skrypt.

Zachowaj też trzy elementy ochrony formularza: losowy token w sesji, jego kopię w ukrytym polu i porównanie przed zapisem. To ochrona przed wymuszeniem wysłania formularza z innej strony (CSRF). Token nie służy do logowania. Jest tutaj napisem złożonym wyłącznie z cyfr i liter szesnastkowych. Cała aplikacja to ćwiczenie lokalne, bez kont użytkowników i bez własnego systemu logowania.

Wpisz `LAB-A`. Powinna pojawić się karta nowej sali. Sprawdź w phpMyAdmin: `SELECT id_sali, numer_sali FROM sale WHERE numer_sali = 'LAB-A';` ma dać jeden wiersz. Spróbuj wstawić `LAB-A` ponownie: ograniczenie `UNIQUE` zatrzyma duplikat. Kod odróżnia ten przypadek od innej awarii zapisu.

## Ćwiczenie 1. Dlaczego INSERT nie podaje ID?

Ktoś dopisał `id_sali` do listy kolumn i jako wartość wpisuje numer z drzwi. Wyjaśnij dwa błędy w jego pomyśle.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Rozdziel rolę dwóch kolumn. Pomyśl o sali oznaczonej `32A`.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

`id_sali` jest liczbą identyfikującą wiersz, a nie etykietą z drzwi. Dodatkowo baza już nadaje ten identyfikator przez autonumer, więc ręczne wpisanie może kolidować z istniejącym wierszem. Dodajemy tylko `numer_sali` jako napis.

</details>

## Ćwiczenie 2. Gdzie trafiło odświeżenie?

Po udanym dodaniu sprawdź nazwę pliku w adresie przeglądarki. Odśwież stronę, a następnie policz wiersze z oznaczeniem nowej sali. Uzasadnij wynik bez odwoływania się wyłącznie do `UNIQUE`.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Który plik kończy zapis, a który tylko wyświetla kartę?

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Po przekierowaniu jesteś w `sala.php?id=…`. Odświeżenie powtarza `GET` do strony odczytu, nie `POST` do `dodaj.php`. Liczba wierszy się nie zmienia, nawet zanim pomyślisz o ograniczeniu `UNIQUE`.

</details>

## Zadanie. Przyjmujemy skróty wpisane małymi literami

Ustal nową zasadę: wpis `  lab-b ` ma zostać zapisany i pokazany jako `LAB-B`. Spacja wewnątrz nadal ma być błędem. Wprowadź zmianę w jednej instrukcji przetwarzania wejścia, nie w zapytaniu SQL.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Najpierw usuń odstępy na końcach, potem zmień wielkość dopuszczonych liter.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Przed walidacją zastąp przypisanie:

```php
$numer = is_string($pole) ? strtoupper(trim($pole)) : "";
```

`strtoupper()` wystarcza do dopuszczonych liter A-Z. Wpis `lab b` po zmianie nadal ma spację w środku i nie przejdzie walidacji.

</details>
