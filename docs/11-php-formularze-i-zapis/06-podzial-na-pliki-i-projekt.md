---
title: Podział programu na pliki i zadanie końcowe
---

# Podział programu na pliki i zadanie końcowe

Aplikacja już działa. Zauważ jednak, że dodawanie i edycja sprawdzają numer sali w ten sam sposób. Gdyby pojawiła się nowa zasada, trzeba poprawić dwa pliki. To dobry moment, by wydzielić wspólną funkcję.

## 1. Jedna funkcja, dwa miejsca użycia

W katalogu ćwiczenia utwórz `walidacja.php`:

```php
<?php
function poprawnyNumerSali($numer)
{
    return is_string($numer) && preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) === 1;
}
```

W `dodaj.php` oraz `edytuj.php` dodaj przy początku pliku:

```php
require_once __DIR__ . "/walidacja.php";
```

Zastąp warunek z `preg_match()` przez `if (!poprawnyNumerSali($numer))`. Wnętrza bloków nie zmieniaj. `__DIR__` to katalog **tego pliku**, a nie katalog, z którego przypadkiem uruchomiono skrypt. `require_once` ładuje potrzebny plik raz w bieżącym wykonaniu. Gdy pliku brakuje, PHP przerywa pracę; napraw ścieżkę zamiast kopiować funkcję do kolejnych stron.

| Plik | Za co odpowiada |
| --- | --- |
| `db.php` | Połączenie lokalne z bazą. Nie wypisuje HTML. Nie publikujesz wersji z hasłem. |
| `walidacja.php` | Sprawdzenie formatu numeru sali. Nie wysyła zapytania. |
| `odczyt-sali.php` | Pobranie numeru jednej sali na podstawie ID. |
| `sala.php`, `dodaj.php`, `edytuj.php`, `usun.php` | Obsługa żądań, zapis i wyświetlenie właściwego ekranu. |

Sprawdź po zmianie, czy `32A` dalej przechodzi, a `sala 32` jest dalej odrzucane na obu formularzach. Poprawiasz organizację kodu, nie zachowanie aplikacji.

## Ćwiczenie 1. Przeniesiona funkcja nie jest widoczna

Na stronie edycji pojawia się komunikat `Call to undefined function poprawnyNumerSali()`, a na stronie dodawania funkcja działa. Podaj, co sprawdzić najpierw. Nie zmieniaj nazwy funkcji.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Każda strona uruchamia się w osobnym żądaniu. To, że jeden plik został dołączony, nie oznacza, że został dołączony w drugim.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Porównaj początek `edytuj.php` z `dodaj.php`. Oba potrzebują `require_once __DIR__ . "/walidacja.php";` przed wywołaniem funkcji. Sprawdź też dokładną nazwę i położenie pliku. Nie duplikuj definicji, aby ukryć brak odsyłacza.

</details>

## Ćwiczenie 2. Sprawdź funkcję bez formularza

Napisz plik konsolowy, który sprawdzi funkcję z `walidacja.php` dla poprawnego oznaczenia, napisu ze spacją w środku i wartości, która w ogóle nie jest napisem. Ma wypisać `OK` lub `BŁĄD`, bez połączenia z bazą.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Przygotuj dla każdego przypadku wartość oraz oczekiwane `true` albo `false`. Porównuj ściśle.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

```php
<?php
require_once __DIR__ . "/walidacja.php";

$przypadki = [
    ["32A", true],
    ["sala 32", false],
    [["205"], false]
];

foreach ($przypadki as $przypadek) {
    $wynik = poprawnyNumerSali($przypadek[0]);
    echo ($wynik === $przypadek[1] ? "OK" : "BŁĄD") . PHP_EOL;
}
```

Oczekujesz trzech wierszy `OK`. Przypadek z tablicą potwierdza, że funkcja nie wywołuje `preg_match()` dla danych niewłaściwego typu.

</details>

## Zadanie końcowe. Rejestr sal do sprawdzenia przed rozpoczęciem zajęć

Przygotuj stronę `lista-sal.php`, z której można wejść do poznanych ekranów. Pobierz salę i jej identyfikator z tabeli `sale`. Pokaż listę posortowaną rosnąco **według oznaczenia tekstowego**. Każdy numer ma prowadzić do karty tej sali, obok daj odsyłacz do edycji. Link do potwierdzenia usunięcia pokazuj **tylko przy salach testowych**. Daj osobny odsyłacz do dodania sali.

Sprawdź całą ścieżkę na własnym wpisie: dodaj `LAB-K2`, wróć do listy, otwórz kartę, zmień oznaczenie na `LAB-K3`, wróć do listy i usuń właśnie ten wpis. Identyfikator ma pozostać bez zmian aż do usunięcia. Sprawdź też, że sala `205` pozostaje w zestawieniu i nie ma linku do usuwania.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Zapytanie o pełną listę nie zawiera danych od przeglądarki, więc może być stałym `SELECT`. W adresach przekazuj ID, a nazwę sali wyświetlaj jako tekst. Link „Usuń” ma otworzyć potwierdzenie, nie wykonywać zapisu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

```php
<?php
require_once __DIR__ . "/db.php";

try {
    $db = polaczZBaza();
    $sale = mysqli_query($db, "SELECT id_sali, numer_sali FROM sale ORDER BY numer_sali");
} catch (mysqli_sql_exception $blad) {
    http_response_code(500);
    exit("Nie udało się pobrać listy sal.");
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Lista sal</title></head>
<body>
<h1>Lista sal</h1>
<p><a href="dodaj.php">Dodaj salę</a></p>
<ul>
<?php while ($sala = mysqli_fetch_assoc($sale)): ?>
    <?php $id = (int) $sala["id_sali"]; ?>
    <li>
        <a href="sala.php?id=<?= $id ?>">
            <?= htmlspecialchars($sala["numer_sali"], ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8") ?>
        </a>
        <a href="edytuj.php?id=<?= $id ?>">Edytuj</a>
        <?php if (preg_match('/\ALAB-[A-Za-z0-9-]{1,6}\z/i', $sala["numer_sali"]) === 1): ?>
            <a href="usun.php?id=<?= $id ?>">Otwórz potwierdzenie usunięcia</a>
        <?php endif; ?>
    </li>
<?php endwhile; ?>
</ul>
</body>
</html>
```

Do karty, edycji i strony potwierdzenia trafia to samo ID. Numer sali służy wyłącznie do wyświetlenia i sprawdzenia, czy jest to sala testowa. Ukrycie linku odpowiada za wygodę, a skrypt `usun.php` niezależnie sprawdza regułę przed zmianą danych.

</details>
