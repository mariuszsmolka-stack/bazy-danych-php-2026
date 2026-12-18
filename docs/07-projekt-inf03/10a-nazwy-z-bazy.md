---
title: "Od SELECT do nazw obiektów"
---

<a id="lekcja-10a---od-select-do-nazw-obiektów"></a>

# Od SELECT do nazw obiektów

To materiał uzupełniający zachowany pod dotychczasowym adresem.
Pełna kolejność pracy jest w [ścieżce PHP do INF.03]({{ '/12-php-inf03/' | relative_url }}).


Znasz już `SELECT` z materiału [Odczytywanie danych z bazy Islandia]({{ '/02-php-i-mariadb/01-odczyt-danych.html' | relative_url }}). W materiale [Wykonanie zapytań SQL w PHP]({{ '/03-zapytania-inf03/02-wyniki-zapytan-w-php.html' | relative_url }}) łączyłeś PHP z bazą MariaDB. W materiale [Lista danych z MariaDB]({{ '/05-php-i-html/01b-php-lista-z-bazy.html' | relative_url }}) używałeś pętli `while` do wyświetlania rekordów.

Teraz połączysz te umiejętności. Z tabeli `obiekty` pokażesz na stronie dziewięć nazw miejsc z Islandii. Jeśli trudno Ci zacząć, zajrzyj do [przewodnika planowania pracy]({{ '/07-projekt-inf03/01-jak-zaplanowac-zadanie.html' | relative_url }}).

**SELECT wybiera rekordy => PHP pobiera je kolejno => pętla tworzy akapity HTML => przeglądarka pokazuje nazwy.**

<a id="spróbuj-sam"></a>
<a id="ćwiczenie-1---dziewięć-akapitów"></a>
<a id="ćwiczenie-2---cztery-wodospady"></a>

## Najpierw zobacz wynik w phpMyAdmin

Uruchom MariaDB w XAMPP. W phpMyAdmin otwórz bazę `Islandia` i wykonaj zapytanie:

```sql
SELECT nazwa
FROM obiekty
WHERE panstwo = 'Islandia'
ORDER BY idObiekt;
```

`WHERE` wybiera obiekty Islandii. `ORDER BY idObiekt` ustala ich kolejność. Wynik zawiera **9 rekordów**. Pierwsza nazwa to **Strokkur**, a ostatnia to **Dettifoss**. Sprawdź je w tabeli wyników, zanim przejdziesz do PHP.

Każdy rekord zawiera jedną nazwę. PHP będzie pobierać rekordy z tego samego wyniku po kolei.

## Zbuduj stronę z nazwami

Włącz Apache w XAMPP. W VS Code zapisz plik jako `C:\xampp\htdocs\kurs-php\islandia.php`. Otwórz `http://localhost/kurs-php/islandia.php`.

Program używa tego samego zapytania co phpMyAdmin. Konto `root` bez hasła dotyczy wyłącznie lokalnego stanowiska XAMPP, jeśli tak je skonfigurowano.

<details class="lesson-hint" markdown="1">
<summary>Pełny program islandia.php</summary>

```php
<?php
mysqli_report(MYSQLI_REPORT_OFF);
$polaczenie = mysqli_connect("localhost", "root", "", "Islandia");
if (!$polaczenie) {
    exit("Nie udało się połączyć z bazą.");
}
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Nie udało się ustawić kodowania.");
}
$zapytanie = "SELECT nazwa FROM obiekty
WHERE panstwo = 'Islandia' ORDER BY idObiekt;";
$wynik = mysqli_query($polaczenie, $zapytanie);
if (!$wynik) {
    mysqli_close($polaczenie);
    exit("Nie udało się wykonać zapytania.");
}
?>
<!doctype html>
<html lang="pl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Obiekty Islandii</title>
</head>
<body>
<h1>Obiekty Islandii</h1>
<?php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    $nazwa = htmlspecialchars($rekord["nazwa"], ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
    echo "<p>" . $nazwa . "</p>";
}
if ($rekord === false) {
    echo "<p>Nie udało się odczytać wszystkich danych.</p>";
}
mysqli_close($polaczenie);
?>
</body>
</html>
```

</details>

Połączenie i zapytanie są sprawdzane przed wyświetleniem strony. Jeśli coś się nie uda, program pokaże komunikat. Po odczytaniu danych zamyka połączenie.

Skup się na tej pętli z programu:

```php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    $nazwa = htmlspecialchars($rekord["nazwa"], ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
    echo "<p>" . $nazwa . "</p>";
}
```

`mysqli_fetch_array()` pobiera kolejny rekord. Jego nazwa trafia do zmiennej `$nazwa`. `htmlspecialchars()` to znany już sposób bezpiecznego wyświetlania tekstu. `echo` tworzy jeden akapit z tą nazwą. Potem pętla wraca po następny rekord. Gdy rekordy się skończą, pętla się zatrzyma.

**Jeden rekord => jeden akapit.** Dziewięć rekordów daje dziewięć akapitów.

## Sprawdź wynik

Na stronie powinno być dziewięć nazw. Pierwsza to **Strokkur**, ostatnia to **Dettifoss**. Porównaj je z wynikiem w phpMyAdmin.

Jeśli `SELECT` wybierze mniej rekordów, strona pokaże mniej akapitów. Nie trzeba zmieniać pętli. Jeśli strona nie pokazuje nazw, najpierw sprawdź wynik zapytania w phpMyAdmin, a potem komunikat programu.

## Przejdź do samodzielnej pracy


## Pierwsza samodzielna próba

[Otwórz pierwszą próbę w lekcji podstawowej]({{ '/05-php-i-html/01b-php-lista-z-bazy.html' | relative_url }}).
Tam otrzymasz konkretny plik startowy, zachowanie do uzyskania i kontrolę wyniku.
Wróć do tego opracowania, jeżeli potrzebujesz obejrzeć pokaz jeszcze raz.

## Zastosuj w innym przypadku

[Wykonaj zadanie zastosowania]({{ '/07-projekt-inf03/10c-galeria-w-petli.html' | relative_url }}).
To dalsza decyzja w tym samym mechanizmie, a nie nowy zestaw do zaliczenia przez zmianę nazw.
Nie liczymy tych odwołań jako kolejnych ćwiczeń.
