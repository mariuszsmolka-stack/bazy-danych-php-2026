---
title: "Podstawy GET"
---

<a id="lekcja-9a---php-i-get-informacje-w-adresie"></a>

# Podstawy GET

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/get.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\get`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/get/strona.php`.

Link może przekazać małą informację w adresie.
Otwórz stronę bez parametru, potem dopisz `?jezyk=en`.
`$_GET` to tablica nazw i wartości pochodzących z adresu żądania.
Znak `??` ustawia wartość domyślną, gdy pola nie ma.
Wartość w adresie można ręcznie zmienić, dlatego wybór ograniczamy do dwóch napisów.

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
$jezyk = $_GET["jezyk"] ?? "pl";
if (!is_string($jezyk) || !in_array($jezyk, ["pl", "en"], true)) { exit("Nieznany język."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><?php echo "Wybrany język: " . h($jezyk); ?></section>
</body></html>
```

`is_string()` odrzuca m.in. przesłaną tablicę.
`in_array(..., true)` sprawdza dokładnie dozwolone wartości wraz z typem.
**Typowy błąd:** mylenie nazwy klucza `jezyk` z wartością `en`.

<a id="1-odczytaj-adres"></a>
<a id="2-odczytaj-wartość-w-php"></a>
<a id="3-sprawdź-czy-parametr-istnieje"></a>
<a id="4-uruchom-cały-program"></a>
<a id="5-ćwiczenia"></a>
<a id="ćwiczenie-1---zmień-wartość-parametru"></a>
<a id="ćwiczenie-2---zmień-nazwę-parametru"></a>
<a id="6-zapamiętaj"></a>


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

<a id="ćwiczenie-brak-pola-a-pusta-wartość"></a>

## Pierwsza próba - brak pola nie oznacza pustego pola

Oddzielisz wartość domyślną od przesłanego błędu, żeby strona nie akceptowała dowolnego parametru.
Zacznij od `q1.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/q1.php`.
Przewidź wynik czterech wejść do gotowego programu, zanim je otworzysz.
Uzasadnij, w którym przypadku użyta jest wartość domyślna.
Bez parametru: pl; przy ?jezyk=en: en.
Dla ?jezyk= i ?jezyk[]=pl: Nieznany język.
Wyjaśnij, dlaczego pusty napis nie otrzymuje automatycznie wartości pl.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Oddziel brak klucza od istniejącego klucza z błędną wartością.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `q1.php`:

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
$jezyk = $_GET["jezyk"] ?? "pl";
if (!is_string($jezyk) || !in_array($jezyk, ["pl", "en"], true)) { exit("Nieznany język."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><?php echo "Wybrany język: " . h($jezyk); ?></section>
</body></html>
```

Operator ?? reaguje na brak pola, nie na pusty napis.
Lista dozwolonych wartości odrzuca puste wejście i tablicę.

</details>

Po pierwszej próbie przejdź do [karty rekordu]({{ '/05-php-i-html/02b-get-rekord-z-bazy.html' | relative_url }}).
Zastosujesz kontrolę adresu w innym przypadku: poprawna liczba może przejść walidację, a mimo to nie wskazywać obiektu.
