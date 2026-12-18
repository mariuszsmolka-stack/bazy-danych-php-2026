---
title: Zapytania parametryzowane w mysqli
---

# Zapytania parametryzowane w mysqli

Chcesz otworzyć kartę jednej sali. PHP dostaje identyfikator z adresu, ale nie powinno z niego budować treści polecenia SQL. Napisz SQL z pustym miejscem `?` i przekaż identyfikator osobno. Taki zapis nazywamy zapytaniem parametryzowanym.

## Przygotuj bazę i konto

1. W phpMyAdmin utwórz **pustą bazę `uczniowie_ZS5_php`** z regułą `utf8mb4_polish_ci`. Wybierz ją i zaimportuj [`uczniowie_ZS5-komplet.sql`]({{ '/assets/downloads/uczniowie_ZS5-komplet.sql' | relative_url }}) jako UTF-8. Nie importuj do bazy `Islandia` ani do istniejącej kopii ćwiczeniowej.
2. Na lokalnym serwerze administrator tworzy konto tylko dla tej aplikacji. Jeśli konto o tej nazwie już istnieje, wybierz nową nazwę i używaj jej we wszystkich poleceniach. Zastąp symbol hasła własnym, unikalnym hasłem. Nie publikuj go.

```sql
CREATE USER 'zs5_php'@'localhost' IDENTIFIED BY 'ZASTAP_WLASNYM_HASLEM';
GRANT SELECT ON uczniowie_ZS5_php.sale TO 'zs5_php'@'localhost';
```

Nie potrzebujesz konta `root` w PHP. Na razie przyznajesz tylko odczyt jednej tabeli. Jeżeli nie masz uprawnień do utworzenia konta, poproś administratora stanowiska. Nie nadawaj sobie praw na cudzym serwerze.

W `htdocs/zs5-php` utwórz `db.php`. Wstaw **to samo lokalne hasło** i nazwę konta, których użyto podczas konfiguracji. Plik z hasłem pozostaje na Twoim komputerze i nie powinien trafić do GitHuba.

```php
<?php
function polaczZBaza()
{
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    $polaczenie = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php");
    mysqli_set_charset($polaczenie, "utf8mb4");
    return $polaczenie;
}
```

Ten plik nie wypisuje HTML. Funkcja zwraca połączenie. Ustawienie `mysqli_report()` pozwala obsłużyć błędy jako wyjątki, zamiast wyświetlać uczniowi pełną treść technicznego błędu w stronie aplikacji.

## Odczytaj jedną salę

W phpMyAdmin sprawdź jej rzeczywisty identyfikator poleceniem `SELECT id_sali, numer_sali FROM sale ORDER BY numer_sali;`. **Sala `205` nie musi mieć ID równego 205.**

Zapisz poniższy kod jako `sala.php` obok `db.php`. Otwórz `http://localhost/zs5-php/sala.php?id=1`, zastępując `1` swoim identyfikatorem.

```php
<?php
require_once __DIR__ . "/db.php";
header("Content-Type: text/html; charset=UTF-8");

$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT, [
    "options" => ["min_range" => 1]
]);

if ($id === false || $id === null) {
    http_response_code(400);
    exit("Podaj poprawny identyfikator sali.");
}

try {
    $db = polaczZBaza();
    $stmt = mysqli_prepare($db, "SELECT numer_sali FROM sale WHERE id_sali = ?");
    mysqli_stmt_bind_param($stmt, "i", $id);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_bind_result($stmt, $numer);

    if (mysqli_stmt_fetch($stmt) !== true) {
        http_response_code(404);
        exit("Nie ma takiej sali.");
    }

    echo "<h1>Sala " . htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8") . "</h1>";
    mysqli_stmt_close($stmt);
    mysqli_close($db);
} catch (mysqli_sql_exception $blad) {
    http_response_code(500);
    echo "Nie udało się odczytać sali.";
}
```

| Krok | Co robi program |
| --- | --- |
| `filter_input()` | Sprawdza, czy odczytano dodatni identyfikator. Brak lub błąd formatu nie dochodzi do SQL. |
| `mysqli_prepare()` | Przygotowuje polecenie z miejscem `?`. Nie otaczamy znaku `?` apostrofami. |
| `mysqli_stmt_bind_param()` | Przekazuje zmienną osobno. `i` oznacza liczbę całkowitą, `s` oznacza napis. |
| `mysqli_stmt_execute()` | Wykonuje zapytanie. |
| `mysqli_stmt_bind_result()` i `mysqli_stmt_fetch()` | Ustalają, do której zmiennej trafi kolumna, i odczytują wiersz. |

Jeśli wybrane ID wskazuje salę `205`, zobaczysz nagłówek `Sala 205`. Przy adresie bez ID otrzymasz komunikat o niepoprawnym identyfikatorze, a przy poprawnym, ale nieistniejącym ID komunikat o braku sali. To dwa różne przypadki.

## Ćwiczenie 1. Co nie pasuje do typu?

Wyszukujesz salę według `numer_sali`. Do zapytania przekazujesz `32A`, ale w `bind_param` wpisujesz `"i"`. Wyjaśnij, dlaczego identyfikator i numer z drzwi wymagają różnych oznaczeń.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Porównaj wartości `32A` i `id_sali`. Jedna z nich może zawierać literę.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

`id_sali` ma typ całkowity, więc używasz `"i"`. `numer_sali` jest napisem, więc użyj `"s"`. Inaczej przekazujesz liczbę zamiast pełnego oznaczenia.

</details>

## Ćwiczenie 2. Pomyłka w szablonie

W kodzie widzisz `SELECT numer_sali FROM sale WHERE id_sali = '?'`. Wskaż problem i popraw fragment. Nie zmieniaj danych w bazie.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Przypomnij sobie, jak w SQL zapisuje się zwykły tekst.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Poprawnie: `SELECT numer_sali FROM sale WHERE id_sali = ?`. Z apostrofami `'?'` jest dosłownym napisem, nie miejscem na parametr, więc przy dołączaniu zmiennej liczba parametrów się nie zgadza.

</details>

## Zadanie. Z numeru na identyfikator

Na podstawie `sala.php` przygotuj oddzielną stronę, która przyjmuje parametr `numer` z adresu, np. `?numer=32A`, sprawdza jego format i wyświetla ID sali. Podaj komunikat dla błędnego formatu i osobny dla braku rekordu. Nie używaj `SELECT *`.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Zmień dane wejściowe na napis i odwróć role kolumn w `SELECT` oraz `WHERE`. Skopiuj obsługę wyniku i błędów z działającej strony.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

W kopii `sala.php` zamień odczyt wejścia i `if` na:

```php
$numer = $_GET["numer"] ?? "";
if (!is_string($numer) || preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) !== 1) {
    http_response_code(400);
    exit("Podaj poprawny numer sali.");
}
```

Następnie użyj zapytania `SELECT id_sali FROM sale WHERE numer_sali = ?`, przypisz `$numer` przez `mysqli_stmt_bind_param($stmt, "s", $numer);` i odczytaj kolumnę do `$idSali` przez `mysqli_stmt_bind_result($stmt, $idSali);`. Po udanym odczycie wypisz `echo "Identyfikator sali: " . (int) $idSali;`. Pozostaw odpowiedź `404` dla braku sali. Wynik dla `32A` porównaj z odczytem w phpMyAdmin, nie ze stałym numerem z przykładu.

</details>
