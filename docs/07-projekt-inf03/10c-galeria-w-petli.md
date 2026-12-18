---
title: "Galeria zdjęć z pętli"
---

<a id="lekcja-10c---galeria-zdjęć-z-pętli"></a>

# Galeria zdjęć z pętli

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/galeria.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\galeria`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/galeria/islandia.php`.
[Pobierz zdjęcia z oryginalnego archiwum](https://arkusze.pl/zawodowy/inf03-2026-czerwiec-egzamin-zawodowy-praktyczny-zalaczniki.zip).
Skopiuj wszystkie dziewięć plików JPG z rozpakowanego folderu obok programu.
Zachowaj wielkość liter, np. `Strokkur.jpg`, ale `hekla.jpg`.
Nie modyfikuj importu ani nazw w bazie.

Użyj gotowego polecenia, które zwraca dziewięć rekordów.
Nie zmieniasz obrazów ani stylu; powtarzasz znane wstawienie pól dla kolejnych wierszy.

```sql
SELECT idObiekt, nazwa, plik FROM obiekty WHERE panstwo='Islandia' ORDER BY idObiekt
```

```php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo '<img class="miniatury" src="' . h($rekord["plik"]) . '" alt="' . h($rekord["nazwa"]) . '" title="' . h($rekord["nazwa"]) . '">';
}
```

<details markdown="1" class="lesson-solution">
<summary>Kompletny islandia.php</summary>

```php
<?php
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "Islandia");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
$wynik = mysqli_query($polaczenie, "SELECT idObiekt, nazwa, plik FROM obiekty WHERE panstwo='Islandia' ORDER BY idObiekt");
if ($wynik === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="galeria"><?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo '<img class="miniatury" src="' . h($rekord["plik"]) . '" alt="' . h($rekord["nazwa"]) . '" title="' . h($rekord["nazwa"]) . '">';
}
mysqli_close($polaczenie);
?></section>
</body></html>
```

</details>

Pierwszy obieg używa pliku Strokkur.jpg, następny Skogafoss.jpg.
W gotowym `#galeria` ma powstać dziewięć obrazów.
**Typowy błąd:** wpisanie stałego `Strokkur.jpg` zamiast odczytu `plik` w pętli.

<a id="zobacz-dane-w-phpmyadmin"></a>
<a id="umieść-zdjęcia-obok-programu"></a>
<a id="zmień-dwa-miejsca-w-islandiaphp"></a>
<a id="sprawdź-wynik"></a>
<a id="spróbuj-sam"></a>
<a id="ćwiczenie-1---policz-obrazy"></a>
<a id="ćwiczenie-2---dziewięć-obrazów-ten-sam-plik"></a>
<a id="ćwiczenie-3---odwrotna-kolejność-dodatkowe"></a>
<a id="ćwiczenie-2---tylko-wodospady"></a>


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

<a id="ćwiczenie-dziewięć-kopii-jednego-zdjęcia"></a>

## Pierwsza próba - nazwy różne, zdjęcia te same

Znajdziesz stałą wartość ukrytą w pętli, aby każdy obraz odpowiadał swojemu rekordowi.
Zacznij od `g1.php` z paczki warsztatu, na kopii `Islandia`.
Otwórz `http://localhost/warsztat-php/g1.php`.
Plik generuje dziewięć elementów img, lecz każdy pokazuje Strokkur.
Przywróć powiązanie pliku z bieżącym rekordem, bez zmian SQL i bez ręcznego wpisywania dziewięciu nazw.
Sprawdź dziewięć różnych src oraz pary Strokkur/Strokkur.jpg i Hekla/hekla.jpg.
Poprawne alt przy dziewięciu kopiach tego samego zdjęcia nie wystarcza.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Porównaj źródło obrazu z wartościami, które zmieniają się w kolejnych obiegach.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `g1.php`:

```php
<?php
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "Islandia");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
$wynik = mysqli_query($polaczenie, "SELECT idObiekt, nazwa, plik FROM obiekty WHERE panstwo='Islandia' ORDER BY idObiekt");
if ($wynik === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="galeria"><?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo '<img class="miniatury" src="' . h($rekord["plik"]) . '" alt="' . h($rekord["nazwa"]) . '" title="' . h($rekord["nazwa"]) . '">';
}
mysqli_close($polaczenie);
?></section>
</body></html>
```

Wartość plik jest odczytywana z bieżącego rekordu.
Stały napis nie zmieniał się razem z nazwą obiektu.

</details>

W drugim wariancie gotowy odczyt zapisuje komplet wierszy przez `mysqli_fetch_all(..., MYSQLI_ASSOC)`.
Otrzymana tablica może być użyta w kilku częściach strony.
Indeks 0 oznacza pierwszy wpis, a foreach przechodzi po jej elementach.

<a id="ćwiczenie-licznik-nie-może-zużyć-galerii"></a>

## Zastosowanie - wyróżnienie nie może zużyć galerii

Użyjesz tych samych danych w wyróżnieniu i galerii, bez gubienia pierwszego obiektu.
Zacznij od `g2.php` z paczki warsztatu, na kopii `Islandia`.
Otwórz `http://localhost/warsztat-php/g2.php`.
Plik ma już aside polecany i miejsce na wszystkie obrazy.
Dane z gotowego odczytu są w tablicy rekordy; wyróżnienie wybiera pierwszy wpis.
Spraw, by galeria wciąż obejmowała komplet, bez drugiego zapytania.
Aside pokazuje Strokkur, galeria ma dziewięć obrazów, w tym Strokkur.
Pierwszy obraz nie może znikać dlatego, że był już użyty w aside.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Odczyt wyniku i przejście po gotowej tablicy to różne operacje.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `g2.php`:

```php
<?php
mysqli_report(MYSQLI_REPORT_OFF);
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "Islandia");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie,"utf8mb4")) { mysqli_close($polaczenie); exit("Błąd kodowania."); }
function h($tekst) { return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8'); }
$wynik = mysqli_query($polaczenie, "SELECT idObiekt,nazwa,plik FROM obiekty WHERE panstwo='Islandia' ORDER BY idObiekt");
if ($wynik === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$rekordy = mysqli_fetch_all($wynik, MYSQLI_ASSOC);
mysqli_close($polaczenie);
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head><body>
<aside id="polecany"><?php $pierwszy = $rekordy[0]; echo h($pierwszy["nazwa"]); ?></aside><section id="galeria"><?php
foreach ($rekordy as $rekord) { echo '<img src="' . h($rekord["plik"]) . '" alt="' . h($rekord["nazwa"]) . '">'; }
?></section>
</body></html>
```

fetch_all zapisuje wiersze jako tablicę.
Odczyt jej pierwszego elementu nie usuwa go z późniejszego foreach; przesuwanie tablicy przez array_shift usuwało wyróżniony wpis.

</details>
