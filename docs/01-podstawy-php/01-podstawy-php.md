---
title: "Podstawy PHP i pierwsze tablice"
---

<a id="1-php-a-python---co-już-potrafimy"></a>
<a id="32-rozszerzenie-php"></a>
<a id="33-wskazanie-pliku-phpexe-w-vs-code"></a>
<a id="6-tablice-indeksowane"></a>
<a id="8-komentarze-w-php"></a>
<a id="9-tablice-asocjacyjne"></a>
<a id="91-tablica-w-php"></a>
<a id="lekcja-1---podstawy-php-i-pierwsze-tablice"></a>

# Podstawy PHP i pierwsze tablice

Strona wycieczki ma wypisać nazwę i opłatę z gotowych danych.
Najpierw uruchomisz PHP, bez bazy i formularzy.
Znasz już proste działania i warunki z wcześniejszego programowania.

<a id="2-katalog-projektu-i-pierwszy-plik"></a>
<a id="ćwiczenie-1"></a>
<a id="3-konfiguracja-visual-studio-code"></a>
<a id="31-otwarcie-projektu"></a>
<a id="34-uruchomienie-programu-w-terminalu"></a>
<a id="35-uruchamianie-przez-przeglądarkę"></a>
<a id="4-zmienne-tekst-i-warunki"></a>
<a id="41-zmienne---porównanie-z-pythonem"></a>
<a id="42-łączenie-tekstów"></a>
<a id="43-instrukcja-if"></a>
<a id="5-pętla-for"></a>
<a id="jak-czytać-instrukcję-for"></a>
<a id="ćwiczenie-2---liczby-podzielne-przez-3"></a>
<a id="ile-elementów-znajduje-się-w-tablicy"></a>
<a id="7-pętla-foreach"></a>
<a id="ćwiczenie-3---suma-i-średnia-ocen"></a>
<a id="komentarz-jednoliniowy"></a>
<a id="komentarz-wieloliniowy"></a>
<a id="92-zmiana-wartości-istniejącego-klucza"></a>
<a id="93-dodawanie-nowego-elementu"></a>
<a id="94-usuwanie-elementu"></a>
<a id="ćwiczenie-4---turysta"></a>
<a id="10-echo-print_r-i-var_dump"></a>
<a id="101-echo---pojedyncza-wartość"></a>
<a id="102-print_r---zawartość-całej-tablicy"></a>
<a id="103-var_dump---wartości-i-typy-danych"></a>
<a id="ćwiczenie-5---porównanie-wyników"></a>
<a id="11-array_slice---pobieranie-fragmentu-tablicy"></a>
<a id="111-przykład-z-tablicą-asocjacyjną"></a>
<a id="112-czy-array_slice-zmienia-oryginalną-tablicę"></a>
<a id="czy-trzeba-dobrze-znać-array_slice"></a>
<a id="ćwiczenie-6---fragment-tablicy"></a>
<a id="12-typowe-błędy-początkujących"></a>
<a id="brak-średnika"></a>
<a id="brak-znaku--przed-nazwą-zmiennej"></a>
<a id="próba-wyświetlenia-całej-tablicy-przez-echo"></a>
<a id="odczytanie-usuniętego-klucza"></a>
<a id="13-podsumowanie-lekcji"></a>
<a id="najważniejsze-polecenia-i-konstrukcje"></a>
<a id="14-co-będzie-dalej"></a>

<a id="ćwiczenie-co-rzeczywiście-otrzymuje-przeglądarka"></a>

## Uruchom przez serwer

Włącz Apache w XAMPP.
[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/pierwszy-skrypt.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\pierwszy-skrypt`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/pierwszy-skrypt/strona.php`.

Otwarcie pliku przez `file:///C:/...` omija PHP.
Żądanie na `localhost` trafia do Apache, który uruchamia PHP i odsyła wynik.
W „Wyświetl źródło strony” zobaczysz wynikowe znaczniki, nie kod pomiędzy `<?php` a `?>`.
Na GitHub Pages czytasz lekcję, a program uruchamiasz lokalnie.

<a id="ćwiczenie-wynik-w-wyznaczonym-miejscu"></a>

## Jeden wynik w gotowym miejscu

Zastąp `strona.php` poniższym kompletnym przykładem.
Szkielet jest dostarczony; interesuje nas wpisanie wartości do sekcji `wynik`.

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

Zmienna zaczyna się od `$`.
`=` zapisuje wartość, a `.` łączy napisy.
Tablica asocjacyjna ma nazwane pola, np. `cena`, zamiast samych pozycji.
Zewnętrzna tablica przechowuje dwie wycieczki.
`foreach` podstawia kolejną z nich do `$wycieczka`.
`if` wybiera jeden komunikat.
`echo` wpisuje tekst dokładnie tam, gdzie jest wykonywane.
PHP nie przenosi wyniku automatycznie pod nagłówek czy formularz.
Zapisz w notatce drogę ceny jednej wycieczki od pola tablicy do akapitu.

**Typowe błędy:** otwieranie pliku z dysku, brak średnika, pomylenie `=` z porównaniem oraz wypisywanie przed początkiem właściwej sekcji.


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Pierwsza próba - kod czy wynik?

Odróżnisz plik programu od odpowiedzi serwera, żeby nie szukać błędu PHP w przeglądarce, która go nie uruchomiła.
Zacznij od `b1.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/b1.php`.
Przed otwarciem przewidź, co dostaniesz przez localhost, a co przy otwarciu tego samego pliku z dysku.
Wyjaśnij, gdzie wykonano obliczenie.
W odpowiedzi localhost znajdź kwoty 20 i 35 oraz sprawdź źródło: nie ma instrukcji PHP.
Otwarcie pliku z dysku nie jest testem działania PHP.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź początek adresu, zanim zmienisz instrukcje.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `b1.php`:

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

Obliczenie nastąpiło na serwerze.
Przeglądarka otrzymała gotowe akapity z 20 i 35; nie ma w niej definicji tablicy ani pętli.

</details>

<a id="ćwiczenie-granica-warunku"></a>
<a id="ćwiczenie-każdy-wpis-ma-swój-wynik"></a>

## Granica ma znaczenie

Sprawdzisz obie strony granicy warunku, żeby komunikat nie mylił się dla kwoty równej progowi.
Zacznij od `b2.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/b2.php`.
Dla opłaty co najmniej 30 zł komunikat ma brzmieć „wyższa opłata”.
Napraw regułę, nie kwoty w danych.
Pierwsza oferta kosztuje 30: oczekujesz wyższej opłaty.
Zmień jej cenę na 29, przy dopłacie 0: teraz niższa opłata.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź wartość dokładnie na granicy, nie tylko powyżej niej.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `b2.php`:

```php
<?php
$wycieczki = [
    ["nazwa" => "Gejzer", "cena" => 30, "doplata" => 0],
    ["nazwa" => "Wodospad", "cena" => 30, "doplata" => 5]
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

Warunek obejmuje równość: 30 jest przyjęte, 29 nie.
Zmiana danych na stały oczekiwany wynik ukryłaby błąd.

</details>

## Dane rosną, program nadal je obsługuje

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
Dlatego trzeci wpis działa bez dodatkowego echo; cudzysłowy w poniższym kodzie są zwykłymi znakami PHP.

</details>

<a id="113-co-zrobić-jeśli-wynik-pojawia-się-dwa-razy"></a>
<a id="program-wyświetla-poprzedni-wynik"></a>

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
