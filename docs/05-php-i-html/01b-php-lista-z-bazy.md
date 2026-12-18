---
title: "Lista danych z MariaDB"
---

<a id="lekcja-8b---php-i-mariadb-lista-danych-z-bazy"></a>

# Lista danych z MariaDB

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/lista.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\lista`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/lista/strona.php`.
Używasz tego samego importu, połączenia i gotowego polecenia co poprzednio.
Zamiast pojedynczego odczytu użyj pętli.
Gotowa sekcja `wynik` zawiera miejsce na elementy listy.
Wklej tam tylko blok PHP z poniższego programu.

```php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo "<li>" . h($rekord["nick"]) . "</li>";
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
<section id="wynik"><ul>
<?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    echo "<li>" . h($rekord["nick"]) . "</li>";
}
mysqli_close($polaczenie);
?>
</ul></section>
</body></html>
```

</details>

`while` próbuje pobrać kolejny rekord przed każdym przebiegiem.
Każdy rekord tworzy jeden element listy.
W świeżym imporcie zobaczysz 13 nicków.
**Typowy błąd:** jednorazowe pobranie przed pętlą i wielokrotne wypisywanie tego samego wiersza.

<a id="1-sprawdź-dane-w-phpmyadmin"></a>
<a id="2-pobierz-jeden-rekord"></a>
<a id="3-pobieraj-rekordy-w-pętli-while"></a>
<a id="4-utwórz-listę-z-rekordów"></a>
<a id="5-uruchom-cały-program"></a>
<a id="6-ćwiczenia"></a>
<a id="ćwiczenie-1---wybierz-część-turystów"></a>
<a id="ćwiczenie-2---zmień-tekst-elementu"></a>

## Ćwiczenie. Dlaczego lista ma jedną osobę?

Wejście: w kompletnym przykładzie ktoś zamienił `while` na `if`.
Napraw listę bez zmiany zapytania.
Zaliczenie: 13 elementów, od Ewy do Adama, nie 13 kopii Ewy.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Warunek jednorazowy nie wraca po następny rekord.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Przywróć `while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC))`.
Liczba elementów listy rośnie z 1 do 13.
Każda iteracja pobiera własne dane.

</details>

## Ćwiczenie. Ten sam wynik w drugim miejscu

Wejście: kompletna lista.
Przenieś całe `<ul>` z pętlą do gotowego `<aside id="uczestnicy"></aside>`, dodanego przed końcem strony.
Zaliczenie: 13 nicków w aside, pusta sekcja wynik, identyczny napis zapytania.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Nie przenoś samego `echo` poza pętlę.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Przenieś listę wraz z odczytem wierszy.
Połączenie i zapytanie pozostają przed dokumentem.
W narzędziach przeglądarki elementy `li` mają przodka `aside#uczestnicy`.

</details>
