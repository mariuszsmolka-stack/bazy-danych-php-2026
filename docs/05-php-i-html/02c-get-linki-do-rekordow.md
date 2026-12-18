---
title: "Linki do rekordów"
---

# Linki do rekordów

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/linki.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\linki`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/linki/lista_obiektow.php`.

Skopiuj `obiekt.php` z poprzedniej lekcji do tego samego katalogu.
To gotowy odbiorca parametru; nie piszesz go drugi raz.
Dostajesz gotowe polecenie z ID, nazwą i plikiem obrazu:

```sql
SELECT idObiekt, nazwa, plik FROM obiekty WHERE panstwo='Islandia' ORDER BY idObiekt
```

Zwróć uwagę na `idObiekt` tego samego rekordu co nazwa.
Strokkur ma tu ID 46, choć jest pierwszy na ekranie.

<details markdown="1" class="lesson-solution">
<summary>Kompletny lista_obiektow.php</summary>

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
<section id="wynik"><ul><?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo '<li><a href="obiekt.php?id=' . (int)$rekord["idObiekt"] . '">' . h($rekord["nazwa"]) . '</a></li>';
}
mysqli_close($polaczenie);
?></ul></section>
</body></html>
```

</details>

Kliknij Strokkur, wróć przyciskiem przeglądarki i kliknij Heklę.
Sprawdź adresy 46 i 52 oraz odpowiednie nazwy na kartach.
**Typowy błąd:** podawanie pozycji pętli jako ID.

<a id="1-zobacz-jeden-link"></a>
<a id="2-pobierz-numer-i-nazwę-z-bazy"></a>
<a id="3-z-jednego-rekordu-zbuduj-link"></a>
<a id="4-utwórz-link-dla-każdego-rekordu"></a>
<a id="5-uruchom-program-listy"></a>
<a id="6-przejdź-od-listy-do-szczegółów"></a>
<a id="7-ćwiczenia"></a>
<a id="ćwiczenie-1---sprawdź-adresy-linków"></a>
<a id="ćwiczenie-2---pokaż-tylko-wodospady"></a>
<a id="ćwiczenie-3---wróć-do-listy"></a>
<a id="8-zapamiętaj"></a>
<a id="lekcja-9c---php-i-get-od-listy-do-szczegółów"></a>

## Ćwiczenie. Sortowanie nie zmienia tożsamości

Wejście: gotowy wariant polecenia z `ORDER BY idObiekt DESC` zamiast ASC.
Zmień wyłącznie przekazany napis polecenia.
Zaliczenie: pierwszy Dettifoss prowadzi do 54, ostatni Strokkur do 46.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Odwróć kolejność, ale nie licznik do linków.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Wstaw gotowe polecenie `SELECT idObiekt, nazwa, plik FROM obiekty WHERE panstwo='Islandia' ORDER BY idObiekt DESC`.
Przypisanie ID pozostaje `(int)$rekord["idObiekt"]`.
Pozycja zmienia się, powiązanie nazwy z ID pozostaje takie samo.

</details>
