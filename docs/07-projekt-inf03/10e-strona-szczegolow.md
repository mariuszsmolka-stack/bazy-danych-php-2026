---
title: "Od zdjęcia do szczegółów obiektu"
---

<a id="3-pobierz-dane-i-nazwę-zdjęcia"></a>
<a id="ćwiczenie-1---trzy-zdjęcia-trzy-obiekty"></a>
<a id="lekcja-10e---od-zdjęcia-do-szczegółów-obiektu"></a>

# Od zdjęcia do szczegółów obiektu

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/zdjecia-linki.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\zdjecia-linki`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/zdjecia-linki/obiekty.php`.

Z archiwum wypakuj teraz wyłącznie `obiekty.php`.
Nie zastępuj ponownie pliku `islandia.php`, który przed chwilą uzupełniłeś.
Uwaga: ten plik dołóż do istniejącego folderu `zdjecia-linki`; zachowaj działający `islandia.php` i zdjęcia.
Znasz już GET, parametry i pojedynczy rekord.
Teraz wynik ma więcej pól i każde ma własne miejsce w dostarczonej karcie.
Gotowe polecenie zwraca plik, nazwę, rodzaj, nazwę cechy, jej wartość i opis.

```sql
SELECT o.plik,o.nazwa,o.nazwaCechy,o.wartoscCechy,o.opis,r.rodzaj FROM obiekty o JOIN rodzaje r ON o.idRodzaj=r.idRodzaj WHERE o.idObiekt=?
```

<details markdown="1" class="lesson-solution">
<summary>Kompletny obiekty.php</summary>

```php
<?php
$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT);
if ($id === null) { exit("Brakuje parametru id."); }
if ($id === false || $id <= 0) { exit("Niepoprawny identyfikator."); }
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
$polecenie = mysqli_prepare($polaczenie, "SELECT o.plik,o.nazwa,o.nazwaCechy,o.wartoscCechy,o.opis,r.rodzaj FROM obiekty o JOIN rodzaje r ON o.idRodzaj=r.idRodzaj WHERE o.idObiekt=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
$rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
mysqli_close($polaczenie);
if ($rekord === null) { exit("Nie znaleziono obiektu."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><img src="<?= h($rekord["plik"]) ?>" alt="<?= h($rekord["nazwa"]) ?>"><h2><?= h($rekord["nazwa"]) ?></h2><h3><?= h($rekord["rodzaj"]) ?></h3><p><?= h($rekord["nazwaCechy"]) ?>: <?= h($rekord["wartoscCechy"]) ?></p><p><?= h($rekord["opis"]) ?></p></section><a href="islandia.php">Powrót do galerii</a>
</body></html>
```

</details>

Dla `id=46` otrzymasz Strokkur, gorące źródło oraz cechę wysokość o wartości 30.
Nie dopisuj rodzaju na stałe; Hekla ma inny rodzaj.
Kliknij trzy obrazy i za każdym razem wróć do galerii.
**Typowy błąd:** nazwa i zdjęcie pochodzą z rekordu, ale cecha pozostaje wpisanym na stałe przykładem.

<a id="1-użyj-właściwej-nazwy-pliku"></a>
<a id="2-sprawdź-numer-z-adresu"></a>
<a id="4-odczytaj-jeden-rekord"></a>
<a id="5-wyświetl-tekst-i-zdjęcie"></a>
<a id="6-uruchom-cały-program"></a>
<a id="7-ćwiczenia"></a>
<a id="ćwiczenie-2---błędne-id-i-brak-rekordu"></a>
<a id="8-zapamiętaj"></a>
<a id="sprawdzian-samodzielności"></a>


<a id="ćwiczenie-nie-mieszaj-cechy-z-opisem"></a>

## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Zastosowanie - znaki danych mają pozostać tekstem

Oddzielisz tekst z danych od gotowych znaczników, żeby karta działała także dla opisów zawierających znaki HTML.
Zacznij od `z1.php` z paczki warsztatu, na kopii `Islandia`.
Otwórz `http://localhost/warsztat-php/z1.php`.
W gotowej karcie h2 jest wyświetlane jako napis ze znacznikami zamiast nagłówka.
Popraw użycie funkcji h, nie konstrukcję szablonu ani SQL.
Dla id=46 nazwa Strokkur ma być nagłówkiem h2, nie napisem <h2>.
W z1-tekst.php dostajesz demonstracyjne dane z nazwą <b>Próba</b>: ma być widoczny cały taki tekst, bez pogrubionego elementu b.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź, czy kodujesz wartość, czy także gotowy fragment szablonu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `z1.php`:

```php
<?php
$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT);
if ($id === null) { exit("Brakuje parametru id."); }
if ($id === false || $id <= 0) { exit("Niepoprawny identyfikator."); }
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
$polecenie = mysqli_prepare($polaczenie, "SELECT o.plik,o.nazwa,o.nazwaCechy,o.wartoscCechy,o.opis,r.rodzaj FROM obiekty o JOIN rodzaje r ON o.idRodzaj=r.idRodzaj WHERE o.idObiekt=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
$rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
mysqli_close($polaczenie);
if ($rekord === null) { exit("Nie znaleziono obiektu."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><img src="<?= h($rekord["plik"]) ?>" alt="<?= h($rekord["nazwa"]) ?>"><h2><?= h($rekord["nazwa"]) ?></h2><h3><?= h($rekord["rodzaj"]) ?></h3><p><?= h($rekord["nazwaCechy"]) ?>: <?= h($rekord["wartoscCechy"]) ?></p><p><?= h($rekord["opis"]) ?></p></section><a href="islandia.php">Powrót do galerii</a>
</body></html>
```

h obejmuje tylko wartość z danych.
Gotowy znacznik zostaje znacznikiem; opis z <b> nie staje się kodem przeglądarki.

</details>

Pierwszą własną próbę odczytu karty wykonałeś w [lekcji o pojedynczym rekordzie]({{ '/05-php-i-html/02b-get-rekord-z-bazy.html' | relative_url }}).
Tutaj zastosujesz ją do nowego problemu: rozróżnienia danych tekstowych i gotowych znaczników widoku.
