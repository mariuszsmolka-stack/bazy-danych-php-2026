---
title: "Ranking turystów - sprawdzian samodzielności"
---

<a id="sprawdzian-samodzielności---inf03"></a>

<a id="ranking-turystów-i-karta-uczestnika"></a>
<a id="część-a---ranking"></a>
<a id="plik-rankingphp"></a>

# Ranking turystów - sprawdzian samodzielności


<a id="część-b---karta-uczestnika"></a>
<a id="sprawdź-swoje-decyzje"></a>
<a id="wypróbuj-oba-programy"></a>
<a id="pomoc-po-samodzielnej-próbie"></a>
<a id="zapytanie-do-rankingu"></a>
<a id="zapytanie-do-karty"></a>
<a id="plik-kartaturystyphp"></a>
<a id="wyniki-do-porwnania"></a>

## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Punkt kontrolny - lista nie jest listą uprawnień

Oddzielisz zakres rankingu od możliwości obejrzenia istniejącego rekordu, potrzebne przy łączeniu listy i karty.
Zacznij od `ranking/ranking.php` z paczki warsztatu, na kopii `Islandia`.
Otwórz `http://localhost/warsztat-php/ranking/ranking.php`.
Ranking obejmuje 7 osób z co najmniej 20 punktami, ale karta ma pokazywać każdego istniejącego turystę po poprawnym ID.
Napraw PHP odbiorcy w ranking/karta_turysty.php, które odrzuca poprawny rekord tylko dlatego, że nie ma go w rankingu.
Gotowych zapytań i widoków nie zmieniaj.
Kliknięta Ela ma ID 7 i 51 punktów.
Bezpośrednie ID 2 pokazuje Monikę z 4 punktami, chociaż nie ma jej w rankingu.
999 nadal daje brak turysty, a abc błąd formatu.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź dodatkową decyzję po otrzymaniu poprawnego rekordu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `ranking/karta_turysty.php`:

```php
<?php
$idTurysta = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT);
if ($idTurysta === null) {
    exit('Brakuje parametru id. <a href="ranking.php">Powrót do rankingu</a>');
}
if ($idTurysta === false || $idTurysta <= 0) {
    exit('Niepoprawny identyfikator. <a href="ranking.php">Powrót do rankingu</a>');
}

mysqli_report(MYSQLI_REPORT_OFF);
$polaczenie = mysqli_connect("localhost", "root", "", "Islandia");
if (!$polaczenie) {
    exit("Nie udało się połączyć z bazą.");
}

if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Nie udało się ustawić kodowania.");
}

$polecenie = mysqli_prepare($polaczenie, "SELECT nick,punkty FROM turysci WHERE idTurysta=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $idTurysta) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
if (!$wynik) {
    mysqli_close($polaczenie);
    exit("Nie udało się wykonać zapytania.");
}

$rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
mysqli_close($polaczenie);
if ($rekord === false) {
    exit("Nie udało się odczytać rekordu.");
}
if ($rekord === null) {
    exit('Nie znaleziono turysty. <a href="ranking.php">Powrót do rankingu</a>');
}

$nick = htmlspecialchars($rekord["nick"], ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
$punkty = (int) $rekord["punkty"];
?>
<!doctype html>
<html lang="pl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Karta uczestnika</title>
</head>
<body>
<h1>Karta uczestnika</h1>
<p>Turysta: <?php echo $nick; ?></p>
<p>Punkty: <?php echo $punkty; ?></p>
<p><a href="ranking.php">Powrót do rankingu</a></p>
</body>
</html>
```

Usunięto warunek progu punktowego z karty.
Próg należy do gotowego wyboru listy, nie do warunku istnienia turysty.

</details>
