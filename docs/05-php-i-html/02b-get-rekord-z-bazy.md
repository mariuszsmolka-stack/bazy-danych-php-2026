---
title: "Rekord z MariaDB"
---

<a id="2-sprawdź-rekord-w-phpmyadmin"></a>
<a id="5-pobierz-jeden-rekord"></a>
<a id="lekcja-9b---php-i-get-wybieramy-rekord-z-bazy"></a>

# Rekord z MariaDB

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/rekord.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\rekord`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/rekord/obiekt.php`.

Znasz GET, pojedynczy rekord i połączenie z Islandią.
Otwórz `http://localhost/rekord/obiekt.php?id=46`.
Wynik ma dotyczyć wyłącznie obiektu wskazanego w adresie.

<a id="1-jeden-adres-jeden-obiekt"></a>
<a id="3-odczytaj-i-sprawdź-numer"></a>
<a id="4-użyj-numeru-w-select"></a>
<a id="6-wyświetl-dane-obiektu"></a>
<a id="7-uruchom-cały-program"></a>
<a id="8-ćwiczenia"></a>
<a id="ćwiczenie-1---zmień-obiekt"></a>
<a id="ćwiczenie-2---błędne-id-i-brak-obiektu"></a>
<a id="9-zapamiętaj"></a>

## Polecenie i wartość mają różne role

Dostajesz gotowe polecenie:

```sql
SELECT nazwa, panstwo, opis, plik FROM obiekty WHERE idObiekt=?
```

`?` to miejsce na wartość, nie nowa nazwa kolumny.
Nie wstawiamy tekstu z adresu do napisu polecenia.
Najpierw sprawdzamy, czy jest dodatnią liczbą, potem przekazujemy liczbę osobno.

```php
$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT);
if ($id === null) { exit("Brakuje parametru id."); }
if ($id === false || $id <= 0) { exit("Niepoprawny identyfikator."); }
```

```php
$polecenie = mysqli_prepare($polaczenie, "SELECT nazwa, panstwo, opis, plik FROM obiekty WHERE idObiekt=?");
if (!$polecenie) { mysqli_close($polaczenie); exit("Błąd przygotowania."); }
if (!mysqli_stmt_bind_param($polecenie, "i", $id) || !mysqli_stmt_execute($polecenie)) {
    mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wykonania.");
}
$wynik = mysqli_stmt_get_result($polecenie);
if ($wynik === false) { mysqli_stmt_close($polecenie); mysqli_close($polaczenie); exit("Błąd wyniku."); }
mysqli_stmt_close($polecenie);
```

`mysqli_prepare()` przygotowuje gotowe polecenie.
`mysqli_stmt_bind_param(..., "i", $id)` wiąże jedno miejsce z liczbą całkowitą.
`i` oznacza liczbę całkowitą, nie nazwę formularza.
`mysqli_stmt_execute()` uruchamia operację z bieżącą wartością.
`mysqli_stmt_get_result()` daje znany już wynik do odczytu.
Lokalny XAMPP z mysqlnd obsługuje tę funkcję.
Sprawdzenia błędów muszą poprzedzać kolejną operację.
Parametry nie zastępują oceny, czy ID pasuje do zadania.

<details markdown="1" class="lesson-solution">
<summary>Kompletny obiekt.php</summary>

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
$polecenie = mysqli_prepare($polaczenie, "SELECT nazwa, panstwo, opis, plik FROM obiekty WHERE idObiekt=?");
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
<section id="wynik"><h2><?= h($rekord["nazwa"]) ?></h2><p><?= h($rekord["panstwo"]) ?></p><p><?= h($rekord["opis"]) ?></p></section>
</body></html>
```

</details>

**Typowy błąd:** dopisywanie surowego `$_GET["id"]` do gotowego polecenia.
Drugi błąd to uznanie poprawnej liczby za dowód istnienia obiektu.

## Ćwiczenie. Cztery różne wejścia

Wejście: bez id, `?id=abc`, `?id=999`, `?id=46`.
Przed uruchomieniem rozdziel walidację, wyszukanie i prezentację.
Zaliczenie: cztery właściwe wyniki, bez ostrzeżeń PHP.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

999 jest poprawną liczbą, ale rekord nie musi istnieć.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Bez id: Brakuje parametru id.
abc: Niepoprawny identyfikator.
999: Nie znaleziono obiektu.
46: nazwa Strokkur i jego opis.
Pierwsze dwa wejścia kończą się przed połączeniem z bazą.

</details>

## Ćwiczenie. Nie poprawiaj błędnego wejścia rzutowaniem

Wejście: `?id=46abc`, `?id=0`, `?id=-1`, `?id[]=46`.
Porównaj walidację z pomysłem `(int)$_GET["id"]`.
Zaliczenie: program odrzuca wszystkie cztery, a 46abc nie otwiera Strokkur.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Rzutowanie może ukryć część błędnego napisu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Zachowaj FILTER_VALIDATE_INT i test dodatniości z pełnego programu.
46abc nie jest zapisem liczby całkowitej, a 0 i -1 nie są dodatnimi ID.
Tablica także nie jest dopuszczona; wszystkie próby dają Niepoprawny identyfikator.

</details>
