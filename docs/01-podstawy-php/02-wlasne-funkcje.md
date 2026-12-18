---
title: Własne funkcje w PHP
---

# Własne funkcje w PHP

Masz przygotować krótki opis dwóch turystów. Format ma być zawsze taki sam: nazwa, dwukropek, liczba punktów. Możesz napisać dwa podobne wyrażenia. Za tydzień, gdy pojawi się trzeci turysta albo zmieni się format opisu, znów będziesz poprawiać kilka miejsc. Lepiej zapisać zasadę raz i podawać funkcji tylko te dane, które się zmieniają.

## 1. Od powtarzania do funkcji

Bez własnej funkcji wygląda to tak:

```php
<?php
echo "Mewa" . ": " . 12 . " pkt" . PHP_EOL;
echo "Foka" . ": " . 7 . " pkt" . PHP_EOL;
```

Zapisz następny przykład jako `funkcje.php`. Uruchom go w terminalu poleceniem `php funkcje.php`, tak jak w pierwszej lekcji. Nie potrzebujesz Apache ani bazy danych.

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

Wynik:

```text
Mewa: 12 pkt
Foka: 7 pkt
```

## 2. Jak PHP wykonuje ten kod?

| Fragment | Co się dzieje |
| --- | --- |
| `function opiszTuryste($nick, $punkty)` | Definiujesz funkcję i jej dwa **parametry**, czyli nazwy danych potrzebnych do pracy. Sam zapis definicji niczego nie wypisuje. |
| `opiszTuryste("Mewa", 12)` | Wywołujesz funkcję. Podane **argumenty** trafiają do parametrów w tej kolejności: `$nick` dostaje `"Mewa"`, a `$punkty` dostają `12`. |
| `return $opis;` | Funkcja kończy pracę i oddaje tekst do miejsca wywołania. Tekst trafia do `$pierwszy`. |
| `echo $pierwszy . PHP_EOL;` | Dopiero tu program wypisuje tekst. Wywołanie dla Foki przebiega tak samo, ale z innymi danymi. |

`$opis` jest zmienną lokalną. Możesz jej użyć w funkcji, ale nie odczytujesz jej na zewnątrz przez `echo $opis;`. Na zewnątrz masz wartość zwróconą przez `return`. Podobnie dane z zewnątrz najlepiej przekazać funkcji przez parametry.

## 3. Dwa częste błędy

- **`echo` zamiast `return` w funkcji obliczającej wynik.** Tekst się pojawia, ale nie można go pobrać z wywołania tak, jak zaplanowano. Funkcja bez `return` z wartością zwraca `null`. Poprawka: zwróć wartość i wypisz ją w miejscu, w którym jest potrzebna.
- **Odwrócona kolejność argumentów.** `opiszTuryste(12, "Mewa")` w tym przykładzie nie musi zgłosić błędu, ale da niepoprawne `12: Mewa pkt`. Sprawdź kolejność parametrów w nagłówku.

## Ćwiczenie 1. Wynik, którego jeszcze nie widać

Przewidź, co pojawi się w konsoli po wykonaniu kodu. Wskaż wartość `$liczba` po wywołaniu.

```php
<?php
function podwoj($n)
{
    return $n * 2;
}

$liczba = podwoj(6);
echo $liczba + 1;
```

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Oddziel obliczenie wykonane w funkcji od działania wykonywanego po jej zakończeniu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

`podwoj(6)` zwraca `12`. Tę wartość dostaje `$liczba`. Instrukcja `echo` wypisuje `13`. Funkcja nie wypisuje osobno liczby `12`.

</details>

## Ćwiczenie 2. Dwie różne etykiety, jedno źródło reguł

Funkcja `etykietaSali($numer, $pietro)` ma **zwracać** tekst. Dla `"205", 2` wynik ma brzmieć `Sala 205, piętro 2`, a dla `"32A", 0` ma brzmieć `Sala 32A, parter`. Wypisz oba wyniki poza funkcją.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Najpierw rozstrzygnij, co oznacza piętro zero. Nazwę sali buduj tak samo w obu wariantach.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

```php
<?php
function etykietaSali($numer, $pietro)
{
    if ($pietro === 0) {
        return "Sala " . $numer . ", parter";
    }

    return "Sala " . $numer . ", piętro " . $pietro;
}

echo etykietaSali("205", 2) . PHP_EOL;
echo etykietaSali("32A", 0) . PHP_EOL;
```

Pierwsze `return` działa tylko na parterze i kończy pracę funkcji. Dla innych pięter wykonuje się drugi `return`.

</details>

## Zadanie. Czy klasa mieści się w sali?

Napisz funkcję zwracającą `true`, jeżeli liczba uczniów nie przekracza liczby miejsc. Przekaż jej dwa argumenty. Użyj wyniku w `if` i wypisz komunikat poza funkcją. Sprawdź przypadki: `28 uczniów i 28 miejsc` oraz `29 uczniów i 28 miejsc`.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Porównanie liczb samo daje wartość logiczną, którą można zwrócić bez pisania dwóch osobnych `return`.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

```php
<?php
function miesciSie($uczniowie, $miejsca)
{
    return $uczniowie <= $miejsca;
}

foreach ([28, 29] as $liczba) {
    if (miesciSie($liczba, 28)) {
        echo $liczba . " osób: klasa się mieści." . PHP_EOL;
    } else {
        echo $liczba . " osób: brakuje miejsc." . PHP_EOL;
    }
}
```

Przy równej liczbie osób i miejsc wynik jest prawdziwy. Dlatego operator `<` byłby tu błędem.

</details>
