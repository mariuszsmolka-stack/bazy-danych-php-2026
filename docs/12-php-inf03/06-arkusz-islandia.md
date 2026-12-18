---
title: "Islandia - dwie strony i wspólne listy"
---

# Islandia - dwie strony i wspólne listy

To opracowanie części PHP, a nie odtworzenie całego arkusza wraz z grafiką i oceną wyglądu.
Układ i CSS są autorskimi pomocami; oryginalnych załączników nie publikujemy w kursie.

- [Arkusz i materiały źródłowe](https://arkusze.pl/egzamin-zawodowy-inf-03-2026-czerwiec/).
- [Oryginalny zestaw danych i obrazów](https://arkusze.pl/zawodowy/inf03-2026-czerwiec-egzamin-zawodowy-praktyczny-zalaczniki.zip).
- [Gotowy autorski szkielet]({{ '/12-php-inf03/pliki/arkusz-islandia.zip' | relative_url }}).

Włącz Apache i MySQL w XAMPP.
Rozpakuj własny szkielet do `C:\xampp\htdocs\arkusz-islandia`.
Z oryginalnego archiwum znajdź plik importu i obrazy, nawet jeśli są w zagnieżdżonych katalogach.
Archiwa udostępnione w archiwum arkusze.pl mogą być już rozpakowane; hasło do materiału stanowiskowego znajdziesz w arkuszu.
W phpMyAdmin utwórz nową pustą bazę `islandia` z kodowaniem obsługującym polskie znaki i zaimportuj oryginalny plik SQL.
Nie przerabiaj struktury ani zawartości importu.
Skopiuj wszystkie dziewięć plików JPG obok obu plików PHP.
Import nosi nazwę `baza1.sql`.
W podstawach używaliśmy nazwy `Islandia`; tutaj stosujemy małe `islandia`, zgodnie z arkuszem.
W typowym XAMPP pod Windows wielkość liter nazwy bazy nie rozróżnia kopii.
Jeżeli masz już niezmienioną bazę Islandia z podstaw, wykorzystaj ją: nie twórz drugiej i nie importuj ponownie.
Na systemie rozróżniającym wielkość liter wybierz istniejącą nazwę również w połączeniu PHP.
Uzupełnij dane własnego lokalnego konta w połączeniu PHP.
Wszystkie rozwiązania stosują proceduralne mysqli.
W arkuszu konto root bez hasła opisuje lokalne stanowisko egzaminacyjne; to nie wzór wdrażania aplikacji.
Jeżeli masz inny port MySQL, dopisz go jako piąty argument po nazwie bazy.
Otwórz `http://localhost/arkusz-islandia/islandia.php`.
Najpierw szkielet ma się wyświetlić z pustymi miejscami wyników.
Gotowe rozwiązanie możesz później wkleić do wskazanego pliku bez zmiany szkieletu i stylu.

<a id="przenieś-mechanizm"></a>

## Co ma wykonać każdy skrypt?

Arkusz **INF.03-01-26.06-SG** wymaga wspólnych list na obu stronach, galerii i karty wybranego obiektu.
Znasz już osobno te mechanizmy; teraz sprawdzisz ich współpracę.
Nazwy plików to `islandia.php` i `obiekty.php`.

| Część | Dane wejściowe | Co robi PHP | Dowód |
| --- | --- | --- | --- |
| Obie strony, wodospady | Gotowy wynik z tabeli obiekty | Pętla wpisuje nazwy do listy wodospady | 4 nazwy, także na karcie |
| Obie strony, siedliska | Osobny gotowy wynik | Druga pętla wpisuje nazwy do siedliska | 2 nazwy, bez mieszania z wodospadami |
| Galeria | 9 rekordów: ID, plik, nazwa | Tworzy obraz w odsyłaczu GET | 9 zdjęć i właściwe ID |
| Karta | Dodatnie ID z adresu | Przekazuje parametr do gotowego odczytu | Obraz, nazwa, rodzaj, cecha, opis tego samego obiektu |

## Gotowe polecenia

Przekaż te napisy do poznanych funkcji, bez tworzenia nowych zapytań.

```sql
SELECT nazwa FROM obiekty WHERE panstwo='Islandia' AND idRodzaj=10
```

```sql
SELECT nazwa FROM obiekty WHERE panstwo='Islandia' AND idRodzaj=14
```

```sql
SELECT idObiekt, nazwa, plik FROM obiekty WHERE panstwo='Islandia' ORDER BY idObiekt
```

```sql
SELECT o.plik,o.nazwa,o.nazwaCechy,o.wartoscCechy,o.opis,r.rodzaj FROM obiekty o JOIN rodzaje r ON o.idRodzaj=r.idRodzaj WHERE o.idObiekt=?
```

## Składaj i uruchamiaj po kawałku

1. W `islandia.php` dodaj połączenie, funkcję `h` i pierwsze dwa wyniki. Wstaw pętle do gotowych list. Uruchom: mają być 4 wodospady i 2 siedliska.
2. Dopisz trzecie zapytanie i pętlę galerii. Uruchom: mają być 9 obrazów, bez pustych src. Dla Strokkur sprawdź adres `obiekty.php?id=46`.
3. W `obiekty.php` dodaj walidację GET, parametryzowany odczyt i kartę. Otwórz bezpośrednio `?id=46`: Strokkur, rodzaj gorące źródło, wysokość 30 i opis.
4. Dołóż obie listy także do karty. Sprawdź, czy pętle list nie nadpisały wybranego obiektu. Przechowuj go osobno w `$obiekt`.
5. Przejdź z galerii przez Strokkur, Skogafoss i Heklę oraz wróć. Sprawdź brak id, abc i 999. Błędne wejście nie ma pokazywać innego obiektu.

Jedno kliknięcie: rekord Strokkur zawiera ID 46.
PHP wstawia tę liczbę do href.
Przeglądarka wysyła nowe żądanie z `id=46`.
Drugi plik sprawdza liczbę, przekazuje ją jako parametr i dopiero pobrany rekord wypełnia kartę.

**Typowe błędy:** listy tylko na stronie galerii, stały numer w linkach, polecenie szczegółów bez parametru oraz nadpisanie `$obiekt` rekordem listy bocznej.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Zacznij od dwóch list, bo działają na obu stronach i nie potrzebują GET.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

### islandia.php

```php
<?php
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "islandia");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
$wodospady = mysqli_query($polaczenie, "SELECT nazwa FROM obiekty WHERE panstwo='Islandia' AND idRodzaj=10");
if ($wodospady === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$siedliska = mysqli_query($polaczenie, "SELECT nazwa FROM obiekty WHERE panstwo='Islandia' AND idRodzaj=14");
if ($siedliska === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$wynik = mysqli_query($polaczenie, "SELECT idObiekt, nazwa, plik FROM obiekty WHERE panstwo='Islandia' ORDER BY idObiekt");
if ($wynik === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Wyprawa na Islandię</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Wyprawa na Islandię</h1>
<a href="islandia.php">Islandia</a><main><aside><h2>Wodospady</h2><ol id="wodospady"><?php
while ($rekord = mysqli_fetch_array($wodospady, MYSQLI_ASSOC)) { echo "<li>" . h($rekord["nazwa"]) . "</li>"; }
?></ol><h2>Siedliska</h2><ol id="siedliska"><?php
while ($rekord = mysqli_fetch_array($siedliska, MYSQLI_ASSOC)) { echo "<li>" . h($rekord["nazwa"]) . "</li>"; }
?></ol></aside><section id="galeria"><?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo '<a href="obiekty.php?id=' . (int)$rekord["idObiekt"] . '">';
    echo '<img class="miniatury" src="' . h($rekord["plik"]) . '" alt="' . h($rekord["nazwa"]) . '" title="' . h($rekord["nazwa"]) . '">';
    echo "</a>";
}
?></section></main><?php mysqli_close($polaczenie); ?>
</body></html>
```

### obiekty.php

```php
<?php
$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT);
if ($id === null) { exit("Brakuje parametru id."); }
if ($id === false || $id <= 0) { exit("Niepoprawny identyfikator."); }
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "islandia");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
$wodospady = mysqli_query($polaczenie, "SELECT nazwa FROM obiekty WHERE panstwo='Islandia' AND idRodzaj=10");
if ($wodospady === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$siedliska = mysqli_query($polaczenie, "SELECT nazwa FROM obiekty WHERE panstwo='Islandia' AND idRodzaj=14");
if ($siedliska === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$polecenie = mysqli_prepare($polaczenie, "SELECT o.plik,o.nazwa,o.nazwaCechy,o.wartoscCechy,o.opis,r.rodzaj FROM obiekty o JOIN rodzaje r ON o.idRodzaj=r.idRodzaj WHERE o.idObiekt=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
$rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
if ($rekord === null) { mysqli_close($polaczenie); exit("Nie znaleziono obiektu."); }
$obiekt = $rekord;
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Szczegóły Islandii</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Szczegóły Islandii</h1>
<a href="islandia.php">Islandia</a><main><aside><h2>Wodospady</h2><ol id="wodospady"><?php
while ($rekord = mysqli_fetch_array($wodospady, MYSQLI_ASSOC)) { echo "<li>" . h($rekord["nazwa"]) . "</li>"; }
?></ol><h2>Siedliska</h2><ol id="siedliska"><?php
while ($rekord = mysqli_fetch_array($siedliska, MYSQLI_ASSOC)) { echo "<li>" . h($rekord["nazwa"]) . "</li>"; }
?></ol></aside><section id="wynik"><img src="<?= h($obiekt["plik"]) ?>" alt="<?= h($obiekt["nazwa"]) ?>"><h2><?= h($obiekt["nazwa"]) ?></h2><h3><?= h($obiekt["rodzaj"]) ?></h3><p><?= h($obiekt["nazwaCechy"]) ?>: <?= h($obiekt["wartoscCechy"]) ?></p><p><?= h($obiekt["opis"]) ?></p></section>
</main><?php mysqli_close($polaczenie); ?>
</body></html>
```

</details>

## Porównaj z ocenianiem

[Kryteria R.5.1-R.5.7](https://arkusze.pl/zawodowy/inf03-2026-czerwiec-egzamin-zawodowy-praktyczny-zasady-oceniania.pdf) dotyczą połączenia i zamknięcia, sensownych nazw, zapytań, list, linków GET, plików obrazów i karty.
R.3.4 i R.3.5 dodatkowo łączą działanie PHP z odsyłaczami oraz atrybutami miniaturek.
To kryteria tego arkusza, nie gwarantowany spis wymagań następnych sesji.
Walidacja i parametry są dobrą praktyką dodaną w opracowaniu.


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Autorskie zastosowanie po arkuszu

Połączysz niezależne wyniki bez utraty wybranego obiektu, przydatne na karcie z bocznymi listami.
Zacznij od `arkusz-islandia/obiekty.php` z paczki warsztatu, na kopii `islandia`.
Otwórz `http://localhost/warsztat-php/arkusz-islandia/obiekty.php`.
To autorska próba po odtworzeniu wymagań arkusza, nie zmiana jego kryteriów.
Karta działała, dopóki pętle list nie nadpisały zmiennej rekordu.
Napraw wyłącznie PHP przechowujące wybrany obiekt.
Dla id=46 i id=52 karta pokazuje właściwe nazwy i zdjęcia, a na obu są 4 wodospady i 2 siedliska.
Naprawa nie może usuwać list, żeby ukryć błąd.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Prześledź, co zawiera rekord po zakończeniu pętli bocznych.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `arkusz-islandia/obiekty.php`:

```php
<?php
$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT);
if ($id === null) { exit("Brakuje parametru id."); }
if ($id === false || $id <= 0) { exit("Niepoprawny identyfikator."); }
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "islandia");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
$wodospady = mysqli_query($polaczenie, "SELECT nazwa FROM obiekty WHERE panstwo='Islandia' AND idRodzaj=10");
if ($wodospady === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$siedliska = mysqli_query($polaczenie, "SELECT nazwa FROM obiekty WHERE panstwo='Islandia' AND idRodzaj=14");
if ($siedliska === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$polecenie = mysqli_prepare($polaczenie, "SELECT o.plik,o.nazwa,o.nazwaCechy,o.wartoscCechy,o.opis,r.rodzaj FROM obiekty o JOIN rodzaje r ON o.idRodzaj=r.idRodzaj WHERE o.idObiekt=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
$rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
if ($rekord === null) { mysqli_close($polaczenie); exit("Nie znaleziono obiektu."); }
$obiekt = $rekord;
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Szczegóły Islandii</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Szczegóły Islandii</h1>
<a href="islandia.php">Islandia</a><main><aside><h2>Wodospady</h2><ol id="wodospady"><?php
while ($rekord = mysqli_fetch_array($wodospady, MYSQLI_ASSOC)) { echo "<li>" . h($rekord["nazwa"]) . "</li>"; }
?></ol><h2>Siedliska</h2><ol id="siedliska"><?php
while ($rekord = mysqli_fetch_array($siedliska, MYSQLI_ASSOC)) { echo "<li>" . h($rekord["nazwa"]) . "</li>"; }
?></ol></aside><section id="wynik"><img src="<?= h($obiekt["plik"]) ?>" alt="<?= h($obiekt["nazwa"]) ?>"><h2><?= h($obiekt["nazwa"]) ?></h2><h3><?= h($obiekt["rodzaj"]) ?></h3><p><?= h($obiekt["nazwaCechy"]) ?>: <?= h($obiekt["wartoscCechy"]) ?></p><p><?= h($obiekt["opis"]) ?></p></section>
</main><?php mysqli_close($polaczenie); ?>
</body></html>
```

Wybrany obiekt zachowuje osobną zmienną.
Rekord roboczy listy nie jest później używany jako karta.

</details>
