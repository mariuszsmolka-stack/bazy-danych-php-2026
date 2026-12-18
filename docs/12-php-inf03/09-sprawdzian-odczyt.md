---
title: "Sprawdzian autorski - odczyt i obliczenie"
---

# Sprawdzian autorski - odczyt i obliczenie


<a id="dane-i-gotowe-polecenia"></a>
<a id="kryteria-przed-otwarciem-rozwiązania"></a>
<a id="raportphp"></a>

## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Sprawdzian autorski - rozliczenie i podsumowanie

Połączysz obliczenie dla pojedynczej osoby z podsumowaniem całej grupy, potrzebnym w raporcie z wielu wierszy.
Zacznij od `sprawdzian-a.php` z paczki warsztatu, na kopii `Islandia`.
Otwórz `http://localhost/warsztat-php/sprawdzian-a.php`.
To zadanie autorskie, nie arkusz CKE.
Biuro pobiera 5 zł za każdy punkt brakujący do 20; dla 20 lub więcej dopłata wynosi 0.
Masz gotowy odczyt turystów, niezależny odczyt polecanego obiektu, tabelę i sekcję podsumowanie.
Sam zaplanuj kolejność wykonania, napisz funkcję dopłaty i pokaż dla każdej osoby kwotę oraz łączną kwotę i liczbę płacących.
Nie zmieniaj zapytań i nie dopisuj SUM w SQL.
Zaliczenie wymaga wszystkich punktów:

- [ ] 13 wierszy tabeli; Monika ma dopłatę 80, Ania 65, Ela 0.
- [ ] Dla 19, 20, 21 punktów funkcja daje 5, 0, 0.
- [ ] Podsumowanie: 6 płacących, razem 350 zł, nie kwota ostatniej osoby.
- [ ] Aside polecany pokazuje Strokkur z drugiego wyniku.
- [ ] Odczyty mają kontrolę błędów; dane są bezpiecznie wyświetlone.
- [ ] Połączenie zostaje zamknięte, a niezmienny import pozostaje bez zmian.

Zapisz, który test wykrywa niepoprawne zerowanie sumy wewnątrz pętli.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Najpierw sprawdź funkcję na granicy, potem pojedynczy wiersz, na końcu sumę całej grupy.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `sprawdzian-a.php`:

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
function doplata($punkty) {
    if ($punkty >= 20) { return 0; }
    return (20 - $punkty) * 5;
}
$turysci = mysqli_query($polaczenie, "SELECT idTurysta, nick, punkty FROM turysci ORDER BY idTurysta");
if ($turysci === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$obiekty = mysqli_query($polaczenie, "SELECT idObiekt,nazwa FROM obiekty WHERE idObiekt=46");
if ($obiekty === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$obiekt = mysqli_fetch_array($obiekty, MYSQLI_ASSOC);
$suma = 0;
$platneOsoby = 0;
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Autorski sprawdzian - raport punktów</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Autorski sprawdzian - raport punktów</h1>
<section id="raport"><table><thead><tr><th>Turysta</th><th>Punkty</th><th>Dopłata</th></tr></thead><tbody><?php
while ($turysta = mysqli_fetch_array($turysci, MYSQLI_ASSOC)) {
    $kwota = doplata((int)$turysta["punkty"]);
    $suma += $kwota;
    if ($kwota > 0) { $platneOsoby++; }
    echo "<tr><td>" . h($turysta["nick"]) . "</td><td>" . (int)$turysta["punkty"] . "</td><td>" . doplata((int)$turysta["punkty"]) . "</td></tr>";
}
?></tbody></table></section><aside id="polecany"><?php
if ($obiekt === null) { echo "Brak polecanego obiektu."; }
else { echo "Polecany obiekt: " . h($obiekt["nazwa"]); }
mysqli_close($polaczenie);
?></aside><section id="podsumowanie">Osoby z dopłatą: <?= $platneOsoby ?>, razem: <?= $suma ?> zł</section>
</body></html>
```

Suma i licznik są inicjowane przed pętlą.
Każda osoba wnosi do nich swój wynik, więc ostatni rekord nie zastępuje całej grupy.

</details>
