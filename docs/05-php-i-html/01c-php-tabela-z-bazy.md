---
title: "Tabela danych z MariaDB"
---

<a id="lekcja-8c---php-i-mariadb-tabela-danych-z-bazy"></a>

# Tabela danych z MariaDB

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/tabela.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\tabela`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/tabela/strona.php`.
Dane i polecenie pozostają takie jak w liście.
Gotowy szkielet zawiera nagłówki i sekcję `tbody`.
Jeden przebieg PHP ma wstawić do niej jeden wiersz z dwiema wartościami tego samego rekordu.
Licznik na boku korzysta z otrzymanego wyniku, nie z liczby powtórzeń wypisanego tekstu.

```php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo "<tr><td>" . h($rekord["nick"]) . "</td><td>" . (int)$rekord["punkty"] . "</td></tr>";
}
```

<details markdown="1" class="lesson-solution">
<summary>Kompletny strona.php</summary>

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
$wynik = mysqli_query($polaczenie, "SELECT idTurysta, nick, punkty FROM turysci ORDER BY idTurysta");
if ($wynik === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><table><thead><tr><th>Turysta</th><th>Punkty</th></tr></thead><tbody>
<?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo "<tr><td>" . h($rekord["nick"]) . "</td><td>" . (int)$rekord["punkty"] . "</td></tr>";
}
?>
</tbody></table></section>
<aside id="licznik"><?php echo "Osoby: " . mysqli_num_rows($wynik); mysqli_close($polaczenie); ?></aside>
</body></html>
```

</details>

Po uruchomieniu widzisz 13 wierszy danych i osobny licznik 13.
**Typowy błąd:** jeden długi wiersz, bo początek i koniec `tr` znalazły się poza pętlą.

<a id="1-pobierz-dwie-kolumny"></a>
<a id="2-jeden-rekord-to-jeden-wiersz"></a>
<a id="3-zastąp-element-listy-wierszem"></a>
<a id="4-utwórz-jedną-tabelę"></a>
<a id="5-uruchom-cały-program"></a>
<a id="6-ćwiczenia"></a>
<a id="ćwiczenie-1---ranking-turystów"></a>
<a id="ćwiczenie-2---wybierz-rekordy"></a>
<a id="7-sprawdź-czy-rozumiesz"></a>

## Ćwiczenie. Dwie wartości muszą pochodzić od tej samej osoby

Wejście: przykład tabeli, lecz punkty pobierane są dodatkowym `fetch` wewnątrz pętli.
Usuń dodatkowy odczyt i pokaż oba pola `$rekord`.
Zaliczenie: Ewa ma 23, Monika 4, a wierszy jest 13.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Dwa pola nie wymagają dwóch rekordów.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Wypisuj `h($rekord["nick"])` i `(int)$rekord["punkty"]` z jednego odczytu w warunku pętli.
Nie wywołuj fetch do pobrania pojedynczego pola.
Przywrócisz pary Ewa/23 i Monika/4 oraz wszystkie 13 osób.

</details>

## Ćwiczenie. Dwa niezależne wyniki

Wejście: tabela turystów oraz drugie gotowe polecenie `SELECT COUNT(*) AS ile FROM obiekty WHERE panstwo='Islandia'`.
W sekcji licznik pokaż liczbę obiektów, nie turystów.
Zaliczenie: tabela 13 osób, licznik 9.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Nazwij oba wyniki osobno; zmienna wyniku to nie rekord.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Przed dokumentem wykonaj drugie gotowe polecenie do `$wynikObiektow` i sprawdź błąd.
W aside pobierz jeden rekord tego wyniku i wypisz pole `ile`.
Nie podmieniaj `$wynik`, którego potrzebuje tabela.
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
$wynik = mysqli_query($polaczenie, "SELECT idTurysta, nick, punkty FROM turysci ORDER BY idTurysta");
if ($wynik === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$wynikObiektow = mysqli_query($polaczenie, "SELECT COUNT(*) AS ile FROM obiekty WHERE panstwo='Islandia'");
if ($wynikObiektow === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<section id="wynik"><table><thead><tr><th>Turysta</th><th>Punkty</th></tr></thead><tbody>
<?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo "<tr><td>" . h($rekord["nick"]) . "</td><td>" . (int)$rekord["punkty"] . "</td></tr>";
}
?>
</tbody></table></section>
<aside id="licznik"><?php $licznik = mysqli_fetch_array($wynikObiektow, MYSQLI_ASSOC); echo "Obiekty: " . (int)$licznik["ile"]; mysqli_close($polaczenie); ?></aside>
</body></html>
```

</details>
