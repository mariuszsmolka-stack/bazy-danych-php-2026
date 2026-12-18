---
title: "Własne funkcje w PHP"
---

# Własne funkcje w PHP

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/funkcje.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\funkcje`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/funkcje/strona.php`.

Do nowego `strona.php` skopiuj swój działający program z poprzedniej lekcji.
Masz już tablicę i pętlę.
Opłata powstaje z dwóch pól, więc wydzielimy tę jedną decyzję do funkcji.
Funkcja przyjmuje argumenty i zwraca wartość przez `return`.
Nie wyświetla jej sama.
Ten sam mechanizm wróci przy cenie auta i dopłacie za kolor.

```php
function cenaCalkowita($cena, $doplata) {
    return $cena + $doplata;
}
```

Zastąp obliczenie w poprzednim programie przez `$oplata = cenaCalkowita($wycieczka["cena"], $wycieczka["doplata"]);`.
Definicję funkcji wstaw przed danymi.
Pętla nadal wybiera miejsce prezentacji.

<details markdown="1" class="lesson-solution">
<summary>Pełny strona.php</summary>

```php
<?php
function cenaCalkowita($cena, $doplata) {
    return $cena + $doplata;
}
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
    $oplata = cenaCalkowita($wycieczka["cena"], $wycieczka["doplata"]);
    if ($oplata >= 30) { $opis = "wyższa opłata"; }
    else { $opis = "niższa opłata"; }
    echo "<p>" . $wycieczka["nazwa"] . ": " . $oplata . " zł, " . $opis . "</p>";
}
?>
</section>
</body></html>
```

</details>

**Typowy błąd:** `echo` w funkcji zamiast `return`.
Wtedy tekst pojawia się przy wywołaniu, a zmienna nie dostaje oczekiwanej kwoty.
Testuj funkcję na liczbach bez bazy; później podmień tylko źródło argumentów.

<a id="jeden-przepis-dwa-wywołania"></a>
<a id="return-i-echo-robią-inne-rzeczy"></a>
<a id="kiedy-wydzielić-funkcję"></a>
<a id="ćwiczenie-1-droga-wyniku"></a>
<a id="ćwiczenie-2-jedna-reguła-dla-dwóch-etykiet"></a>
<a id="zadanie-czy-grupa-się-zmieści"></a>

## Ćwiczenie. Funkcja z zerową dopłatą

Wejście: `70000` i `0`.
Wywołaj funkcję w sekcji wynikowej.
Zaliczenie: 70000, a nie pusty wynik ani błąd.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Zero jest pełnoprawnym argumentem.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

W sekcji wstaw `<?= cenaCalkowita(70000, 0) ?>`.
Otrzymasz 70000; funkcja nie wymaga dodatniej dopłaty.

</details>

## Ćwiczenie. Napraw utracony wynik

Wejście: ktoś zamienił `return $cena + $doplata;` na `echo $cena + $doplata;`.
Przywróć możliwość zapisania wyniku do zmiennej.
Zaliczenie: dla 72000 i 1000 zmienna zawiera 73000, a nic nie wypisuje się przed sekcją.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Oddziel liczenie od wyświetlenia.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Przywróć `return $cena + $doplata;`.
Wykonaj `$oplata = cenaCalkowita(72000, 1000);`, a dopiero w sekcji `echo $oplata;`.
Wynik 73000 jest w jednym miejscu.

</details>

## Ćwiczenie. Własna decyzja zamiast skopiowanych warunków

Wejście: punkty 19, 20, 21.
Napisz funkcję `maProg($punkty)`, zwracającą informację, czy osiągnięto co najmniej 20.
Zaliczenie: trzy testy dają odpowiednio nie, tak, tak.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Funkcja może zwrócić wynik porównania.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Funkcja zwraca wartość logiczną, nie gotowy akapit.
Dla 19 otrzymasz `false`, dla 20 i 21 `true`.
Zapis `warunek ? "tak" : "nie"` wybiera pierwszy napis, gdy warunek jest prawdziwy, a drugi w przeciwnym razie.
To skrót znanego wyboru if/else.
```php
<?php
function maProg($punkty) { return $punkty >= 20; }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><?php foreach ([19,20,21] as $punkty) { echo "<p>" . $punkty . ": " . (maProg($punkty) ? "tak" : "nie") . "</p>"; } ?></section>
</body></html>
```

</details>
