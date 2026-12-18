---
title: "Pierwszy skrypt PHP"
---

<a id="podstawy-php-i-pierwsze-tablice"></a>

# Pierwszy skrypt PHP

<a id="1-php-a-python---co-już-potrafimy"></a>
<a id="32-rozszerzenie-php"></a>
<a id="33-wskazanie-pliku-phpexe-w-vs-code"></a>
<a id="6-tablice-indeksowane"></a>
<a id="8-komentarze-w-php"></a>
<a id="9-tablice-asocjacyjne"></a>
<a id="91-tablica-w-php"></a>
<a id="lekcja-1---podstawy-php-i-pierwsze-tablice"></a>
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
<a id="ćwiczenie-wynik-w-wyznaczonym-miejscu"></a>
<a id="ćwiczenie-granica-warunku"></a>
<a id="ćwiczenie-każdy-wpis-ma-swój-wynik"></a>
<a id="113-co-zrobić-jeśli-wynik-pojawia-się-dwa-razy"></a>
<a id="program-wyświetla-poprzedni-wynik"></a>

Strona jednej wycieczki ma pokazać nazwę i opłatę.
Najpierw uruchomisz PHP i sprawdzisz wynik w przeglądarce.
Nie potrzebujesz bazy ani formularza.

<a id="pliki-do-samodzielnej-pracy"></a>

## Uruchom przez serwer

Włącz Apache w XAMPP.
[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/pierwszy-skrypt.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\pierwszy-skrypt` i otwórz `http://localhost/pierwszy-skrypt/strona.php`.
Otwieranie pliku przez `file:///` omija uruchomienie PHP przez serwer.
GitHub Pages pokazuje lekcję; program wykonujesz na swoim localhost.

<a id="jeden-wynik-w-gotowym-miejscu"></a>
<a id="zastosowanie---wynik-w-podsumowaniu"></a>

## Jedna oferta i jej wynik

Zastąp `strona.php` poniższym kompletnym przykładem.
Układ strony jest gotowy.

```php
<?php
$nazwa = "Gejzer";
$cena = 20;
$doplata = 0;
$oplata = $cena + $doplata;
if ($oplata >= 30) { $opis = "wyższa opłata"; }
else { $opis = "niższa opłata"; }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><title>Pierwszy skrypt PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Pierwszy skrypt PHP</h1><section id="wynik">
<p><?= $nazwa ?>: <?= $oplata ?> zł, <?= $opis ?></p>
</section></body></html>
```

`$nazwa`, `$cena` i `$doplata` są pojedynczymi zmiennymi.
`=` zapisuje wartość, a średnik kończy instrukcję.
`+` dodaje liczby.
`if` sprawdza warunek w nawiasach; `else` obejmuje drugi przypadek.
Próg `>= 30` obejmuje także dokładnie 30.
`<?= ... ?>` wypisuje wartość w gotowym miejscu strony, tak jak `echo`.
Zobaczysz `Gejzer: 20 zł, niższa opłata`.
W „Wyświetl źródło strony” sprawdź wynikowy akapit: instrukcje PHP wykonał serwer.

**Typowe błędy:** otwieranie pliku z dysku zamiast localhost, brak `$` lub średnika oraz zapomnienie zapisu pliku przed odświeżeniem.

## Pierwsza próba - kod czy wynik?

Odróżnisz odpowiedź serwera od pliku programu, aby sprawdzać działanie we właściwym miejscu.
Użyj działającego `strona.php` z jedną ofertą powyżej, bez zmieniania danych.
Przed otwarciem przewidź różnicę między localhost a otwarciem pliku z dysku.
Zaliczenie: przez localhost widzisz jedną ofertę za 20 zł, a źródło odpowiedzi nie zawiera kodu między `<?php` i `?>`.
Wyjaśnij, gdzie wykonano dodawanie.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź adres otwartej strony, zanim zmienisz instrukcje.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod jest w pokazie powyżej.
Przez localhost serwer oblicza 20 + 0 i wysyła gotowy akapit.
Przy file:/// serwer PHP nie bierze udziału.
Sam plik na dysku nie jest odpowiedzią aplikacji.

</details>

## Granica ma znaczenie

Sprawdzisz obie strony warunku, żeby komunikat nie mylił się przy opłacie równej progowi.
W kopii `strona.php` ustaw cenę 30 i dopłatę 0.
Zapisz przewidywany opis, uruchom program, a następnie sprawdź cenę 29.
Zaliczenie: 30 daje wyższą opłatę, 29 niższą; nazwa i miejsce wyniku nie zmieniają się.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Odczytaj znak porównania, nie tylko liczbę progu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

W kompletnym programie zmieniasz tylko `$cena = 30;`, a w drugiej próbie `$cena = 29;`.
Warunek `$oplata >= 30` jest prawdziwy przy równości i fałszywy dla 29.
Nie zmieniaj go na samo `>`, bo zgubiłby przypadek 30.

</details>

<a id="dane-rosną-program-nadal-je-obsługuje"></a>

## Dalej: tablice i większy program

Jedna zmienna wystarczała na jedną cenę.
Przy kilku ofertach potrzebujesz uporządkować dane.
Przejdź do [lekcji „Tablice w PHP: listy, klucze i rekordy”]({{ '/01-podstawy-php/01a-tablice.html' | relative_url }}).
Tam najpierw poznasz prostą listę i jeden rekord, a dopiero później cały program z dwiema ofertami.

## Dawne ćwiczenia z wieloma ofertami

Ćwiczenie o trzeciej ofercie oraz przeniesieniu kwot do podsumowania są teraz na końcu lekcji o tablicach.
Pliki `b3.php` i `b4.php` z warsztatu zachowały swoje nazwy.
Otwórz [dane rosną]({{ '/01-podstawy-php/01a-tablice.html#b3' | relative_url }}) albo [wynik w podsumowaniu]({{ '/01-podstawy-php/01a-tablice.html#b4' | relative_url }}).
