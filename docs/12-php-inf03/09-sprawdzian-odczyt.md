---
title: "Sprawdzian autorski - odczyt i obliczenie"
---

# Sprawdzian autorski - odczyt i obliczenie

To autorski sprawdzian PHP, nie arkusz CKE.
Recepcja chce zobaczyć, ile punktów brakuje każdemu turyście do progu 20, oraz osobno nazwę polecanego obiektu.
Korzystasz z niezmienionej bazy `Islandia`; niczego nie zapisujesz.
[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/sprawdzian-odczyt.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\sprawdzian-odczyt`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/sprawdzian-odczyt/raport.php`.

## Dane i gotowe polecenia

```sql
SELECT idTurysta, nick, punkty FROM turysci ORDER BY idTurysta
```

```sql
SELECT idObiekt,nazwa FROM obiekty WHERE idObiekt=46
```

Napisz funkcję `doProgu`, która dla 20 lub więcej zwraca 0, a poniżej 20 różnicę do 20.
W pętli pokaż 13 turystów w przygotowanej tabeli, z obliczeniem dla każdego.
W aside pokaż nazwę z drugiego wyniku.
Nie odejmuj punktów w SQL i nie wpisuj nazwy obiektu na stałe.

## Kryteria przed otwarciem rozwiązania

- [ ] Połączenie i oba odczyty mają obsługę błędu, a połączenie zostaje zamknięte.
- [ ] Tabela ma 13 wierszy, trzy komórki na osobę, dane bez pomieszania rekordów.
- [ ] Funkcja daje dla 19, 20, 21 odpowiednio 1, 0, 0.
- [ ] Ania: 7 i brakujące 13; Monika: 4 i brakujące 16; Ela: 51 i brakujące 0.
- [ ] Aside pokazuje Strokkur z drugiego wyniku, nie nick ostatniego turysty.
- [ ] Zmiana kolejności wyników nie wpływa na obliczenie osoby.
- [ ] Tekst z bazy jest przygotowany do HTML; błędny odczyt nie jest opisany jako pusta lista.

Wejście: świeży import i dwa gotowe polecenia.
Oczekiwany efekt: raport w sekcji raport, polecany obiekt w aside polecany.
Zaliczenie wymaga wszystkich powyższych punktów; wygląd nie jest oceniany.
Zapisz w notatce jedną przyczynę, dla której wynik pobierasz do dwóch różnych zmiennych.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Uruchom samą funkcję na trzech granicznych liczbach, potem tabelę, na końcu drugi wynik.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

### raport.php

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
function doProgu($punkty) {
    if ($punkty >= 20) { return 0; }
    return 20 - $punkty;
}
$turysci = mysqli_query($polaczenie, "SELECT idTurysta, nick, punkty FROM turysci ORDER BY idTurysta");
if ($turysci === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$obiekty = mysqli_query($polaczenie, "SELECT idObiekt,nazwa FROM obiekty WHERE idObiekt=46");
if ($obiekty === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$obiekt = mysqli_fetch_array($obiekty, MYSQLI_ASSOC);
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Autorski sprawdzian - raport punktów</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Autorski sprawdzian - raport punktów</h1>
<section id="raport"><table><thead><tr><th>Turysta</th><th>Punkty</th><th>Brakuje do 20</th></tr></thead><tbody><?php
while ($turysta = mysqli_fetch_array($turysci, MYSQLI_ASSOC)) {
    echo "<tr><td>" . h($turysta["nick"]) . "</td><td>" . (int)$turysta["punkty"] . "</td><td>" . doProgu((int)$turysta["punkty"]) . "</td></tr>";
}
?></tbody></table></section><aside id="polecany"><?php
if ($obiekt === null) { echo "Brak polecanego obiektu."; }
else { echo "Polecany obiekt: " . h($obiekt["nazwa"]); }
mysqli_close($polaczenie);
?></aside>
</body></html>
```

Wyniki kontrolne: Ania 13, Monika 16, Ela 0; aside Strokkur.

</details>

**Typowe błędy:** ujemna wartość dla Eli, wynik obiektu nadpisany pętlą turystów, funkcja obliczona tylko raz po pętli.
