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

## Ćwiczenie. Brak pola a pusta wartość

Wejście: kolejno brak parametrów, `?jezyk=`, `?jezyk=en`, `?jezyk[]=pl`.
Przewidź wynik przed otwarciem adresów.
Zaliczenie: rozróżniasz domyślną wartość od błędnej przesłanej wartości.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

`??` nie zamienia pustego napisu na pl.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Bez parametru otrzymasz `pl`.
Dla pustej wartości i tablicy komunikat `Nieznany język.`.
Dla `en` otrzymasz `en`; wartość należy do dozwolonego zestawu.

</details>
