---
title: "Jedna nazwa pliku, jedno zdjęcie"
---

<a id="nazwa-pliku-i-zdjęcie-to-dwie-różne-rzeczy"></a>
<a id="sprawdź-jedno-zdjęcie"></a>
<a id="ćwiczenie-1---brak-pliku"></a>
<a id="lekcja-10b---jedna-nazwa-pliku-jedno-zdjęcie"></a>

# Jedna nazwa pliku, jedno zdjęcie

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/jedno-zdjecie.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\jedno-zdjecie`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/jedno-zdjecie/islandia.php`.
[Pobierz zdjęcia z oryginalnego archiwum](https://arkusze.pl/zawodowy/inf03-2026-czerwiec-egzamin-zawodowy-praktyczny-zalaczniki.zip).
Skopiuj wszystkie dziewięć plików JPG z rozpakowanego folderu obok programu.
Zachowaj wielkość liter, np. `Strokkur.jpg`, ale `hekla.jpg`.
Nie modyfikuj importu ani nazw w bazie.

Znasz jeden rekord i wstawianie jego pól do szablonu.
Teraz pole `plik` z gotowego zapytania trafi do istniejącego miejsca na obraz.
Baza przechowuje nazwę pliku, a nie jego zawartość.
Po otrzymaniu strony przeglądarka osobno poprosi serwer o zdjęcie.

```sql
SELECT nazwa, plik FROM obiekty WHERE idObiekt=46
```

```php
$rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
if ($rekord === null) { echo "<p>Brak obiektu.</p>"; }
else { echo '<img src="' . h($rekord["plik"]) . '" alt="' . h($rekord["nazwa"]) . '">'; }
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
$wynik = mysqli_query($polaczenie, "SELECT nazwa, plik FROM obiekty WHERE idObiekt=46");
if ($wynik === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><?php
$rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
if ($rekord === null) { echo "<p>Brak obiektu.</p>"; }
else { echo '<img src="' . h($rekord["plik"]) . '" alt="' . h($rekord["nazwa"]) . '">'; }
mysqli_close($polaczenie);
?></section>
</body></html>
```

</details>

Wynikiem jest jedno zdjęcie Strokkur.
Nazwa z bazy trafia do `alt`, a nazwa pliku do `src`.
**Typowy błąd:** poprawny rekord, ale brak pliku w katalogu strony.

<a id="wybierz-jeden-rekord"></a>
<a id="spróbuj-sam"></a>
<a id="ćwiczenie-2---inny-obiekt"></a>

## Ćwiczenie. Dane są, zdjęcia nie ma

Wejście: działający program i `Strokkur.jpg`.
Zmień chwilowo nazwę lokalnego zdjęcia, odśwież bez pamięci podręcznej, a potem przywróć nazwę.
Zaliczenie: odróżniasz brak obrazu od awarii zapytania; baza pozostaje bez zmian.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Zajrzyj do karty Sieć w narzędziach przeglądarki.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Po zmianie nazwy PHP nadal tworzy `img` z `alt="Strokkur"`, ale żądanie `Strokkur.jpg` daje 404.
Przywrócenie pliku usuwa błąd obrazu, bez zmieniania SQL.

</details>
