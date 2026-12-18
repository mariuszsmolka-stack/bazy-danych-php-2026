---
title: "Zdjęcie jako link do obiektu"
---

<a id="lekcja-10d---zdjęcie-jako-link-do-obiektu"></a>

# Zdjęcie jako link do obiektu

W materiale [Galeria zdjęć z pętli]({{ '/07-projekt-inf03/10c-galeria-w-petli.html' | relative_url }}) pętla utworzyła dziewięć zdjęć. Teraz każde zdjęcie będzie linkiem do strony wybranego obiektu. Numer po `id=` pochodzi z tego samego rekordu co zdjęcie.

**Z jednego rekordu pobierasz zdjęcie i ID potrzebne do jego linku.**

| Obiekt | Adres strony po kliknięciu zdjęcia |
| --- | --- |
| Strokkur | `obiekty.php?id=46` |
| Skogafoss | `obiekty.php?id=47` |
| Hekla | `obiekty.php?id=52` |

W materiale [Rekord z MariaDB]({{ '/05-php-i-html/02b-get-rekord-z-bazy.html' | relative_url }}) parametr `id` wybierał rekord, a w materiale [Linki do rekordów]({{ '/05-php-i-html/02c-get-linki-do-rekordow.html' | relative_url }}) tworzyliśmy linki do rekordów. W tamtych przykładach plik szczegółów nazywał się `obiekt.php`; w portalu używamy nazwy `obiekty.php`.

## Zobacz jeden zwykły link

```html
<a href="obiekty.php?id=46">
    <img src="Strokkur.jpg" alt="Strokkur">
</a>
```

`a` tworzy odnośnik, a `href` podaje jego adres. W środku jest `img`, więc kliknięcie zdjęcia otworzy wskazany adres. Każdy obiekt potrzebuje innej liczby po `id=`.

## Dodaj numer obiektu do zapytania

W bazie `Islandia` wykonaj w phpMyAdmin:

```sql
SELECT idObiekt, nazwa, plik
FROM obiekty
WHERE panstwo = 'Islandia'
ORDER BY idObiekt;
```

Wynik nadal ma **9 rekordów**. Do znanych kolumn `nazwa` i `plik` dodaliśmy `idObiekt`. Sprawdź w wynikach numery 46, 47 i 52.

Otwórz lokalny `islandia.php` z materiału „Galeria zdjęć z pętli”. Jeśli po ćwiczeniu wyświetlasz tylko wodospady lub używasz odwrotnego sortowania, teraz wróć do zapytania powyżej. Zmień przypisanie do `$zapytanie`:

```php
$zapytanie = "SELECT idObiekt, nazwa, plik FROM obiekty
WHERE panstwo = 'Islandia' ORDER BY idObiekt;";
```

Zachowaj lokalne zdjęcia obok `islandia.php` w `C:\xampp\htdocs\kurs-php\`. Jeśli ich brakuje, [pobierz oryginalne załączniki egzaminacyjne](https://arkusze.pl/zawodowy/inf03-2026-czerwiec-egzamin-zawodowy-praktyczny-zalaczniki.zip) i rozpakuj je do tego folderu.

## Otocz znany obraz linkiem

Pozostaw pętlę z materiału „Galeria zdjęć z pętli”. Dodaj w niej tylko te trzy instrukcje:

```php
$idObiekt = (int)$rekord["idObiekt"];
echo '<a href="obiekty.php?id=' . $idObiekt . '">';
echo '</a>';
```

Pierwszą linię wstaw na początku pętli. `(int)` zapisuje identyfikator jako liczbę całkowitą. Drugą linię umieść **przed** dotychczasowym `echo` tworzącym `img`. Trzecią umieść **po** nim. Otwarty i zamknięty znacznik `a` obejmą wtedy jedno zdjęcie.

W każdej iteracji `$idObiekt` pochodzi z bieżącego rekordu. Nie wpisujesz dziewięciu numerów ręcznie. Kod pętli pozostaje ten sam dla wszystkich zdjęć. Zachowaj też sprawdzenie błędu odczytu po pętli.

## Sprawdź adresy

Otwórz `http://localhost/kurs-php/islandia.php`. Powinieneś zobaczyć dziewięć zdjęć. Najedź kolejno na Strokkur, Skogafoss i Heklę. Sprawdź adresy `obiekty.php?id=46`, `obiekty.php?id=47` i `obiekty.php?id=52`. Możesz też obejrzeć `href` w źródle wygenerowanej strony.

Na razie sprawdzamy adres linku. Plik `obiekty.php` nie musi jeszcze istnieć. Po kliknięciu przeglądarka może pokazać błąd 404. Nie oznacza to błędu w utworzeniu linku.

Jeśli zapytanie nie zwróci rekordów, pętla nie utworzy żadnego zdjęcia ani linku. Nie trzeba do tego zmieniać programu.

Pełny program po dodaniu linków możesz rozwinąć tutaj:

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
$zapytanie = "SELECT idObiekt, nazwa, plik FROM obiekty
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
    $idObiekt = (int)$rekord["idObiekt"];
    $plik = htmlspecialchars($rekord["plik"], ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
    $nazwa = htmlspecialchars($rekord["nazwa"], ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
    echo '<a href="obiekty.php?id=' . $idObiekt . '">';
    echo '<img src="' . $plik . '" alt="' . $nazwa . '" title="' . $nazwa . '" width="200">';
    echo '</a>';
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

Konto `root` bez hasła stosuj wyłącznie na lokalnym, izolowanym stanowisku XAMPP, jeśli tak jest skonfigurowane.

## Spróbuj sam

<a id="ćwiczenie-2---tylko-wodospady"></a>

### Ćwiczenie 1 - który obiekt?

Przewidź adres zdjęcia Strokkur, Skogafoss i Hekli. Potem sprawdź je na stronie. Wyjaśnij, dlaczego po `id=` widzisz za każdym razem inną liczbę.

<details class="lesson-hint" markdown="1">
<summary>Podpowiedź - ćwiczenie 1</summary>

Odszukaj `idObiekt` tych trzech rekordów w wyniku zapytania. Pętla używa numeru bieżącego rekordu.

</details>

<details class="lesson-hint" markdown="1">
<summary>Rozwiązanie - ćwiczenie 1</summary>

Strokkur: `obiekty.php?id=46`, Skogafoss: `obiekty.php?id=47`, Hekla: `obiekty.php?id=52`. Każdy rekord ma własny `idObiekt`, więc każdy obraz dostaje właściwy adres.

</details>

### Ćwiczenie 2 - pozycja na stronie to nie ID

W kopii pełnego `islandia.php` ktoś przed pętlą ustawił `$pozycja = 0;`.
Na początku każdego przebiegu zamiast odczytu ID z rekordu dopisał:

```php
$pozycja++;
$idObiekt = $pozycja;
```

Reszta pętli nadal poprawnie wybiera zdjęcie i nazwę z rekordu.
Przewidź adres pierwszego i ostatniego linku, potem obejrzyj href w wygenerowanym HTML.
Czy numer miejsca w galerii wskazuje ten sam obiekt co jego klucz w bazie?
Napraw przypisanie ID i sprawdź adresy Strokkur, Skogafoss oraz Hekli.
Warunek zaliczenia: po zmianie sortowania zdjęcie nadal prowadzi do swojego obiektu, a nie do numeru pozycji.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź rzeczywiste idObiekt w wyniku SELECT. Sortowanie może zmienić pozycję rekordu, ale nie jego klucz.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Błędna wersja tworzy adresy od `obiekty.php?id=1` do `obiekty.php?id=9`.
Rekordy Islandii mają tu ID od 46 do 54, więc poprawne zdjęcia dostały niewłaściwe odsyłacze.
Zamiast przypisania z licznika użyj:

```php
$idObiekt = (int)$rekord["idObiekt"];
```

Usuń niepotrzebny licznik i jego zwiększanie; reszta pełnego programu zostaje bez zmian.
Strokkur prowadzi do `id=46`, Skogafoss do `id=47`, a Hekla do `id=52`.
Po odwróceniu sortowania pierwsze zdjęcie Dettifoss ma `id=54`, a nie `id=1`.
ID pochodzi z tego samego rekordu co zdjęcie, dlatego ich związek nie zależy od miejsca w galerii.

</details>
