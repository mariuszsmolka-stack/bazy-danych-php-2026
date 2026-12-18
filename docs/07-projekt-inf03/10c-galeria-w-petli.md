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

## Ćwiczenie. Dziewięć kopii jednego zdjęcia

Wejście: ktoś zastąpił `h($rekord["plik"])` stałym napisem `Strokkur.jpg`.
Napraw tylko źródło obrazu.
Zaliczenie: dziewięć różnych wartości src, poprawne zdjęcia i nazwy.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Nazwa pliku ma zmieniać się wraz z bieżącym rekordem.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Przywróć `h($rekord["plik"])` w miejscu wartości `src`.
Dla Hekli zobaczysz `hekla.jpg`, a dla Strokkur `Strokkur.jpg`; nie wystarczy zmienić samych alt.

</details>

## Ćwiczenie. Licznik nie może zużyć galerii

Wejście: ktoś policzył rekordy osobną pętlą fetch, zanim wykonał pętlę zdjęć.
Napraw licznik bez ponownego wysłania SQL.
Zaliczenie: napis 9 oraz dziewięć zdjęć.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Liczba wierszy wyniku nie wymaga pobierania ich po kolei.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Usuń pętlę liczącą.
Przed pętlą galerii użyj `echo "Zdjęcia: " . mysqli_num_rows($wynik);`.
Licznik nie przesuwa odczytu, więc galeria nadal pokaże wszystkie dziewięć obrazów.

</details>
