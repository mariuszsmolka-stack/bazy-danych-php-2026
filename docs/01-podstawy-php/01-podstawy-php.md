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

## Ćwiczenie. Co rzeczywiście otrzymuje przeglądarka?

Wejście: kompletny przykład i dwa adresy: `file:///.../strona.php` oraz `http://localhost/pierwszy-skrypt/strona.php`.
Przewidź, który wykona PHP, a potem sprawdź źródło odpowiedzi.
Zaliczenie: wskaż dwa akapity i wyjaśnij brak kodu PHP w odpowiedzi serwera.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Porównaj sposób otwarcia, zanim zmienisz kod.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Tylko żądanie przez localhost uruchamia PHP.
Źródło odpowiedzi zawiera `Gejzer: 20 zł, niższa opłata` oraz `Wodospad: 35 zł, wyższa opłata`.
Są to wyniki `echo`, nie instrukcje dla przeglądarki.

</details>

## Ćwiczenie. Granica warunku

Wejście: pierwszy wpis otrzymuje cenę `30` i dopłatę `0`.
Przewidź opis i sprawdź go na stronie.
Zaliczenie: cena równa granicy trafia do właściwej gałęzi.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Odczytaj znak porównania, nie tylko liczbę.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

W pierwszym wpisie ustaw `"cena" => 30`.
Wynik: `Gejzer: 30 zł, wyższa opłata`.
Warunek `>= 30` obejmuje także równość.

</details>

## Ćwiczenie. Każdy wpis ma swój wynik

Wejście: ta sama tablica, bez bazy.
Dodaj trzeci wpis: Most, cena 10, dopłata 2.
Zaliczenie: trzy akapity, trzeci z kwotą 12; nie dopisuj trzeciego `echo`.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Dane powtarzają się, instrukcja pętli już istnieje.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Dopisz do tablicy wpis ` ["nazwa" => "Most", "cena" => 10, "doplata" => 2]`, oddzielony przecinkiem od poprzedniego.
Ta sama pętla utworzy trzeci akapit: `Most: 12 zł, niższa opłata`.

</details>

<a id="113-co-zrobić-jeśli-wynik-pojawia-się-dwa-razy"></a>
<a id="program-wyświetla-poprzedni-wynik"></a>

## Ćwiczenie. Wynik w wyznaczonym miejscu

Wejście: program z dwoma wpisami.
Przenieś cały blok `foreach` z sekcji `wynik` do nowej gotowej sekcji `<aside id="podsumowanie"></aside>`, wstawionej po niej.
Danych i warunku nie zmieniaj.
Zaliczenie: `wynik` jest pusty, a oba akapity należą do `podsumowanie`.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Przenieś blok PHP z pętlą, nie deklarację danych.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Sekcja `wynik` ma pozostać bez pętli.
Pomiędzy znacznikami gotowego `aside` umieść `<?php`, całą dotychczasową pętlę i `?>`.
Kwoty pozostają 20 i 35; zmienia się rodzic akapitów w narzędziach przeglądarki.

</details>
