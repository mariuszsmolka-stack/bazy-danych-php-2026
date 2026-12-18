---
title: Podział programu na pliki i zadanie końcowe
---

# Podział programu na pliki i zadanie końcowe

W dodawaniu i edycji jest już ta sama reguła oznaczenia sali.
Gdy trzeba ją zmienić, poprawiasz dwa miejsca, tak jak dwa opisy turystów na początku nauki funkcji.
Teraz działająca aplikacja jest dobrym powodem, żeby wydzielić wspólny kod.
Zachowasz listę, kartę, dodawanie, edycję i kontrolowane usuwanie, bez tworzenia nowej bazy ani zmiany tabel.

<a id="ćwiczenie-2-reguła-bez-formularza-i-bez-bazy"></a>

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


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Pierwsza próba - plik obok to jeszcze nie zależność

Rozpoznasz brak dołączenia definicji, żeby nie naprawiać go kopiowaniem funkcji do każdej strony.
Zacznij od `rozszerzenia/brak-funkcji.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/rozszerzenia/brak-funkcji.php`.
funkcje.php leży już obok gotowej próby.
Napraw jedną zależność PHP, nie przenoś definicji do pliku próby.
Wynik dla 32A to bool(true).
Zmień argument na 32 A: bool(false), bez połączenia z bazą.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

PHP nie przeszukuje automatycznie pozostałych plików folderu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/brak-funkcji.php`:

```php
<?php
require_once __DIR__ . "/funkcje.php";
var_dump(poprawnyNumerSali("32A"));
```

require_once dołącza wspólną definicję.
Dane do walidacji nie wymagają tworzenia połączenia z bazą.

</details>

<a id="ćwiczenie-1-dlaczego-funkcji-nie-ma"></a>

## Zastosowanie - test ma sam wykryć pomyłkę

Zbudujesz test porównujący wynik z oczekiwaniem, żeby sześć wypisanych wartości nie wymagało ręcznego zgadywania.
Zacznij od `rozszerzenia/test-walidacji.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/rozszerzenia/test-walidacji.php`.
W pliku są sześć par danych i oczekiwań oraz gotowe miejsce komunikatu.
Uzupełnij porównanie PHP; funkcji walidującej i danych nie zmieniaj.
Zobacz sześć OK.
Celowo odwróć jedno oczekiwanie: tylko ten przypadek ma dać BŁĄD.
Tablica jako wejście nie może wywołać błędu typu.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Otrzymany wynik i oczekiwanie nie są tym samym polem pary.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/test-walidacji.php`:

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

Ścisłe porównanie sprawdza również typ wyniku.
Test kontrolny z błędnym oczekiwaniem wykazuje, że program nie wypisuje OK bezwarunkowo.

</details>

<a id="zadanie-rejestr-sal-od-początku-do-końca"></a>

## Zastosowanie - rejestr działa jako całość

Połączysz kontrolę interfejsu z kontrolą serwera, żeby brak linku nie był jedyną ochroną danych.
Zacznij od `rozszerzenia/projekt/lista-sal.php` z paczki warsztatu, na kopii `uczniowie_ZS5_php`.
Otwórz `http://localhost/warsztat-php/rozszerzenia/projekt/lista-sal.php`.
Cały gotowy szkielet aplikacji jest w folderze projekt; połączenie ustaw tylko w db.php.
SQL i widoki są gotowe.
Napraw wybór sal, dla których PHP pokazuje link usuwania, a potem sam zaplanuj test przejścia przez dodanie, kartę, edycję, anulowanie i usunięcie własnego wiersza.
205 nie ma linku usunięcia, LAB-K2 go ma.
Dodaj LAB-K2, zmień na LAB-K3, anuluj pierwsze usuwanie i potwierdź drugie.
ID pozostaje stałe do usunięcia, liczby sal to N+1, N+1, N+1, N.
Ręczne wejście na usun.php z ID 205 nadal daje 403.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Reguła widoczności linku powinna użyć tej samej wspólnej funkcji co reguła serwera.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/projekt/lista-sal.php`:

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

Lista korzysta z czySalaTestowa, a serwer sprawdza tę regułę ponownie.
Pełna próba dowodzi zgodności stron oraz stanu danych, nie tylko obecności przycisków.

</details>
