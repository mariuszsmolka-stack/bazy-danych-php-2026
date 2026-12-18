---
title: "Zdjęcie jako link do obiektu"
---

<a id="zobacz-jeden-zwykły-link"></a>
<a id="dodaj-numer-obiektu-do-zapytania"></a>
<a id="lekcja-10d---zdjęcie-jako-link-do-obiektu"></a>

# Zdjęcie jako link do obiektu

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/zdjecia-linki.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\zdjecia-linki`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/zdjecia-linki/islandia.php`.
[Pobierz zdjęcia z oryginalnego archiwum](https://arkusze.pl/zawodowy/inf03-2026-czerwiec-egzamin-zawodowy-praktyczny-zalaczniki.zip).
Skopiuj wszystkie dziewięć plików JPG z rozpakowanego folderu obok programu.
Zachowaj wielkość liter, np. `Strokkur.jpg`, ale `hekla.jpg`.
Nie modyfikuj importu ani nazw w bazie.

Umieszczasz obraz w gotowym miejscu odsyłacza.
Do adresu trafia ID, a do środka odsyłacza plik i nazwa z tego samego rekordu.
W tej części projekt nazywa odbiorcę `obiekty.php`.
W następnej lekcji zapiszesz go w tym samym katalogu.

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
    echo '<a href="obiekty.php?id=' . (int)$rekord["idObiekt"] . '">';
    echo '<img class="miniatury" src="' . h($rekord["plik"]) . '" alt="' . h($rekord["nazwa"]) . '" title="' . h($rekord["nazwa"]) . '">';
    echo "</a>";
}
mysqli_close($polaczenie);
?></section>
</body></html>
```

</details>

**Typowy błąd:** dziewięć poprawnych zdjęć z dziewięcioma linkami do tej samej stałej liczby.

<a id="otocz-znany-obraz-linkiem"></a>
<a id="sprawdź-adresy"></a>
<a id="spróbuj-sam"></a>
<a id="ćwiczenie-1---który-obiekt"></a>
<a id="ćwiczenie-2---pozycja-na-stronie-to-nie-id"></a>
<a id="ćwiczenie-2---tylko-wodospady"></a>

## Ćwiczenie. Pozycja na stronie to nie ID

Wejście: ktoś w pętli wstawił `$idObiekt = ++$pozycja;` i użył tej wartości w href.
Napraw przypisanie bez zmiany zdjęć i zapytania.
Zaliczenie: Strokkur ma 46, Skogafoss 47, Hekla 52, także po odwróceniu sortowania.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Odczytaj pole z tego samego rekordu co plik.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Usuń licznik; w href użyj `(int)$rekord["idObiekt"]`.
Błędna wersja dawała numery 1-9, choć zdjęcia należą do obiektów 46-54.
Prawidłowa wersja pozostaje poprawna po sortowaniu.

</details>
