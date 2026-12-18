---
title: "Tablice w PHP: listy, klucze i rekordy"
---

# Tablice w PHP: listy, klucze i rekordy

Masz kilka cen albo kilka pól jednej wycieczki.
Nie chcesz tworzyć osobnej zmiennej dla każdej wartości.
Najpierw rozdziel dwa pytania: **„Który element?”** pyta o pozycję, a **„Które pole?”** lub **„Który rekord o tym ID?”** pyta o klucz.
PHP ma jeden typ `array`, używany zarówno do list, jak i do danych wyszukiwanych po kluczach.
Znane Ci pythonowe `list` i `dict` pomagają porównać te zastosowania.
Nie są identycznymi typami we wszystkich szczegółach.

## Pliki i sposób pracy

[Pobierz przykłady i pliki startowe zadań]({{ '/12-php-inf03/pliki/tablice-php.zip' | relative_url }}).
Rozpakuj do `C:\xampp\htdocs\tablice-php`.
Włącz Apache i otwieraj podane pliki przez `http://localhost/tablice-php/`, np. `01-ceny.php`.
Główne przykłady działają bez MariaDB.
Każdy blok poniżej jest kompletnym plikiem, chyba że jest wyraźnie oznaczony jako fragment późniejszej lekcji.
Gotowe `header` ustawia odpowiedź tekstową w UTF-8, żeby przeglądarka pokazała osobne linie.
Przed rozwinięciem wyniku przewidź, co odczyta każdy nawias.

## Lista cen: wybierasz element po pozycji

Przechowujesz kolejne ceny, a nie pola jednego obiektu.
W świeżo utworzonej liście `[20, 30, 45]` klucze to 0, 1 i 2.
W `$ceny[1]` pierwszy i jedyny nawias wybiera drugi element; kolejnego poziomu tu nie ma.
**Plik `01-ceny.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$ceny = [20, 30, 45];
echo $ceny[1] . "\n";
$ceny[] = 55;
echo count($ceny) . "\n";
echo $ceny[3] . "\n";
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź wynik</summary>

```text
30
4
55
```

</details>

`$ceny[] = 55` dopisuje wartość na końcu.
`count()` daje liczbę elementów: 4, a ostatni indeks tej listy wynosi 3.
Odczyt `$ceny[4]` nie wskazuje czwartego elementu.
To nie jest ogólna obietnica ciągłych kluczy każdej tablicy PHP; za chwilę zobaczysz klucze 46 i 81.

| Czynność na tych samych danych | Python `list` | PHP `array` |
| --- | --- | --- |
| Utworzenie | `ceny = [20, 30, 45]` | `$ceny = [20, 30, 45];` |
| Druga cena | `ceny[1]` | `$ceny[1]` |
| Dopisanie 55 | `ceny.append(55)` | `$ceny[] = 55;` |
| Liczba elementów | `len(ceny)` | `count($ceny)` |

## Jeden rekord: wybierasz nazwane pole

Nazwa i cena opisują tę samą wycieczkę, więc trzymasz je w jednym rekordzie.
W `$wycieczka["cena"]` nawias wybiera pole cena; nie wybiera drugiej wycieczki.
`=>` zapisuje parę klucz i wartość przy tworzeniu tablicy.
Nawias z kluczem służy później do odczytu lub przypisania.

| Python `dict` | PHP `array` |
| --- | --- |
| `{"nazwa": "Gejzer", "cena": 20}` | `["nazwa" => "Gejzer", "cena" => 20]` |
| `wycieczka["cena"]` | `$wycieczka["cena"]` |

**Plik `02-rekord.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$wycieczka = ["nazwa" => "Gejzer", "cena" => 20];
echo $wycieczka["cena"] . "\n";
$wycieczka["cena"] = 25;
$wycieczka["doplata"] = 5;
echo $wycieczka["cena"] . "\n";
echo $wycieczka["doplata"] . "\n";
echo count($wycieczka) . "\n";
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź wynik</summary>

```text
20
25
5
3
```

</details>

Przypisanie pod istniejącym kluczem cena zmieniło 20 na 25.
Nie powstało drugie pole o nazwie cena.
Nowy klucz doplata dodał trzeci element; `count($wycieczka)` liczy tu pola, nie wycieczki.
W przykładzie zmieniasz tylko tablicę w pamięci, nie rekord bazy.

## Lista rekordów: najpierw wycieczka, potem pole

Zewnętrzna lista ustala kolejność dwóch wycieczek.
W `$wycieczki[1]["cena"]` pierwszy nawias wybiera drugi rekord, a drugi pole cena w tym rekordzie.
Zmiennej pośredniej używamy do pokazania obu kroków.
**Plik `03-lista-rekordow.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$wycieczki = [
    ["nazwa" => "Gejzer", "cena" => 20],
    ["nazwa" => "Wodospad", "cena" => 30]
];
echo $wycieczki[1]["cena"] . "\n";
$rekord = $wycieczki[1];
echo $rekord["cena"] . "\n";
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź wynik</summary>

```text
30
30
```

</details>

Pythonowa lista słowników na tych samych danych wygląda tak:

```python
wycieczki = [
    {"nazwa": "Gejzer", "cena": 20},
    {"nazwa": "Wodospad", "cena": 30}
]
print(wycieczki[1]["cena"])
rekord = wycieczki[1]
print(rekord["cena"])
```

Oba odczyty w każdym języku dają 30.
Tablica wewnątrz listy jest całym rekordem, nie pojedynczą ceną.

## Rekordy pod ID: liczba nie musi być pozycją

Znasz identyfikator wycieczki i chcesz od razu trafić do jej rekordu.
Tutaj 46 i 81 są jawnymi kluczami danych demonstracyjnych, bez połączenia z bazą.
W `$wycieczkiPoId[46]["nazwa"]` pierwszy nawias wybiera klucz ID 46, drugi pole nazwa.
**Plik `04-rekordy-po-id.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$wycieczkiPoId = [
    46 => ["nazwa" => "Gejzer", "cena" => 20],
    81 => ["nazwa" => "Wodospad", "cena" => 30]
];
echo $wycieczkiPoId[46]["nazwa"] . "\n";
echo $wycieczkiPoId[81]["cena"] . "\n";
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź wynik</summary>

```text
Gejzer
30
```

</details>

Dlaczego `$wycieczkiPoId[0]` nie wybiera tutaj pierwszego rekordu?

<details markdown="1" class="lesson-hint">
<summary>Wyjaśnienie</summary>

Tablica ma klucze 46 i 81, a nie 0 i 1.
`[0]` żąda wartości pod kluczem 0, którego tu nie zapisano.
Pierwszy element w kolejności dodania nie musi mieć klucza 0.

</details>

PHP `array` zachowuje kolejność dodawania elementów, ale odczyt przez nawias pyta o klucz.
W Pythonie podobny wybór po ID zapisałbyś w `dict`, a nie przez indeks listy.
Podobieństwo zastosowania nie oznacza identycznych zasad typów i przekształcania kluczy w obu językach.

## Nazwa wycieczki wskazuje listę dni

Chcesz zachować liczbę uczestników w kolejnych dniach jednej wycieczki.
W `$statystyki["Gejzer"][1]` pierwszy nawias wybiera listę Gejzeru, a drugi jej drugi dzień.
**Plik `05-liczniki-dni.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$statystyki = ["Gejzer" => [18, 25, 21]];
echo $statystyki["Gejzer"][1] . "\n";
$statystyki["Gejzer"][] = 30;
echo $statystyki["Gejzer"][3] . "\n";
echo count($statystyki["Gejzer"]) . "\n";
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź wynik</summary>

```text
25
30
4
```

</details>

Wartością klucza Gejzer jest cała lista.
Puste `[]` dopisuje dzień właśnie do tej wewnętrznej listy.
`count($statystyki)` dałoby 1, czyli liczbę wycieczek, a nie cztery dni.

## Nazwa wycieczki wskazuje nazwane liczniki

Potrzebujesz osobno dorosłych i dzieci, zamiast kolejnych dni.
W `$statystyki["Gejzer"]["dzieci"]` pierwszy nawias wybiera wycieczkę, drugi konkretny rodzaj licznika.
**Plik `06-nazwane-liczniki.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$statystyki = [
    "Gejzer" => ["dorosli" => 18, "dzieci" => 2],
    "Wodospad" => ["dorosli" => 25, "dzieci" => 4]
];
$statystyki["Gejzer"]["dzieci"]++;
echo "Gejzer dzieci: " . $statystyki["Gejzer"]["dzieci"] . "\n";
echo "Gejzer dorośli: " . $statystyki["Gejzer"]["dorosli"] . "\n";
echo "Wodospad dzieci: " . $statystyki["Wodospad"]["dzieci"] . "\n";
echo "Wodospad dorośli: " . $statystyki["Wodospad"]["dorosli"] . "\n";
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź wynik</summary>

```text
Gejzer dzieci: 3
Gejzer dorośli: 18
Wodospad dzieci: 4
Wodospad dorośli: 25
```

</details>

`++` zwiększa wybraną wartość o 1.
Zmieniła się tylko liczba dzieci Gejzeru.
Kontrola pozostałych liczb chroni przed zmianą całego rekordu lub licznika innej wycieczki.

<a id="operacje-na-tablicach"></a>

## Dodawanie, zmiana i usuwanie elementów

Masz już gotową strukturę danych.
Teraz dopiszesz wynik, poprawisz pole albo usuniesz niepotrzebny wpis.
Wszystkie przykłady i ćwiczenia w tym podrozdziale działają bez SQL, bazy, formularza i pisania HTML.
Pliki `operacje-*.php` są w tej samej paczce co wcześniejsze przykłady.
Jeśli masz już własne rozwiązania, wypakuj do folderu `tablice-php` tylko te nowe pliki, aby ich nie nadpisać.
Otwieraj je przez `http://localhost/tablice-php/`, np. `operacje-01-dopisywanie.php`.
`print_r()` pokazuje tablicę: `[klucz] => wartość`.
Przed rozwinięciem wyniku przewidź zmianę i sprawdź także dane, których nie wolno ruszyć.

### Dopisz następny dzień

Lista ma trzy wyniki: 18, 25 i 21.
Chcesz dopisać 30, zachowując wcześniejsze dni.
Zapis `$dni[] = 30;` dopisuje element do zwykłej listy.
Zapis `$statystyki["Gejzer"][] = 30;` dopisuje go do listy wewnątrz tablicy.
Puste `[]` oznacza dopisanie elementu, a nie zastąpienie całej listy.

**Plik `operacje-01-dopisywanie.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$dni = [18, 25, 21];
echo "Lista przed:\n";
print_r($dni);
$dni[] = 30;
echo "Lista po:\n";
print_r($dni);
$statystyki = ["Gejzer" => [18, 25, 21], "Wodospad" => [8, 9, 10]];
echo "Grupy przed:\n";
print_r($statystyki);
$statystyki["Gejzer"][] = 30;
echo "Grupy po:\n";
print_r($statystyki);
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź stany przed i po</summary>

```text
Lista przed:
Array
(
    [0] => 18
    [1] => 25
    [2] => 21
)
Lista po:
Array
(
    [0] => 18
    [1] => 25
    [2] => 21
    [3] => 30
)
Grupy przed:
Array
(
    [Gejzer] => Array
        (
            [0] => 18
            [1] => 25
            [2] => 21
        )

    [Wodospad] => Array
        (
            [0] => 8
            [1] => 9
            [2] => 10
        )

)
Grupy po:
Array
(
    [Gejzer] => Array
        (
            [0] => 18
            [1] => 25
            [2] => 21
            [3] => 30
        )

    [Wodospad] => Array
        (
            [0] => 8
            [1] => 9
            [2] => 10
        )

)
```

</details>

Po obu dopisaniach lista Gejzeru ma wartości 18, 25, 21, 30.
Wodospad nadal ma własną listę 8, 9, 10.
Nie używaj tu `$statystyki["Gejzer"] = 30;`: zastąpiłoby to listę jedną liczbą.

### Dodaj pole albo zmień jego wartość

Rekord ma już cenę, ale nie ma dopłaty.
Najpierw dodasz dopłatę 5, potem poprawisz cenę na 25.

**Plik `operacje-02-pola.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$wycieczka = ["nazwa" => "Gejzer", "cena" => 20];
echo "Przed:\n";
print_r($wycieczka);
$wycieczka["doplata"] = 5;
echo "Po dodaniu pola:\n";
print_r($wycieczka);
$wycieczka["cena"] = 25;
echo "Po zmianie ceny:\n";
print_r($wycieczka);
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź stany przed i po</summary>

```text
Przed:
Array
(
    [nazwa] => Gejzer
    [cena] => 20
)
Po dodaniu pola:
Array
(
    [nazwa] => Gejzer
    [cena] => 20
    [doplata] => 5
)
Po zmianie ceny:
Array
(
    [nazwa] => Gejzer
    [cena] => 25
    [doplata] => 5
)
```

</details>

`$wycieczka["doplata"] = 5;` dodaje pole, którego nie było.
`$wycieczka["cena"] = 25;` zmienia wartość istniejącego pola.
To samo przypisanie ma inny efekt zależnie od tego, czy klucz już istnieje.
Nie powstają dwa pola `cena`.

### Usuń nazwane pole

`unset($wycieczka["doplata"]);` usuwa pole razem z jego kluczem.
Porównaj to z zapisaniem 0 i `null`.

**Plik `operacje-03-usun-pole.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$wycieczka = ["nazwa" => "Gejzer", "cena" => 25, "doplata" => 5];
echo "Przed:\n";
print_r($wycieczka);
unset($wycieczka["doplata"]);
echo "Po usunieciu:\n";
print_r($wycieczka);
$wycieczka["doplata"] = 0;
echo "Po wpisaniu 0:\n";
print_r($wycieczka);
$wycieczka["doplata"] = null;
echo "Po wpisaniu null:\n";
print_r($wycieczka);
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź stany przed i po</summary>

```text
Przed:
Array
(
    [nazwa] => Gejzer
    [cena] => 25
    [doplata] => 5
)
Po usunieciu:
Array
(
    [nazwa] => Gejzer
    [cena] => 25
)
Po wpisaniu 0:
Array
(
    [nazwa] => Gejzer
    [cena] => 25
    [doplata] => 0
)
Po wpisaniu null:
Array
(
    [nazwa] => Gejzer
    [cena] => 25
    [doplata] =>
)
```

</details>

Po `unset()` w wyniku nie ma już wiersza `[doplata]`.
Przypisanie 0 dodaje to pole ponownie: dopłata wynosi zero.
Przypisanie `null` zachowuje pole, ale zapisuje w nim brak wartości.
W `print_r()` nadal widać `[doplata] =>`, choć miejsce po strzałce jest puste.
Usunięcie pola, zero i `null` to trzy różne stany.

### Usuń jeden dzień albo całą grupę

Zacznij od Gejzeru `[18, 25, 21]` i Wodospadu `[8, 9, 10]`.
Dopisz Gejzerowi 30, a potem usuń błędny wpis spod indeksu 1.
Na końcu porównaj to z usunięciem całej grupy.

**Plik `operacje-04-dzien-i-grupa.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$statystyki = ["Gejzer" => [18, 25, 21], "Wodospad" => [8, 9, 10]];
echo "Przed:\n";
print_r($statystyki);
$statystyki["Gejzer"][] = 30;
echo "Po dopisaniu dnia:\n";
print_r($statystyki);
unset($statystyki["Gejzer"][1]);
echo "Po usunieciu jednego dnia:\n";
print_r($statystyki);
unset($statystyki["Gejzer"]);
echo "Po usunieciu calej grupy:\n";
print_r($statystyki);
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź stany przed i po</summary>

```text
Przed:
Array
(
    [Gejzer] => Array
        (
            [0] => 18
            [1] => 25
            [2] => 21
        )

    [Wodospad] => Array
        (
            [0] => 8
            [1] => 9
            [2] => 10
        )

)
Po dopisaniu dnia:
Array
(
    [Gejzer] => Array
        (
            [0] => 18
            [1] => 25
            [2] => 21
            [3] => 30
        )

    [Wodospad] => Array
        (
            [0] => 8
            [1] => 9
            [2] => 10
        )

)
Po usunieciu jednego dnia:
Array
(
    [Gejzer] => Array
        (
            [0] => 18
            [2] => 21
            [3] => 30
        )

    [Wodospad] => Array
        (
            [0] => 8
            [1] => 9
            [2] => 10
        )

)
Po usunieciu calej grupy:
Array
(
    [Wodospad] => Array
        (
            [0] => 8
            [1] => 9
            [2] => 10
        )

)
```

</details>

`unset($statystyki["Gejzer"][1]);` usuwa tylko jeden dzień.
Gejzer zostaje, a jego wpisy to `[0] => 18`, `[2] => 21`, `[3] => 30`.
**`unset()` nie przesuwa pozostałych kluczy.**
`unset($statystyki["Gejzer"]);` usuwa klucz Gejzer razem z całą jego listą.
W obu przypadkach dane Wodospadu pozostają bez zmian: 8, 9, 10.

### Osobno: ponowna numeracja zwykłej listy

Jeśli potrzebujesz znów kluczy 0, 1, 2 w zwykłej liście, użyj `array_values()`.
Funkcja zwraca nową listę wartości, więc przypisz wynik z powrotem do zmiennej.
To dodatkowa decyzja, a nie część działania `unset()`.

**Plik `operacje-05-numeracja.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$dni = [0 => 18, 2 => 21, 3 => 30];
echo "Przed:\n";
print_r($dni);
$dni = array_values($dni);
echo "Po ponownej numeracji:\n";
print_r($dni);
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź stany przed i po</summary>

```text
Przed:
Array
(
    [0] => 18
    [2] => 21
    [3] => 30
)
Po ponownej numeracji:
Array
(
    [0] => 18
    [1] => 21
    [2] => 30
)
```

</details>

Wartości zostały te same: 18, 21, 30.
Zmieniły się klucze: z 0, 2, 3 na 0, 1, 2.
**Nie stosuj takiej numeracji do tablic kluczowanych ID ani nazwami.**
Klucze 46 i 81 albo Gejzer i Wodospad są potrzebnymi informacjami, a `array_values()` by je usunęło.

### Znam wartość, ale nie znam jej indeksu

Chcesz usunąć pierwszy pomiar równy 18.
`array_search($szukana, $lista, true)` zwraca klucz pierwszego pasującego elementu albo `false`, gdy go nie znajdzie.
`true` wymaga zgodności wartości i typu, więc liczba 18 nie jest tym samym co napis `"18"`.

**Plik `operacje-06-po-wartosci.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$lista = [18, 25, 18, 21];
$szukana = 18;
echo "Przed:\n";
print_r($lista);
$indeks = array_search($szukana, $lista, true);
if ($indeks !== false) {
    echo "Znaleziony indeks: " . $indeks . "\n";
    unset($lista[$indeks]);
} else {
    echo "Nie znaleziono wartosci.\n";
}
echo "Po probie usuniecia:\n";
print_r($lista);
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź stany przed i po</summary>

```text
Przed:
Array
(
    [0] => 18
    [1] => 25
    [2] => 18
    [3] => 21
)
Znaleziony indeks: 0
Po probie usuniecia:
Array
(
    [1] => 25
    [2] => 18
    [3] => 21
)
```

</details>

Pierwsze 18 jest pod indeksem 0.
Dlatego warunek musi sprawdzać `$indeks !== false`.
Zwykłe `if ($indeks)` potraktowałoby poprawny indeks 0 jako fałsz i niczego nie usunęło.
Drugie 18, spod klucza 2, pozostaje na miejscu: wyszukaliśmy tylko pierwsze dopasowanie.
Teraz zmień jedynie `$szukana` na 99 i uruchom cały plik ponownie, od danych startowych.
Brak dopasowania ma pozostawić listę `[18, 25, 18, 21]` bez zmian, także jej element spod indeksu 0.
Nie wywołuj `unset($lista[$indeks])` bez sprawdzenia wyniku wyszukiwania.

### Ćwiczenie 1. Dopisz dzień bez utraty danych

**Po co?** Dopiszesz nowy wynik bez kasowania historii ani danych drugiej wycieczki.
Start: `operacje-cwiczenie-1.php` z paczki, Gejzer `[18, 25, 21]`, Wodospad `[8, 9, 10]`.
Otwórz plik w edytorze i dopisz jeden wynik 30 w oznaczonym miejscu.
Nie zmieniaj danych startowych ani linii `print_r()`.
Uruchom `http://localhost/tablice-php/operacje-cwiczenie-1.php`.
**Warunek zaliczenia:** Gejzer ma kolejno 18, 25, 21, 30 pod kluczami 0, 1, 2, 3, a Wodospad nadal 8, 9, 10.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Wybierz listę Gejzeru i użyj pustych nawiasów na ostatnim poziomie.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

**Pełny plik `operacje-cwiczenie-1.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$statystyki = ["Gejzer" => [18, 25, 21], "Wodospad" => [8, 9, 10]];
echo "Przed:\n";
print_r($statystyki);
$statystyki["Gejzer"][] = 30;
echo "Po:\n";
print_r($statystyki);
```

**Wynik:**

```text
Przed:
Array
(
    [Gejzer] => Array
        (
            [0] => 18
            [1] => 25
            [2] => 21
        )

    [Wodospad] => Array
        (
            [0] => 8
            [1] => 9
            [2] => 10
        )

)
Po:
Array
(
    [Gejzer] => Array
        (
            [0] => 18
            [1] => 25
            [2] => 21
            [3] => 30
        )

    [Wodospad] => Array
        (
            [0] => 8
            [1] => 9
            [2] => 10
        )

)
```

Puste `[]` dopisało dzień zamiast zastąpić listę.
Pierwsze trzy wyniki i cała lista Wodospadu zostały zachowane.

</details>

### Ćwiczenie 2. Usuń wpis, nie całą grupę

**Po co?** Poprawisz błędny pomiar bez utraty całej historii wycieczki.
Start: `operacje-cwiczenie-2.php`, Gejzer `[18, 25, 21, 30]`, Wodospad `[8, 9, 10]`.
Błędne jest 25 spod indeksu 1.
Przed zmianą zapisz, jakie klucze pozostaną po jego usunięciu.
Usuń tylko ten wpis w oznaczonym miejscu i uruchom plik przez localhost.
Nie numeruj listy ponownie.
**Warunek zaliczenia:** Gejzer ma klucze 0, 2, 3 i wartości 18, 21, 30, a Wodospad pozostaje bez zmian.
Dopisz jedno zdanie: co stałoby się, gdyby w `unset()` podać tylko `$statystyki["Gejzer"]`?

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Do usunięcia jednego dnia potrzebujesz zarówno nazwy wycieczki, jak i indeksu pomiaru.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

**Pełny plik `operacje-cwiczenie-2.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$statystyki = ["Gejzer" => [18, 25, 21, 30], "Wodospad" => [8, 9, 10]];
echo "Przed:\n";
print_r($statystyki);
unset($statystyki["Gejzer"][1]);
echo "Po:\n";
print_r($statystyki);
```

**Wynik:**

```text
Przed:
Array
(
    [Gejzer] => Array
        (
            [0] => 18
            [1] => 25
            [2] => 21
            [3] => 30
        )

    [Wodospad] => Array
        (
            [0] => 8
            [1] => 9
            [2] => 10
        )

)
Po:
Array
(
    [Gejzer] => Array
        (
            [0] => 18
            [2] => 21
            [3] => 30
        )

    [Wodospad] => Array
        (
            [0] => 8
            [1] => 9
            [2] => 10
        )

)
```

Zostały klucze 0, 2, 3: `unset()` ich nie przesunęło.
Podanie tylko `$statystyki["Gejzer"]` usunęłoby całą grupę Gejzer wraz z jej listą.
Wodospad nadal miałby 8, 9, 10.

</details>

### Ćwiczenie 3. Usuń po wartości

**Po co?** Usuniesz wskazany wynik także wtedy, gdy jest pierwszy, i zachowasz dane przy braku dopasowania.
Start: `operacje-cwiczenie-3.php`, lista `[18, 25, 18, 21]`, szukana wartość 18.
Plik ma już wyszukiwanie i celowo błędny warunek `if ($indeks)`.
Popraw warunek i uruchom plik przez localhost.
**Warunek zaliczenia:** znika tylko pierwsze 18 spod klucza 0, a zostają `[1] => 25`, `[2] => 18`, `[3] => 21`.
Następnie ustaw szukaną wartość na 99 i uruchom cały plik od początku.
Lista ma pozostać dokładnie `[18, 25, 18, 21]`, razem z wpisem spod indeksu 0.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Oddziel brak wyniku `false` od prawidłowego klucza 0.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

**Pełny plik `operacje-cwiczenie-3.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$lista = [18, 25, 18, 21];
$szukana = 18;
echo "Przed:\n";
print_r($lista);
$indeks = array_search($szukana, $lista, true);
if ($indeks !== false) {
    echo "Znaleziony indeks: " . $indeks . "\n";
    unset($lista[$indeks]);
} else {
    echo "Nie znaleziono wartosci.\n";
}
echo "Po probie usuniecia:\n";
print_r($lista);
```

**Wynik:**

```text
Przed:
Array
(
    [0] => 18
    [1] => 25
    [2] => 18
    [3] => 21
)
Znaleziony indeks: 0
Po probie usuniecia:
Array
(
    [1] => 25
    [2] => 18
    [3] => 21
)
```

Dla 18 wyszukiwanie zwraca 0 i usuwa tylko pierwsze dopasowanie.
Dla 99 zwraca `false`, więc blok z `unset()` się nie wykonuje.
Przy ponownym uruchomieniu dane startowe są tworzone od nowa, dlatego test braku dopasowania musi zachować także indeks 0.

</details>

Zapisz własnymi słowami, kiedy usuwasz jeden wpis, a kiedy całą grupę.
Dokumentacja: [unset](https://www.php.net/manual/en/function.unset.php), [array_values](https://www.php.net/manual/en/function.array-values.php), [array_search](https://www.php.net/manual/en/function.array-search.php).

## Przejście po rekordach: z kluczem albo bez

Do wypisania nazw i cen wystarczą rekordy.
Jeśli potrzebujesz także ID, np. do gotowego odsyłacza, pobierz osobno klucz i rekord.
**Plik `07-foreach.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$wycieczki = [
    ["nazwa" => "Gejzer", "cena" => 20],
    ["nazwa" => "Wodospad", "cena" => 30]
];
$wycieczkiPoId = [
    46 => ["nazwa" => "Gejzer", "cena" => 20],
    81 => ["nazwa" => "Wodospad", "cena" => 30]
];
foreach ($wycieczki as $rekord) {
    echo $rekord["nazwa"] . ": " . $rekord["cena"] . "\n";
}
foreach ($wycieczkiPoId as $id => $rekord) {
    echo $id . ": " . $rekord["nazwa"] . " " . $rekord["cena"] . "\n";
}
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź wynik</summary>

```text
Gejzer: 20
Wodospad: 30
46: Gejzer 20
81: Wodospad 30
```

</details>

`foreach ($wycieczki as $rekord)` przypisuje kolejną wartość do zmiennej rekord.
`foreach ($wycieczkiPoId as $id => $rekord)` przypisuje klucz do id i wartość do rekord.
To drugie użycie `=>`: w tej instrukcji rozdziela zmienne odbierające klucz i wartość.
W literalnym zapisie tablicy `46 => [...]` tworzyłeś parę danych.
W ciele pętli `$rekord["cena"]` ma jeden nawias, bo rekord został już wybrany przez foreach.

## Zero, brak klucza i null

Zero oznacza tu znaną liczbę dzieci: żadnego.
Brak pola oznacza, że informacji nie wpisano.
`null` oznacza pole z zapisaną wartością „brak wartości”; to nie jest liczba zero.
Na przykład w formularzu nieznana liczba dzieci nie powinna stać się zerem w podsumowaniu frekwencji.
**Plik `08-zero-i-brak.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$zapisy = [
    "Gejzer" => ["dzieci" => 0],
    "Wodospad" => [],
    "Most" => ["dzieci" => null]
];
foreach ($zapisy as $nazwa => $dane) {
    echo $nazwa . "\n";
    if (array_key_exists("dzieci", $dane)) { echo "klucz: jest\n"; }
    else { echo "klucz: brak\n"; }
    if (isset($dane["dzieci"])) { echo "isset: tak\n"; }
    else { echo "isset: nie\n"; }
    $wynik = $dane["dzieci"] ?? "brak danych";
    echo "odczyt: " . $wynik . "\n";
}
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź wynik</summary>

```text
Gejzer
klucz: jest
isset: tak
odczyt: 0
Wodospad
klucz: brak
isset: nie
odczyt: brak danych
Most
klucz: jest
isset: nie
odczyt: brak danych
```

</details>

W `$dane["dzieci"]` jest jeden nawias: foreach wybrał już wycieczkę i przekazał jej rekord do dane.
`array_key_exists("dzieci", $dane)` sprawdza sam klucz, także przy null.
`isset($dane["dzieci"])` jest prawdziwe dla 0, ale fałszywe przy braku klucza i przy null.
`??` wybiera wartość zastępczą przy braku klucza lub null; zachowuje 0.
Zapis `$dane["dzieci"] ?? 0` pokazałby zero również przy nieznanym wyniku i ukryłby brak informacji.

## Ręczny rekord i późniejszy wiersz z bazy

Ten ostatni przykład nadal uruchamiasz bez MariaDB.
To dobry odczyt jednej nazwanej wartości, niezależnie od późniejszego źródła danych.
**Plik `09-rekord-turysty.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$turysta = ["nick" => "Ewa", "punkty" => 23];
echo $turysta["punkty"] . "\n";
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź wynik</summary>

```text
23
```

</details>

Jeden nawias wybiera pole punkty w jednym rekordzie.
Znane Ci pythonowe dane mają tę samą treść:

```python
turysta = {"nick": "Ewa", "punkty": 23}
print(turysta["punkty"])
```

W późniejszej [lekcji odczytu bazy]({{ '/02-php-i-mariadb/01-odczyt-danych.html' | relative_url }}) źródłem rekordu będzie wynik gotowego zapytania.
Poniżej jest **fragment tej późniejszej lekcji**, wymagający już istniejącego wyniku w zmiennej wynik:

```php
$turysta = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
if ($turysta !== null && $turysta !== false) {
    echo $turysta["punkty"];
}
```

Jeżeli pobrany wiersz zawiera Ewę i 23 punkty, odczyt pola daje 23, tak jak w ręcznej tablicy.
`MYSQLI_ASSOC` wybiera nazwane klucze pól.
Jeden fetch pobiera jeden wiersz, nie cały wynik zapytania.
Połączenie, zapytanie i kolejne odczyty poznasz w podlinkowanej lekcji; nie są potrzebne do wykonania obecnych zadań.

## Typowe pomyłki

- `count()` liczy elementy wybranej tablicy, nie rozpoznaje sam, czy są to dni, pola czy rekordy.
- Klucz 46 nie oznacza czterdziestego siódmego miejsca w kolejności.
- `"Gejzer" =>,` zostawia klucz bez wartości i jest błędem składni.
- `echo $wycieczka` nie pokazuje pól całego rekordu; odczytaj konkretne pole albo obejrzyj tablicę przez `print_r()`.
- Sprawdzenie samej prawdziwości wartości pomyliłoby poprawne 0 z brakiem danych.

## Samodzielna praktyka

Pliki `zadanie-*.php` są w tej samej paczce.
Każdą próbę zaczynaj od jej własnego pliku, bez kopiowania rozwiązania poprzedniej.
W zadaniu 2 dwa pliki są celowo błędne; pozostałe starty mają poprawną składnię.

## Zadanie 1. Przewidź, co wybiera każdy nawias

Rozpoznasz drogę do pola, żeby nie pomylić pozycji rekordu z jego ID.
Zacznij od zadanie-1.php z listą Gejzer/Wodospad i rekordami pod ID 46/81.
Przed uruchomieniem zapisz dwa wyniki oraz znaczenie każdego nawiasu w obu odczytach.
Uruchom plik i porównaj dwie linie z przewidywaniem.
Zaliczenie wymaga wskazania konkretnego rekordu i jego pola, nie samej liczby.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Najpierw ustal, jakie klucze ma zewnętrzna tablica.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

**Pełny plik `zadanie-1.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$wycieczki = [
    ["nazwa" => "Gejzer", "cena" => 20],
    ["nazwa" => "Wodospad", "cena" => 30]
];
$wycieczkiPoId = [
    46 => ["nazwa" => "Gejzer", "cena" => 20],
    81 => ["nazwa" => "Wodospad", "cena" => 30]
];
echo $wycieczki[1]["cena"] . "\n";
echo $wycieczkiPoId[46]["cena"] . "\n";
```

Wyniki to 30 i 20.
[1] wybiera drugi rekord Wodospadu, a [46] rekord pod ID 46, czyli Gejzer.
Dopiero ["cena"] wybiera pole obu rekordów.

</details>

## Zadanie 2. Dwa błędy, dwie różne przyczyny

Oddzielisz zły wybór klucza od niekompletnego zapisu danych, aby naprawiać przyczynę błędu.
Masz dwa niezależne starty: zadanie-2a.php i zadanie-2b.php.
W drugim pliku Gejzer ma mieć dni 18, 25, 21; Wodospad już ma 8, 9, 10.
Pierwszy plik ma wyświetlić Gejzer z ID 46, drugi drugi dzień Gejzeru.
Nie wyciszaj ostrzeżeń i nie zastępuj nieznanych danych zerem.
Po poprawkach wyniki to Gejzer oraz 25, bez ostrzeżeń.
Do każdej poprawki dopisz przyczynę: który klucz był nieobecny albo której wartości brakowało.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Najpierw rozstrzygnij, czy program ma z czego utworzyć tablicę, czy dopiero źle ją odczytuje.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

**Pełny plik `zadanie-2a.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$wycieczkiPoId = [
    46 => ["nazwa" => "Gejzer", "cena" => 20],
    81 => ["nazwa" => "Wodospad", "cena" => 30]
];
echo $wycieczkiPoId[46]["nazwa"] . "\n";
```
**Pełny plik `zadanie-2b.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$statystyki = ["Gejzer" => [18, 25, 21], "Wodospad" => [8, 9, 10]];
echo $statystyki["Gejzer"][1] . "\n";
```

W 2a klucz 0 nie istnieje w tablicy pod ID.
W 2b za => musi stać wartość; tutaj cała lista trzech dni, nie pusty przecinek.

</details>

## Zadanie 3. Zmień jeden licznik

Wybierzesz jedną wartość w dwóch poziomach danych, żeby aktualizacja nie dotknęła innych grup.
W zadanie-3.php są Gejzer: 18 dorosłych i 2 dzieci oraz Wodospad: 25 dorosłych i 4 dzieci.
Zwiększ o 1 liczbę dzieci Gejzeru.
Nie zmieniaj wartości wpisanych w początkowej tablicy ani gotowych linii kontroli.
Wynik ma wskazać 3 dzieci Gejzeru.
Sprawdź także niezmienione 18 dorosłych Gejzeru oraz 4 dzieci Wodospadu; dorosłych Wodospadu nadal jest 25.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Odczytaj kolejno klucz wycieczki i klucz licznika.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

**Pełny plik `zadanie-3.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$statystyki = [
    "Gejzer" => ["dorosli" => 18, "dzieci" => 2],
    "Wodospad" => ["dorosli" => 25, "dzieci" => 4]
];
$statystyki["Gejzer"]["dzieci"]++;
echo "Gejzer dzieci: " . $statystyki["Gejzer"]["dzieci"] . "\n";
echo "Gejzer dorośli: " . $statystyki["Gejzer"]["dorosli"] . "\n";
echo "Wodospad dzieci: " . $statystyki["Wodospad"]["dzieci"] . "\n";
echo "Wodospad dorośli: " . $statystyki["Wodospad"]["dorosli"] . "\n";
```

Pierwszy klucz wskazuje Gejzer, drugi dzieci.
++ zwiększa tylko znalezioną liczbę; trzy pozostałe kontrole wykazują brak zmiany innych pól.

</details>

## Zadanie 4. Wybierz zapis do celu

Dobierzesz strukturę do pytania programu, zamiast umieszczać te same dane w przypadkowym układzie.
W zadanie-4.php są podane dane: Gejzer ID 46 cena 20, Wodospad ID 81 cena 30 oraz dni Gejzeru 18, 25, 21.
Zaproponuj trzy tablice: do wypisania wycieczek w kolejności Gejzer, Wodospad; do odczytu po znanym ID; do liczników kolejnych dni wycieczki.
Uzasadnij wybór i dopisz po jednym sposobie użycia każdej struktury.
Pokaż obie nazwy w kolejności, cenę rekordu o ID 46 oraz drugi dzień Gejzeru.
Zaliczenie: Gejzer, Wodospad, 20, 25 oraz uzasadnienie, gdzie potrzebujesz pozycji, a gdzie klucza.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Zacznij od pytań, na które mają odpowiadać tablice.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

**Pełny plik `zadanie-4.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$wycieczki = [
    ["nazwa" => "Gejzer", "cena" => 20],
    ["nazwa" => "Wodospad", "cena" => 30]
];
$wycieczkiPoId = [
    46 => ["nazwa" => "Gejzer", "cena" => 20],
    81 => ["nazwa" => "Wodospad", "cena" => 30]
];
$statystyki = ["Gejzer" => [18, 25, 21]];
foreach ($wycieczki as $rekord) { echo $rekord["nazwa"] . "\n"; }
echo $wycieczkiPoId[46]["cena"] . "\n";
echo $statystyki["Gejzer"][1] . "\n";
```

Lista rekordów zachowuje potrzebną kolejność do wyświetlenia.
Jawne klucze ID umożliwiają bezpośredni wybór rekordu.
Klucz Gejzer wskazujący listę przechowuje kolejność dni.
Nazwy zmiennych mogą być inne, ale sposób wyboru musi odpowiadać celowi.

</details>

## Zadanie 5. Zero jest informacją

Zachowasz prawidłowe zero bez udawania, że znasz brakujące dane frekwencji.
W zadanie-5.php Gejzer ma dzieci=0, Wodospad nie ma pola dzieci, a Most ma dzieci=null.
Napraw komunikat: wycieczka bez dzieci ma pokazać 0, a nieznana liczba osobny tekst.
Nie zmieniaj wejściowych rekordów.
Oczekujesz Gejzer: 0, Wodospad: brak danych, Most: brak danych.
Sprawdź wszystkie trzy, bo warunek oparty tylko na prawdziwości liczby zgubiłby zero.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Która z poznanych kontroli odrzuca brak i null, ale przyjmuje 0?

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

**Pełny plik `zadanie-5.php`:**

```php
<?php
header("Content-Type: text/plain; charset=UTF-8");
$zapisy = [
    "Gejzer" => ["dzieci" => 0],
    "Wodospad" => [],
    "Most" => ["dzieci" => null]
];
foreach ($zapisy as $nazwa => $dane) {
    echo $nazwa . ": ";
    if (isset($dane["dzieci"])) { echo $dane["dzieci"]; }
    else { echo "brak danych"; }
    echo "\n";
}
```

isset jest prawdziwe dla 0.
Dla braku klucza i null wybieramy komunikat; nie podstawiamy liczby, która udawałaby wynik pomiaru.

</details>

<a id="program-dwie-oferty"></a>

## Podsumowanie - dwie oferty tworzą wynik strony

Znasz już listę rekordów, pola, pętlę oraz wybór jednej wartości.
Teraz użyjesz ich razem z warunkiem z pierwszej lekcji.
Każdy rekord ma nazwę, cenę i dopłatę.
W `$wycieczka["cena"]` pętla wybrała już rekord, więc jeden nawias wskazuje jego pole.
Gotowy widok jest dostarczony; nie tworzysz HTML/CSS.
Zapisz plik `dwie-oferty.php` z paczki i otwórz `http://localhost/tablice-php/dwie-oferty.php`.

```php
<?php
$wycieczki = [
    ["nazwa" => "Gejzer", "cena" => 20, "doplata" => 0],
    ["nazwa" => "Wodospad", "cena" => 30, "doplata" => 5]
];
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik">
<?php
foreach ($wycieczki as $wycieczka) {
    $oplata = $wycieczka["cena"] + $wycieczka["doplata"];
    if ($oplata >= 30) { $opis = "wyższa opłata"; }
    else { $opis = "niższa opłata"; }
    echo "<p>" . $wycieczka["nazwa"] . ": " . $oplata . " zł, " . $opis . "</p>";
}
?>
</section>
</body></html>
```

<details markdown="1" class="lesson-hint">
<summary>Sprawdź wynik</summary>

Gejzer: 20 zł, niższa opłata
Wodospad: 35 zł, wyższa opłata

</details>

Pierwszy rekord daje 20 + 0, drugi 30 + 5.
Pętla tworzy akapit każdej oferty, a warunek wybiera opis opłaty.
Ten sam działający plik będzie punktem startowym lekcji o własnych funkcjach.

## Zastosuj w większym programie

Poniższe dwa zadania zachowują pliki b3.php i b4.php z [warsztatu ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj warsztat do `C:\xampp\htdocs\warsztat-php`, niezależnie od folderu tablice-php.
Są tutaj, ponieważ wymagają już rozumienia listy rekordów i foreach.
<a id="b3"></a>

## Zastosowanie - dane rosną, program nadal je obsługuje

Usuniesz założenie o stałej liczbie ofert, potrzebne przy późniejszym odczycie dowolnej liczby wierszy.
Zacznij od `b3.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/b3.php`.
Plik ma już trzy wpisy, w tym Most; niczego nie dopisujesz do HTML ani do tablicy.
Spraw, żeby każda oferta dostała własny wynik, bez ręcznego wypisywania nazw.
Powinny powstać trzy akapity, w tym Most: 12 zł.
Potem ustaw cenę Mostu na 0: jego wynik ma wynosić 2 zł, a pozostałe nie mogą się zmienić.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Porównaj zakres danych z tym, po czym naprawdę przechodzi program.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `b3.php`:

```php
<?php
$wycieczki = [
    ["nazwa" => "Gejzer", "cena" => 20, "doplata" => 0],
    ["nazwa" => "Wodospad", "cena" => 30, "doplata" => 5],
    ["nazwa" => "Most", "cena" => 10, "doplata" => 2]
];
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><h2>Wyniki</h2>
<?php
foreach ($wycieczki as $wycieczka) {
    $oplata = $wycieczka["cena"] + $wycieczka["doplata"];
    if ($oplata >= 30) { $opis = "wyższa opłata"; }
    else { $opis = "niższa opłata"; }
    echo "<p>" . $wycieczka["nazwa"] . ": " . $oplata . " zł, " . $opis . "</p>";
}
?>
</section><aside id="podsumowanie"><h2>Podsumowanie</h2></aside>
</body></html>
```

Pętla przechodzi po całej tablicy.
Dlatego trzeci wpis działa bez dodatkowego echo.

</details>

<a id="113-co-zrobić-jeśli-wynik-pojawia-się-dwa-razy"></a>
<a id="program-wyświetla-poprzedni-wynik"></a>

<a id="b4"></a>

## Zastosowanie - wynik w podsumowaniu

Ustalisz, co wybiera miejsce wyniku PHP, aby obliczenia nie pojawiały się w przypadkowej części gotowej strony.
Zacznij od `b4.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/b4.php`.
Obie sekcje, Wyniki i Podsumowanie, są już w pliku.
Kwoty mają pojawić się wyłącznie w Podsumowaniu; nie zmieniaj danych, obliczeń ani gotowych znaczników.
Zobacz 20 i 35 tylko w Podsumowaniu.
W sekcji Wyniki nie może zostać żaden akapit kwoty; po zmianie ceny Gejzeru na 21 podsumowanie ma się przeliczyć.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź, w którym miejscu dokumentu wykonuje się wypisywanie.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `b4.php`:

```php
<?php
$wycieczki = [
    ["nazwa" => "Gejzer", "cena" => 20, "doplata" => 0],
    ["nazwa" => "Wodospad", "cena" => 30, "doplata" => 5]
];
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><h2>Wyniki</h2>

</section><aside id="podsumowanie"><h2>Podsumowanie</h2><?php
foreach ($wycieczki as $wycieczka) {
    $oplata = $wycieczka["cena"] + $wycieczka["doplata"];
    if ($oplata >= 30) { $opis = "wyższa opłata"; }
    else { $opis = "niższa opłata"; }
    echo "<p>" . $wycieczka["nazwa"] . ": " . $oplata . " zł, " . $opis . "</p>";
}
?></aside>
</body></html>
```

Miejsce wykonania echo decyduje o położeniu wyniku.
Przeniesiono gotowy blok PHP, a obliczenie nadal korzysta z tych samych pól.

</details>

## Co zabierasz do następnej lekcji?

Zapisz własnymi słowami różnicę między `$wycieczki[1]["cena"]`, `$wycieczkiPoId[46]["cena"]` i `$statystyki["Gejzer"][1]`.
Potrafisz wskazać oba poziomy bez uruchamiania programu?
W [następnej lekcji]({{ '/01-podstawy-php/02-wlasne-funkcje.html' | relative_url }}) wydzielisz obliczenie opłaty do własnej funkcji.

Opis zachowania kluczy i kontroli obecności możesz sprawdzić w dokumentacji: [array](https://www.php.net/manual/en/language.types.array.php), [isset](https://www.php.net/manual/en/function.isset.php) i [array_key_exists](https://www.php.net/manual/en/function.array-key-exists.php).
