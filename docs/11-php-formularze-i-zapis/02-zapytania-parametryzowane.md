---
title: Zapytania parametryzowane w mysqli
---

# Zapytania parametryzowane w mysqli

Na drzwiach widzisz `32A`, a baza rozpoznaje ten wiersz po liczbowym ID.
Chcesz otworzyć kartę wskazanej sali z linku.
Znasz już `GET`, walidację i odczyt przez `mysqli`.
Teraz SQL będzie stały, a wartość z adresu przekażesz osobno, w miejsce `?`.
To jest **zapytanie parametryzowane**.

## Przygotuj bazę i konto

Pracuj na lokalnym XAMPP z uruchomionymi Apache i MySQL/MariaDB.
Nie zmieniaj Islandii ani wcześniejszej szkolnej bazy.

1. W phpMyAdmin wybierz **Nowa**, wpisz `uczniowie_ZS5_php`, wybierz `utf8mb4_polish_ci` i utwórz pustą bazę.
2. Zaznacz tę bazę po lewej. W zakładce **Import** wybierz [`uczniowie_ZS5-komplet.sql`]({{ '/assets/downloads/uczniowie_ZS5-komplet.sql' | relative_url }}), kodowanie UTF-8 i wykonaj import. Użyj kompletnego pliku tylko raz, w pustej bazie.
3. Sprawdź w zakładce **SQL** poniższe liczby. Dopiero po utworzeniu tabel nadaj konto aplikacji.

```sql
SELECT 'klasy' AS tabela, COUNT(*) AS ile FROM klasy
UNION ALL SELECT 'uczniowie', COUNT(*) FROM uczniowie
UNION ALL SELECT 'sale', COUNT(*) FROM sale
UNION ALL SELECT 'przedmioty', COUNT(*) FROM przedmioty
UNION ALL SELECT 'zajecia', COUNT(*) FROM zajecia;
```

Oczekiwane liczby po świeżym imporcie to kolejno `3`, `8`, `3`, `4`, `6`.
`utf8mb4` zapisuje znaki, a `utf8mb4_polish_ci` określa ich porównywanie i sortowanie.
Jeżeli liczby się nie zgadzają, sprawdź nazwę wybranej bazy i komunikat importu, zanim przejdziesz dalej.

Administrator lokalnego stanowiska wykonuje:

```sql
CREATE USER 'zs5_php'@'localhost' IDENTIFIED BY 'ZASTAP_WLASNYM_HASLEM';
GRANT SELECT ON uczniowie_ZS5_php.sale TO 'zs5_php'@'localhost';
```

Zastąp symbol hasła własnym hasłem i używaj go potem w lokalnych plikach PHP.
Jeśli konto już istnieje, administrator wybiera wolną nazwę; stosuj ją konsekwentnie.
Nie łącz aplikacji jako `root` i nie publikuj plików z własnym hasłem.
Na razie konto czyta tylko `sale`.
Późniejsze lekcje dodadzą tylko potrzebne prawa do tej tabeli.

## Najmniejsza zmiana w sposobie pytania bazy

Sprawdź rzeczywiste ID przez `SELECT id_sali, numer_sali FROM sale ORDER BY numer_sali;` w phpMyAdmin.
Oznaczenie `205` nie oznacza, że `id_sali` wynosi `205`.
W samej operacji odczytu użyj takiego fragmentu:

```php
$stmt = mysqli_prepare($db, "SELECT numer_sali FROM sale WHERE id_sali = ?");
mysqli_stmt_bind_param($stmt, "i", $id);
mysqli_stmt_execute($stmt);
```

`prepare` przygotowuje treść SQL z miejscem na wartość.
`bind_param` wiąże z tym miejscem zmienną `$id`; `i` oznacza liczbę całkowitą.
Dla napisu stosujemy `s`, nawet jeśli ten napis składa się akurat z samych cyfr.
`execute` wykonuje przygotowane zapytanie.
Znak `?` pozostaje bez apostrofów.
Wartość nie staje się fragmentem polecenia SQL.

## Pełna karta sali

Zapisz `sala.php` w `C:\xampp\htdocs\zs5-php`.
W połączeniu wpisz to samo lokalne konto i hasło co wcześniej.
Ostatni argument `3306` to port MariaDB; jeśli panel XAMPP pokazuje inny, wpisz go we wszystkich połączeniach z tej części kursu.
Otwórz `http://localhost/zs5-php/sala.php?id=1`, zamieniając `1` na odczytane ID sali `205`.

**Plik `sala.php` (pełny kod):**

```php
<?php
header("Content-Type: text/html; charset=UTF-8");
$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT, [
    "options" => ["min_range" => 1]
]);
if ($id === false || $id === null) {
    http_response_code(400);
    exit("Podaj poprawny identyfikator sali.");
}
try {
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
    mysqli_set_charset($db, "utf8mb4");
    $stmt = mysqli_prepare($db, "SELECT numer_sali FROM sale WHERE id_sali = ?");
    mysqli_stmt_bind_param($stmt, "i", $id);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_bind_result($stmt, $numer);
    if (mysqli_stmt_fetch($stmt) !== true) {
        http_response_code(404);
        exit("Nie ma takiej sali.");
    }
    echo "<h1>Sala " . htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8") . "</h1>";
    echo "<p>ID: " . $id . "</p>";
    mysqli_stmt_close($stmt);
    mysqli_close($db);
} catch (mysqli_sql_exception $blad) {
    http_response_code(500);
    echo "Nie udało się odczytać sali.";
}
```

Zobaczysz `Sala 205` i rzeczywiste ID.
`filter_input()` odrzuca brak ID i wartości inne niż dodatnia liczba całkowita, zanim dojdzie do SQL.
`bind_result()` wskazuje zmienną na odczytaną kolumnę, a `fetch()` pobiera jeden wiersz.
Wynik `true` oznacza, że wiersz odczytano.
Po odczycie zamykamy zapytanie i połączenie.

W tej części ustawiamy `MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT`.
To zmiana wobec wcześniejszych przykładów z wyłączonym raportowaniem: błąd bazy przerywa bieżącą operację i przechodzi do `catch`.
`try` otacza operacje, które mogą się nie udać.
`catch (mysqli_sql_exception $blad)` obsługuje taki błąd; nie musisz teraz tworzyć własnych klas wyjątków.
Strona pokazuje zrozumiały komunikat zamiast danych połączenia i pełnego błędu SQL.
Kod `400` oznacza błędne wejście, `404` brak rekordu, a `500` problem po stronie aplikacji.

**Typowy błąd:** `WHERE id_sali = '?'`.
To porównanie z dosłownym napisem, nie miejsce na parametr.
Próba związania zmiennej z takim zapytaniem kończy się błędem liczby parametrów.
Poprawka to `WHERE id_sali = ?`.
Nie sklejaj też adresu z SQL, np. przez dopisanie `$_GET["id"]` do polecenia.

Walidacja rozstrzyga, czy dane mają sens dla formularza.
Parametry oddzielają dane od składni SQL.
`htmlspecialchars()` chroni znaczenie znaków dopiero podczas tworzenia HTML.
Żaden z tych trzech kroków nie zastępuje pozostałych.

## Ćwiczenie 1. ID czy napis z drzwi?

Celem jest dopasowanie parametru do kolumny, nie do wyglądu jednego przykładu.
Dane: `id_sali` ma typ `INT`, a `numer_sali` ma typ `VARCHAR(10)`; oznaczenie może być `32A`.
W notatce uzupełnij `bind_param` dla wyszukania po ID oraz dla wyszukania po oznaczeniu.
Zaliczenie: podajesz właściwe `i` lub `s` i wyjaśniasz, dlaczego nawet oznaczenie `205` nie zmienia typu całej kolumny.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Litera na końcu oznaczenia ma pozostać częścią wyszukiwanej wartości.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

```php
mysqli_stmt_bind_param($stmt, "i", $id);
mysqli_stmt_bind_param($stmt, "s", $numer);
```

To dwa osobne przykłady, nie dwie instrukcje dla tego samego zapytania.
ID jest liczbą całkowitą, oznaczenie napisem.
Zastosowanie `i` do `32A` traci sens pełnego oznaczenia; parametr powinien mieć typ `s`, także dla napisu `205`.

</details>

## Ćwiczenie 2. Dlaczego karty nie ma?

Wybierz z bazy jedno istniejące ID i jedno dodatnie ID, którego tam nie ma.
Otwórz `sala.php` kolejno z `?id=abc`, bez parametru, z nieistniejącym ID i z istniejącym ID.
Celem jest rozróżnienie błędnego wejścia od braku wiersza.
Zaliczenie: cztery wpisy w notatce zawierają adres, komunikat oraz informację, czy wykonano odczyt SQL.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Najpierw program sprawdza wejście. Dopiero później pyta bazę, czy taki wiersz istnieje.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

| Próba | Efekt | Odczyt SQL |
| --- | --- | --- |
| `id=abc` | `400`, podaj poprawny identyfikator | Nie |
| Brak `id` | `400`, podaj poprawny identyfikator | Nie |
| Dodatnie ID bez wiersza | `404`, nie ma takiej sali | Tak |
| ID istniejącej sali | Karta z oznaczeniem i ID | Tak |

Brak wiersza nie jest błędem formatu identyfikatora.

</details>

## Zadanie. Z oznaczenia na identyfikator

Dyżurny zna napis z drzwi, ale potrzebuje ID do linku.
W `C:\xampp\htdocs\zs5-php\id-z-numeru.php` przygotuj odczyt pola `numer` z `GET`.
Sprawdź poznany format 1-10 znaków, a potem wyszukaj tylko `id_sali` po `numer_sali`.
Otwórz `http://localhost/zs5-php/id-z-numeru.php?numer=32A`.
Zaliczenie: wynik zgadza się z phpMyAdmin, nie zakłada stałego ID, błędny format daje inny komunikat niż poprawne oznaczenie nieobecnej sali.
Sprawdź także `?numer=32%20A` oraz wolne, poprawne oznaczenie znalezione przez porównanie z tabelą.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Odwróć role kolumn w SELECT i WHERE. Dopasuj typ parametru do oznaczenia, a nie do wyniku.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

**Plik `id-z-numeru.php` (pełny kod):**

```php
<?php
header("Content-Type: text/html; charset=UTF-8");
$numer = $_GET["numer"] ?? "";
if (!is_string($numer) || preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) !== 1) {
    http_response_code(400);
    exit("Podaj poprawny numer sali.");
}
try {
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
    mysqli_set_charset($db, "utf8mb4");
    $stmt = mysqli_prepare($db, "SELECT id_sali FROM sale WHERE numer_sali = ?");
    mysqli_stmt_bind_param($stmt, "s", $numer);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_bind_result($stmt, $idSali);
    if (mysqli_stmt_fetch($stmt) !== true) {
        http_response_code(404);
        exit("Nie ma takiej sali.");
    }
    echo "Identyfikator sali: " . (int) $idSali;
    mysqli_stmt_close($stmt);
    mysqli_close($db);
} catch (mysqli_sql_exception $blad) {
    http_response_code(500);
    echo "Nie udało się odczytać sali.";
}
```

Wstaw lokalne hasło i port jak w `sala.php`.
Dla `32A` program podaje jej faktyczne ID.
`32 A` daje `400`, a poprawne nieobecne oznaczenie `404`.
Wynik rzutujemy na `int`, ponieważ wypisujemy liczbowy identyfikator.

</details>
