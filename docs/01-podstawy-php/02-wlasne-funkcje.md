---
title: Własne funkcje w PHP
---

# Własne funkcje w PHP

Przygotowujesz opisy dwóch turystów.
Dziś do każdego opisu trzeba dopisać jednostkę „pkt”.
W takim programie poprawiasz tę samą regułę w dwóch miejscach:

```php
<?php
echo "Mewa" . ": " . 12 . PHP_EOL;
echo "Foka" . ": " . 7 . PHP_EOL;
```

Co zrobisz, gdy opisów będzie dwadzieścia?
Zapisz regułę raz, a przy każdym użyciu podaj tylko inne dane.
Taki nazwany fragment programu to **funkcja**.
Znasz już zmienne, warunki i tablice z poprzedniej lekcji.
Teraz nauczysz się oddzielać obliczenie wyniku od jego wypisania.

## Jeden przepis, dwa wywołania

Utwórz folder `C:\2026PHP` i zapisz w nim `wlasne-funkcje.php`.
W terminalu przejdź do tego folderu.
Uruchom `php wlasne-funkcje.php`, a jeżeli PHP nie jest w PATH: `C:\xampp\php\php.exe wlasne-funkcje.php`.
Nie uruchamiaj Apache ani MariaDB.

**Plik `wlasne-funkcje.php` (pełny kod):**

```php
<?php
function opiszTuryste($nick, $punkty)
{
    $opis = $nick . ": " . $punkty . " pkt";
    return $opis;
}

$pierwszy = opiszTuryste("Mewa", 12);
$drugi = opiszTuryste("Foka", 7);
echo $pierwszy . PHP_EOL;
echo $drugi . PHP_EOL;
```

Dane to `Mewa`, `12`, `Foka`, `7`.
Po uruchomieniu zobaczysz dwie linie:

```text
Mewa: 12 pkt
Foka: 7 pkt
```

Definicja zaczyna się od `function`.
Sama definicja jeszcze nie tworzy opisu konkretnego turysty.
Dopiero zapis `opiszTuryste("Mewa", 12)` **wywołuje** funkcję.

| Zapis | Znaczenie |
| --- | --- |
| `$nick`, `$punkty` w nagłówku | Parametry, czyli miejsca na dane przyjęte przez funkcję. |
| `"Mewa"`, `12` w wywołaniu | Argumenty, czyli konkretne przekazywane wartości. |
| `$opis` | Zmienna lokalna, używana wewnątrz tego wywołania. |
| `return $opis` | Kończy wywołanie i przekazuje wynik do miejsca, z którego wywołano funkcję. |
| `echo $pierwszy` | Wypisuje wartość już odebraną z funkcji. |

Prześledź pierwsze wywołanie.
Parametr `$nick` otrzymuje `"Mewa"`, a `$punkty` otrzymuje `12`.
Funkcja tworzy napis `Mewa: 12 pkt` i zwraca go przez `return`.
Program przypisuje ten napis do `$pierwszy`.
Dopiero następna instrukcja `echo` wypisuje go w terminalu.
`PHP_EOL` dodaje koniec wiersza.

Zmienna `$opis` nie jest dostępna poza funkcją.
Nie próbuj odczytać jej po wywołaniu przez `echo $opis;`.
PHP zgłosi niezdefiniowaną zmienną.
Odbierz wynik przez `return`, tak jak w `$pierwszy`.

## `return` i `echo` robią inne rzeczy

Chcesz jeszcze użyć wyniku w obliczeniu.
Czy funkcja, która go tylko wypisze, wystarczy?
Poniższy plik jest **celowo błędną wersją funkcji mającej zwracać liczbę**.
Zapisz go obok poprzedniego programu i uruchom `php echo-zamiast-return.php`.

**Plik `echo-zamiast-return.php` (pełny kod):**

```php
<?php
function podwoj($liczba)
{
    echo $liczba * 2;
}
$wynik = podwoj(6);
var_dump($wynik);
```

Zobaczysz `12NULL`.
`12` zostało wypisane wewnątrz funkcji, ale `$wynik` otrzymał `null`, czyli brak zwróconej wartości.
`var_dump()` pokazuje wartość razem z jej typem; dla braku wartości wypisuje `NULL`.
Popraw linię `echo $liczba * 2;` na `return $liczba * 2;`.
Po ponownym uruchomieniu zobaczysz `int(12)`, bez wcześniejszego wypisania `12`.
Teraz wynik można dodać do innej liczby, sprawdzić w warunku albo wypisać później.

## Kiedy wydzielić funkcję?

Użyj jej, kiedy kilka miejsc ma stosować tę samą regułę lub wynik ma być użyty dalej.
Nie przenoś do funkcji przypadkowych linii tylko po to, żeby plik był krótszy.
Nazwa powinna mówić, jaki wynik otrzymasz.
W dalszych lekcjach jedna funkcja będzie sprawdzać oznaczenie sali, a inna zwracać połączenie z bazą.

Typowy błąd to zdefiniowanie funkcji bez wywołania.
Nie zobaczysz wtedy jej wyniku.
Drugim błędem jest oczekiwanie, że samo `return` coś wypisze.
Odebraną wartość musi wykorzystać reszta programu.

## Ćwiczenie 1. Droga wyniku

Celem jest prześledzenie wartości, bez zgadywania po ostatniej linii.
Zapisz `droga.php` w `C:\2026PHP`.
Przed uruchomieniem zapisz cztery rzeczy: wartość parametru, wartość zwracaną, wartość `$wynik` i tekst na ekranie.
Potem uruchom `php droga.php`.
Zaliczenie: cztery zapisane wartości zgadzają się z kodem i wynikiem programu.

**Plik `droga.php` (pełny kod):**

```php
<?php
function podwoj($liczba)
{
    return $liczba * 2;
}
$wynik = podwoj(6);
echo $wynik + 1;
```

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Wywołanie kończy się, zanim program wykona dodawanie w ostatniej linii.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Parametr otrzymuje `6`.
Funkcja zwraca `12` i tyle otrzymuje `$wynik`.
Na ekran trafia `13`, ponieważ dodawanie następuje dopiero przy `echo`.
Funkcja nie zwraca `13` i sama niczego nie wypisuje.

</details>

## Ćwiczenie 2. Jedna reguła dla dwóch etykiet

Masz dwa fragmenty z tą samą decyzją:

```php
<?php
$numer = "32";
$pietro = 0;
if ($pietro === 0) {
    echo "Sala " . $numer . ", parter" . PHP_EOL;
} else {
    echo "Sala " . $numer . ", piętro " . $pietro . PHP_EOL;
}
$numer = "205";
$pietro = 2;
if ($pietro === 0) {
    echo "Sala " . $numer . ", parter" . PHP_EOL;
} else {
    echo "Sala " . $numer . ", piętro " . $pietro . PHP_EOL;
}
```

W `C:\2026PHP\etykiety.php` zastąp oba warunki jedną funkcją `etykietaSali($numer, $pietro)`.
Funkcja ma zwracać napis, a program wypisywać dwie etykiety.
Uruchom `php etykiety.php`.
Zaliczenie: wyniki pozostają takie same, a decyzja o parterze występuje w definicji tylko raz.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Dane zmienne staną się parametrami. Wspólna decyzja ma zostać w funkcji, a wypisywanie poza nią.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

**Plik `etykiety.php` (pełny kod):**

```php
<?php
function etykietaSali($numer, $pietro)
{
    if ($pietro === 0) {
        return "Sala " . $numer . ", parter";
    }
    return "Sala " . $numer . ", piętro " . $pietro;
}
echo etykietaSali("32", 0) . PHP_EOL;
echo etykietaSali("205", 2) . PHP_EOL;
```

Wyniki to `Sala 32, parter` i `Sala 205, piętro 2` w osobnych wierszach.
Zmianę nazwy parteru wykonasz teraz w jednym miejscu.

</details>

## Zadanie. Czy grupa się zmieści?

Do wycieczki trzeba przypisać salę.
W `C:\2026PHP\miejsca-test.php` napisz funkcję `miesciSie($uczniowie, $miejsca)`, która zwraca `true` lub `false`, niczego nie wypisując.
Sprawdź pary `27, 28`, `28, 28` i `29, 28` przez `var_dump()` poza funkcją.
Uruchom `php miejsca-test.php`.
Zaliczenie: rozstrzygasz także przypadek, w którym nie zostaje ani jedno wolne miejsce, i uzasadniasz użyty operator.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Brak wolnego miejsca nie jest tym samym co brak miejsca dla jednego ucznia.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

**Plik `miejsca-test.php` (pełny kod):**

```php
<?php
function miesciSie($uczniowie, $miejsca)
{
    return $uczniowie <= $miejsca;
}
var_dump(miesciSie(27, 28));
var_dump(miesciSie(28, 28));
var_dump(miesciSie(29, 28));
```

Kolejne wyniki to `bool(true)`, `bool(true)` i `bool(false)`.
Równość też oznacza, że cała grupa się mieści, dlatego używamy `<=`.

</details>

Na koniec zamień `return` na `echo` w funkcji `podwoj` z ćwiczenia 1.
Przed uruchomieniem przewidź oddzielnie to, co funkcja wypisze, i to, co otrzyma `$wynik`.
Porównaj z wcześniejszym doświadczeniem z `var_dump()` i przywróć poprawną wersję.
Zapisz własnym zdaniem, dlaczego wynik zwrócony można wykorzystać więcej niż raz.
