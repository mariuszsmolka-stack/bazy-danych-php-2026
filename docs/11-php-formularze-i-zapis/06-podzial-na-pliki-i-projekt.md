---
title: Podział programu na pliki i zadanie końcowe
---

# Podział programu na pliki i zadanie końcowe

W dodawaniu i edycji jest już ta sama reguła oznaczenia sali.
Gdy trzeba ją zmienić, poprawiasz dwa miejsca, tak jak dwa opisy turystów na początku nauki funkcji.
Teraz działająca aplikacja jest dobrym powodem, żeby wydzielić wspólny kod.
Zachowasz listę, kartę, dodawanie, edycję i kontrolowane usuwanie, bez tworzenia nowej bazy ani zmiany tabel.

## Co należy do którego pliku?

| Plik | Odpowiedzialność |
| --- | --- |
| `db.php` | Funkcja tworząca połączenie z lokalną bazą, bez HTML. |
| `funkcje.php` | Wspólna walidacja, odczyt oznaczenia i rozpoznawanie sali testowej, bez HTML. |
| `sala.php`, `dodaj.php`, `edytuj.php`, `usun.php` | Odczyt żądania, użycie funkcji i odpowiedź dla przeglądarki. |
| `lista-sal.php` | Przegląd sal i linki do właściwych czynności; przygotujesz go w zadaniu. |
| `usunieto-sale.php` | Informacja po udanym usunięciu. |

Najmniejszy przykład dołączenia wygląda tak:

```php
require_once __DIR__ . "/funkcje.php";
var_dump(poprawnyNumerSali("32A"));
```

`require_once` wczytuje wskazany plik, ale w danym żądaniu nie robi tego drugi raz.
`__DIR__` oznacza folder pliku, w którym zapisano tę instrukcję.
W `C:\xampp\htdocs\zs5-php\dodaj.php` wskazuje więc `C:\xampp\htdocs\zs5-php`, niezależnie od adresu w przeglądarce.
Gdy wymaganego pliku nie ma, wykonanie zostaje przerwane; nie pracujemy dalej bez potrzebnych funkcji.
Samo dołączenie definicji nie uruchamia połączenia ani zapytania.

## Wydziel kod z działających stron

Zrób lokalną kopię swoich plików przed zmianami.
Nie musisz zmieniać ich adresów ani metod formularzy.
W `C:\xampp\htdocs\zs5-php` zapisz dwa wspólne pliki poniżej.
W `db.php` wpisz dotychczasowe własne hasło i port MariaDB.
Nie publikuj tego lokalnego pliku z rzeczywistym hasłem.

**Plik `db.php` (pełny kod):**

```php
<?php
function polaczZBaza()
{
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
    mysqli_set_charset($db, "utf8mb4");
    return $db;
}
```

**Plik `funkcje.php` (pełny kod):**

```php
<?php
function poprawnyNumerSali($numer)
{
    return is_string($numer) && preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) === 1;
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

function czySalaTestowa($numer)
{
    return is_string($numer) && preg_match('/\ALAB-[A-Za-z0-9-]{1,6}\z/i', $numer) === 1;
}
```

`poprawnyNumerSali()` sprawdza napis już przygotowany przez `trim()` w stronie formularza.
Nie przycina go potajemnie; tę samą wartość potem przekazujesz do SQL.
`&&` przestaje sprawdzać dalszą część, gdy pierwszy warunek jest fałszywy, więc do `preg_match()` nie trafia tablica.
`pobierzNumerSali()` jest dokładnie odczytem znanym z edycji i usuwania.
`czySalaTestowa()` skupia regułę prefiksu w jednym miejscu dla listy i strony kasowania.
To nadal nie zastępuje warunku w samym `DELETE` ani klucza obcego.

Wprowadź następujące zmiany w **czterech** istniejących stronach: `sala.php`, `dodaj.php`, `edytuj.php` i `usun.php`.

1. Bezpośrednio po początkowym `<?php` dodaj oba dołączenia. Pozostałe instrukcje, w tym `session_start()` przed treścią, zostają w swoich stronach.

```php
require_once __DIR__ . "/db.php";
require_once __DIR__ . "/funkcje.php";
```

2. W każdej z czterech stron zastąp te trzy instrukcje połączenia:

```php
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
$db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
mysqli_set_charset($db, "utf8mb4");
```

jedną instrukcją, zachowując jej położenie wewnątrz `try`:

```php
$db = polaczZBaza();
```

3. Z `edytuj.php` i `usun.php` usuń całe lokalne definicje `function pobierzNumerSali(...)`, od nagłówka funkcji do jej zamykającej klamry. Wywołania funkcji zostaw; korzystają teraz ze wspólnego pliku.
4. W `dodaj.php` i `edytuj.php` zastąp warunek `preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) !== 1` warunkiem `!poprawnyNumerSali($numer)`. Odczyt i `trim()` zostaw przed nim.
5. W `usun.php` zastąp warunek `preg_match('/\ALAB-[A-Za-z0-9-]{1,6}\z/i', $numer) !== 1` warunkiem `!czySalaTestowa($numer)`. Nie zmieniaj SQL kasowania, tokenu ani potwierdzenia.

Nie dodawaj zamykającego `?>` w plikach zawierających tylko funkcje PHP.
Unikniesz przypadkowego wypisania białych znaków przed nagłówkami odpowiedzi.
Po zmianach odczytaj znaną kartę, otwórz dodawanie, edycję i potwierdzenie usunięcia własnej sali.
Widok i zachowanie powinny być takie jak wcześniej.
Jeśli pojawi się „Cannot redeclare”, sprawdź punkt 3; ta sama definicja została w dwóch miejscach.

**Typowy błąd:** użycie funkcji bez dołączenia pliku z definicją.
PHP zgłosi „Call to undefined function”.
Nie naprawiaj tego kolejną kopią funkcji; przywróć właściwe dołączenie.

## Ćwiczenie 1. Dlaczego funkcji nie ma?

Wspólny `funkcje.php` leży już w folderze aplikacji.
Zapisz tam poniższy `brak-funkcji.php` i uruchom go w terminalu przez `C:\xampp\php\php.exe brak-funkcji.php`.
Celem jest rozpoznanie błędu zależności, bez kopiowania definicji.
Zaliczenie: zapisujesz przyczynę, dodajesz jedną instrukcję i po poprawce otrzymujesz `bool(true)`.

**Plik `brak-funkcji.php` (pełny kod):**

```php
<?php
var_dump(poprawnyNumerSali("32A"));
```

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

PHP nie szuka automatycznie funkcji w każdym pliku z tego samego folderu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Przed wywołaniem dodaj:

```php
require_once __DIR__ . "/funkcje.php";
```

Bez niego kod kończy się błędem niezdefiniowanej funkcji.
Po dołączeniu pliku funkcja jest znana i zwraca `true` dla `32A`.
Nie potrzebuje połączenia z bazą, bo wywołujesz tylko walidację.

</details>

## Ćwiczenie 2. Reguła bez formularza i bez bazy

W `test-walidacji.php` obok `funkcje.php` przygotuj automatyczny test `poprawnyNumerSali()`.
Dane to `32A`, pusty napis, `32 A`, `ABCDEFGHIJ`, `ABCDEFGHIJK` i tablica `["32A"]`.
Przed uruchomieniem zapisz oczekiwane wartości logiczne.
Umieść dane i oczekiwany wynik w parach, przejdź po nich pętlą i dla każdej porównaj rzeczywisty wynik z oczekiwanym przez `===`.
Program ma wypisać `OK` lub `BŁĄD`, a nie tylko pokazać wyniki do ręcznego odczytania.
Celem jest sprawdzenie samej reguły, bez Apache, formularza i SQL.
Uruchom `C:\xampp\php\php.exe test-walidacji.php` w folderze aplikacji.
Zaliczenie: widzisz sześć `OK`, tablica nie wywołuje błędu typu, a po celowej zmianie jednego oczekiwania test wypisuje w tym miejscu `BŁĄD`.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Jeden przypadek ma niewłaściwy typ danych. Wspólna funkcja powinna poradzić sobie także z nim.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

**Plik `test-walidacji.php` (pełny kod):**

```php
<?php
require_once __DIR__ . "/funkcje.php";
$przypadki = [
    ["32A", true],
    ["", false],
    ["32 A", false],
    ["ABCDEFGHIJ", true],
    ["ABCDEFGHIJK", false],
    [["32A"], false]
];
foreach ($przypadki as $przypadek) {
    $wynik = poprawnyNumerSali($przypadek[0]);
    echo ($wynik === $przypadek[1] ? "OK" : "BŁĄD") . PHP_EOL;
}
```

Każda para zawiera dane pod indeksem `0` i oczekiwanie pod indeksem `1`.
Oczekiwane wyniki w kolejności to `true`, `false`, `false`, `true`, `false`, `false`, więc program wypisuje sześć linii `OK`.
Dziesięć znaków jest dopuszczalne, jedenaście już nie.
Sprawdzenie `is_string()` zatrzymuje tablicę przed wyrażeniem regularnym.
Gdy w pierwszej parze celowo zmienisz oczekiwanie na `false`, pierwsza linia staje się `BŁĄD`; przywróć potem poprawne oczekiwanie.

</details>

## Zadanie. Rejestr sal od początku do końca

Masz już cztery strony po wydzieleniu wspólnych funkcji i stronę po usunięciu.
Celem jest połączenie ich w działający rejestr, nie dopisanie kolejnej odizolowanej strony.
Utwórz `lista-sal.php` w tym samym folderze.
Odczytaj `id_sali` i `numer_sali`, posortuj po oznaczeniu i pokaż dla każdej sali link do karty oraz edycji.
Link do **potwierdzenia**, nie bezpośredniego kasowania, pokazuj tylko wtedy, gdy `czySalaTestowa()` zwraca `true`.
Dodaj link do formularza nowej sali.
Użyj wspólnego połączenia, funkcji oraz bezpiecznego wyświetlania oznaczeń.
Nie zmieniaj praw konta ani tabel.

Dopiero gdy lista istnieje, dodaj powroty do `lista-sal.php` w karcie, dodawaniu, edycji i stronie po usunięciu.
W `sala.php` dopisz po wypisaniu ID:

```php
echo '<p><a href="lista-sal.php">Lista sal</a></p>';
```

W `dodaj.php`, `edytuj.php` i `usunieto-sale.php` przed `</body>` dopisz:

```html
<p><a href="lista-sal.php">Lista sal</a></p>
```

Otwórz `http://localhost/zs5-php/lista-sal.php`.
Wybierz wolne `LAB-K2`, dodaj je, wróć na listę, otwórz kartę, zmień na wolne `LAB-K3`, anuluj pierwsze usuwanie, a potem potwierdź drugie.
Przed próbą zapisz, które ID ma być stałe i kiedy liczba sal się zmieni.
Zaliczenie: lista i karta pokazują to samo oznaczenie, edycja zachowuje ID, anulowanie zachowuje wiersz, a końcowe usunięcie usuwa tylko własny wiersz.
Sala `205` nadal istnieje i nie ma w liście linku usuwania.
Zapisz wyniki odczytów z phpMyAdmin oraz jedną sytuację, której nie wyjaśnia sam komunikat na ekranie.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Lista nie potrzebuje parametru z adresu, więc może użyć zwykłego SELECT. Linki do konkretnych czynności muszą przenosić ID, nie numer z drzwi.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Pozostałe pliki składasz dokładnie według instrukcji wydzielenia kodu powyżej.
Brakującą listę może realizować taki plik:

**Plik `lista-sal.php` (pełny kod):**

```php
<?php
require_once __DIR__ . "/db.php";
require_once __DIR__ . "/funkcje.php";
header("Content-Type: text/html; charset=UTF-8");
try {
    $db = polaczZBaza();
    $wynik = mysqli_query($db, "SELECT id_sali, numer_sali FROM sale ORDER BY numer_sali");
} catch (mysqli_sql_exception $blad) {
    http_response_code(500);
    exit("Nie udało się odczytać listy sal.");
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Rejestr sal</title></head>
<body>
<h1>Rejestr sal</h1>
<p><a href="dodaj.php">Dodaj salę</a></p>
<ul>
<?php while ($wiersz = mysqli_fetch_assoc($wynik)): ?>
    <li>
        <?= htmlspecialchars($wiersz['numer_sali'], ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>
        <a href="sala.php?id=<?= (int) $wiersz['id_sali'] ?>">Karta</a>
        <a href="edytuj.php?id=<?= (int) $wiersz['id_sali'] ?>">Edytuj</a>
        <?php if (czySalaTestowa($wiersz['numer_sali'])): ?>
            <a href="usun.php?id=<?= (int) $wiersz['id_sali'] ?>">Usuń testową</a>
        <?php endif; ?>
    </li>
<?php endwhile; ?>
</ul>
</body>
</html>
<?php
mysqli_free_result($wynik);
mysqli_close($db);
```

Zapytanie listy nie zawiera danych użytkownika, więc nie potrzebuje miejsca `?`.
`while (...):` i `endwhile;` obejmują powtarzany fragment HTML.
`(int)` zapewnia liczbowe ID w linku; oznaczenie jest wyświetlane przez `htmlspecialchars()`.

Przy początkowej liczbie sal `N` scenariusz daje:

| Etap | Oznaczenie własnego ID | Liczba sal |
| --- | --- | --- |
| Po dodaniu | `LAB-K2` | `N + 1` |
| Po edycji | `LAB-K3`, to samo ID | `N + 1` |
| Po anulowaniu | Nadal `LAB-K3` | `N + 1` |
| Po usunięciu | Brak tego ID | `N` |

Brak linku usuwania przy `205` poprawia interfejs, ale odmowę nadal musi wymusić `usun.php`.
Sam komunikat sukcesu nie dowodzi stanu całej tabeli; porównanie odczytów pokazuje, czy nie zmieniono innych wierszy.

</details>

Nie publikujesz działającej aplikacji ani lokalnych haseł.
Kończysz z lokalnym projektem w XAMPP, który umiesz uruchomić i sprawdzić.
Zapisz własnymi słowami, dlaczego jedna reguła w `funkcje.php` jest łatwiejsza do utrzymania niż dwie kopie w formularzach.
