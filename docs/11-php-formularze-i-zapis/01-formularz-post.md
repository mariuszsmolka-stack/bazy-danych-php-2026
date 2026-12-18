---
title: Formularz HTML, POST i walidacja
---

# Formularz HTML, POST i walidacja

Do tej pory identyfikator rekordu pojawiał się w adresie, np. `?id=46`. Teraz użytkownik sam wpisze numer sali. Najpierw przekażemy go z formularza do PHP i sprawdzimy. Jeszcze nic nie zapisujemy w bazie.

## 1. Co wysyła formularz?

| Zapis | Znaczenie |
| --- | --- |
| `method="post"` | Przeglądarka wysyła pola w treści żądania, a nie dopisuje ich do adresu. Sam `POST` nie zapewnia poufności. |
| `action="formularz.php"` | Żądanie trafia do podanego pliku. Tu ten sam plik wyświetla i obsługuje formularz. |
| `name="numer_sali"` | Pod taką nazwą PHP znajdzie pole w `$_POST`. Sam atrybut `id` służy tu do powiązania etykiety z polem. |

Zapisz program jako `formularz.php` w katalogu `htdocs/zs5-php` w XAMPP. Uruchom Apache i otwórz `http://localhost/zs5-php/formularz.php`. Nie otwieraj pliku przez dwuklik, bo wtedy przeglądarka nie uruchomi PHP.

```php
<?php
$numer = "";
$komunikat = "";

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $pole = $_POST["numer_sali"] ?? "";

    if (!is_string($pole)) {
        $komunikat = "Podaj jeden numer sali.";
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
<head><meta charset="UTF-8"><title>Numer sali</title></head>
<body>
<form action="formularz.php" method="post">
    <label for="numer_sali">Numer sali</label>
    <input id="numer_sali" name="numer_sali" maxlength="10" required
           value="<?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <button type="submit">Sprawdź</button>
</form>
<?php if ($komunikat !== ""): ?>
    <p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<?php endif; ?>
</body>
</html>
```

Przy pierwszym wejściu przeglądarka wysyła `GET` i zobaczysz tylko formularz. Po wysłaniu `POST` kod czyta pole. `?? ""` oznacza: jeżeli pola nie ma albo ma wartość `null`, użyj pustego napisu. `is_string()` odrzuca m.in. tablicę. `trim()` usuwa zbędne odstępy na końcach. W regule `preg_match()` fragment `[A-Za-z0-9-]{1,10}` dopuszcza od 1 do 10 liter łacińskich bez polskich znaków, cyfr lub łączników, a `\A` i `\z` ograniczają dopasowanie do całej wartości.

## 2. Sprawdź wynik i odróżnij dwie czynności

| Wpis | Oczekiwany wynik |
| --- | --- |
| `32A` | `Sprawdzony numer: 32A` |
| ` 205 ` | `Sprawdzony numer: 205` |
| `sala 205` | Komunikat o niepoprawnym formacie |
| same spacje | Komunikat o niepoprawnym formacie, bo po `trim()` zostaje pusty napis |

**Walidacja** decyduje, czy przyjmujemy dane. **`htmlspecialchars()`** przygotowuje tekst do wyświetlenia w HTML. Nie zastępuje walidacji ani ochrony zapytań SQL. Atrybuty `required` i `maxlength` pomagają w przeglądarce, ale nie zastępują sprawdzenia na serwerze.

## Ćwiczenie 1. Przycisk działa, PHP nic nie odbiera

Ktoś zmienił pole na `<input id="numer_sali" name="sala">`. PHP nadal czyta `$_POST["numer_sali"]`. Wskaż, skąd bierze się rozbieżność i podaj jedną poprawkę.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Operacja odbywa się w dwóch miejscach: przeglądarka nazywa pole, PHP szuka tej nazwy.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Przeglądarka wysyła klucz `sala`. Najprostsza poprawka to `name="numer_sali"`. Zmiana samego `id` niczego by nie naprawiła.

</details>

## Ćwiczenie 2. Sprawdź przypadki graniczne

Przed uruchomieniem programu przewidź jego reakcję na `AB-1234567`, `AB-12345678` i `Ż1`. Następnie sprawdź pierwszy wpis w formularzu. Wyjaśnij, dlaczego drugiego nie da się zgodnie z interfejsem wpisać w całości, mimo że serwer i tak powinien go odrzucić.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Nie licz tylko cyfr. Znak łącznika także zajmuje jedno miejsce.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

`AB-1234567` ma 10 znaków i przechodzi. `AB-12345678` ma 11 znaków: `maxlength` ogranicza zwykłe wpisywanie, a reguła na serwerze odrzuciłaby pełne 11 znaków. `Ż1` nie przejdzie, bo zakres `A-Z` nie obejmuje `Ż`.

</details>

## Zadanie. Liczba miejsc, a nie dowolny napis

Utwórz osobny formularz `miejsca.php`. Przyjmij liczbę całkowitą od 1 do 40 i wypisz, ile miejsc pozostaje z limitu 40. Odrzuć brak pola, zero, 41 i liczbę niecałkowitą. Nie traktuj wpisu `4abc` jako liczby 4.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

`filter_input(INPUT_POST, ..., FILTER_VALIDATE_INT, ...)` potrafi sprawdzić liczbę wraz z granicami. Nie zastępuj tego zwykłym rzutowaniem.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

```php
<?php
$komunikat = "";

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $liczba = filter_input(INPUT_POST, "miejsca", FILTER_VALIDATE_INT, [
        "options" => ["min_range" => 1, "max_range" => 40]
    ]);

    if ($liczba === false || $liczba === null) {
        $komunikat = "Podaj liczbę całkowitą od 1 do 40.";
    } else {
        $komunikat = "Pozostało miejsc: " . (40 - $liczba);
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Wolne miejsca</title></head>
<body>
<form action="miejsca.php" method="post">
    <label for="miejsca">Liczba zajętych miejsc</label>
    <input type="number" id="miejsca" name="miejsca" min="1" max="40" required>
    <button type="submit">Policz</button>
</form>
<p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
</body>
</html>
```

Dla `1` wynik to `39`, dla `40` to `0`. Zero w wyniku jest poprawne, choć zero na wejściu nie spełnia wymagań.

</details>
