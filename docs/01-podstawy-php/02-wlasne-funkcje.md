---
title: "Własne funkcje w PHP"
---

# Własne funkcje w PHP

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/funkcje.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\funkcje`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/funkcje/strona.php`.

Do nowego `strona.php` skopiuj `dwie-oferty.php` z [podsumowania lekcji o tablicach]({{ '/01-podstawy-php/01a-tablice.html#program-dwie-oferty' | relative_url }}).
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


<a id="ćwiczenie-napraw-utracony-wynik"></a>

## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Pierwsza próba - jedna funkcja, dwa wyniki

Oddzielisz dwa wywołania funkcji, aby wynik jednej oferty nie trafiał do następnej.
Zacznij od `f1.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/f1.php`.
W pliku są dwie gotowe pary argumentów i gotowe miejsca na wynik.
Obie kwoty mają pochodzić z tej samej funkcji, ale z danych własnej oferty.
Dla par 70000/0 i 72000/1000 oczekujesz 70000 i 73000.
Zmień tylko drugą dopłatę na 2000: pierwszy wynik zostaje 70000, drugi rośnie do 74000.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź, jaką wartość przypisano drugiej zmiennej.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `f1.php`:

```php
<?php
function cenaCalkowita($cena,$doplata) { return $cena + $doplata; }
$pierwsza = cenaCalkowita(70000,0);
$druga = cenaCalkowita(72000,1000);
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head><body>
<section id="wynik"><?php echo "Pierwsza: " . $pierwsza . ", druga: " . $druga; ?></section>
</body></html>
```

Dwa wywołania korzystają z dwóch par argumentów.
Przypisanie drugiej kwocie pierwszego wyniku nie liczyłoby drugiej oferty.

</details>

<a id="ćwiczenie-własna-decyzja-zamiast-skopiowanych-warunków"></a>

## Zwrot wartości zamiast napisu na ekranie

Naprawisz funkcję tak, żeby jej wynik nadawał się do dalszego obliczenia, a nie tylko do obejrzenia.
Zacznij od `f2.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/f2.php`.
Funkcja już wypisuje poprawną sumę, ale rabat ma zostać odjęty od zwróconej wartości.
Spraw, aby wynik po rabacie pojawił się tylko w sekcji wynik; nie wpisuj kwoty na stałe.
Dla 72000, dopłaty 1000 i rabatu 500 wynik to 72500.
Dla dopłaty 0 wynik to 71500; przed sekcją nie może pojawiać się osobna suma.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Zajrzyj do wartości zmiennej otrzymującej wynik wywołania.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `f2.php`:

```php
<?php
function cenaCalkowita($cena,$doplata) { return $cena + $doplata; }
$kwota = cenaCalkowita(72000,1000);
$doZaplaty = $kwota - 500;
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head><body>
<section id="wynik"><?php echo "Do zapłaty: " . $doZaplaty . " zł"; ?></section>
</body></html>
```

return przekazuje sumę do zmiennej, a dopiero widok ją wyświetla.
echo w funkcji wypisywało tekst i nie dostarczało kwoty do odejmowania rabatu.

</details>

<a id="ćwiczenie-funkcja-z-zerową-dopłatą"></a>

## Zastosowanie - funkcja podejmuje decyzję

Wydzielisz decyzję logiczną, żeby tę samą granicę dało się sprawdzić bez formularza i bazy.
Zacznij od `f3.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/f3.php`.
Gotowa pętla sprawdza punkty 19, 20 i 21.
Uzupełnij funkcję maProg, która rozstrzyga osiągnięcie co najmniej 20 punktów; widoku nie zmieniaj.
Otrzymasz kolejno nie, tak, tak.
Dodaj do danych testowych 0: wynik nie, bez dodatkowego warunku przy wyświetlaniu.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Funkcja ma zwracać odpowiedź logiczną, nie gotowy akapit.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `f3.php`:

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

Porównanie zwraca true albo false.
Jedna reguła odpowiada za wszystkie przypadki, także równość z progiem.

</details>
