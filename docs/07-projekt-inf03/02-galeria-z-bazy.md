---
title: "Galeria zdjęć - pełny przykład"
---

<a id="lekcja-10---od-zapytania-sql-do-galerii-zdjęć"></a>

<a id="ćwiczenie-3---galeria"></a>

# Galeria zdjęć - pełny przykład

Jeżeli dopiero uczysz się tworzyć galerię z danych MariaDB, rozpocznij od materiału [Od SELECT do nazw obiektów]({{ '/07-projekt-inf03/10a-nazwy-z-bazy.html' | relative_url }}) i przejdź kolejno do materiału „Od zdjęcia do szczegółów obiektu”.

W tabeli `obiekty` są informacje o miejscach turystycznych. Kolumna `plik` zawiera nazwę zdjęcia. PHP może użyć tej nazwy w HTML. Przeglądarka pobierze wtedy obraz z odpowiedniego pliku.

**MariaDB => SELECT => PHP => HTML => zdjęcie w przeglądarce**

Znasz już większość potrzebnych instrukcji. Teraz połączysz je małymi krokami: nazwy => jedno zdjęcie => galeria => linki.

Powtórka: [Odczytywanie danych z bazy Islandia]({{ '/02-php-i-mariadb/01-odczyt-danych.html' | relative_url }}), [Cztery zapytania SQL]({{ '/03-zapytania-inf03/01-cztery-zapytania.html' | relative_url }}), [Lista danych z MariaDB]({{ '/05-php-i-html/01b-php-lista-z-bazy.html' | relative_url }}), [Rekord z MariaDB]({{ '/05-php-i-html/02b-get-rekord-z-bazy.html' | relative_url }}) i [Linki do rekordów]({{ '/05-php-i-html/02c-get-linki-do-rekordow.html' | relative_url }}).

Jeśli nie wiesz, od czego zacząć, wróć do [przewodnika planowania INF.03]({{ '/07-projekt-inf03/01-jak-zaplanowac-zadanie.html' | relative_url }}).

<a id="6-cztery-ćwiczenia-obowiązkowe"></a>
<a id="7-dwa-ćwiczenia-dodatkowe"></a>

## 1. Pobieramy nazwy obiektów

Włącz Apache i MariaDB w XAMPP. W phpMyAdmin wybierz bazę `Islandia`. Na danych z kursowego pliku `baza1.sql` wykonaj:

```sql
SELECT idObiekt, plik, nazwa
FROM obiekty
WHERE panstwo = 'Islandia'
ORDER BY idObiekt;
```

Wynik ma **9 rekordów**. Każda kolumna ma inne zadanie:

| Kolumna | Do czego jej użyjemy? | Pierwszy rekord |
| --- | --- | --- |
| `idObiekt` | Numer obiektu w linku | 46 |
| `plik` | Nazwa pliku obrazu | Strokkur.jpg |
| `nazwa` | Nazwa miejsca i opis zdjęcia | Strokkur |

`WHERE` wybiera Islandię. `ORDER BY` ustala kolejność według identyfikatora. Bez sortowania nie zakładamy określonej kolejności wyników.

<a id="ćwiczenie-2---jeden-obraz"></a>
<a id="ćwiczenie-4---tylko-wodospady"></a>
<a id="ćwiczenie-5---linki-galerii"></a>
<a id="ćwiczenie-6---podpis-pod-linkiem"></a>

### Pliki na komputerze

[Pobierz oryginalne załączniki egzaminacyjne](https://arkusze.pl/zawodowy/inf03-2026-czerwiec-egzamin-zawodowy-praktyczny-zalaczniki.zip). Rozpakuj fotografie. Umieść je obok pliku PHP, zachowując nazwy i wielkość liter.

Przykładowy folder:

```text
C:\xampp\htdocs\kurs-php\
    islandia.php
    Strokkur.jpg
    Skogafoss.jpg
    Seljalandsfoss.jpg
    maskonur.jpg
    kirkjuffel.jpg
    husavik.jpg
    hekla.jpg
    godafoss.jpg
    dettifoss.jpg
```

Kod zapisuj w VS Code jako UTF-8. Stronę uruchamiaj pod adresem `http://localhost/kurs-php/islandia.php`.

GitHub Pages wyświetla materiał dydaktyczny. Kod PHP uruchamiasz lokalnie w XAMPP. Otwarcie pliku z dysku przez `file://` nie uruchamia PHP.

<a id="ćwiczenie-1---nazwy"></a>

### Najpierw same nazwy

Zacznij od listy nazw. Dzięki temu sprawdzisz połączenie i odczyt danych przed dodaniem zdjęć. Użyj znanego wzorca z materiału „PHP i HTML - pełne opracowanie”.

Zapisz poniższy program w `islandia.php`:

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
$zapytanie = "SELECT idObiekt, plik, nazwa FROM obiekty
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
// WIDOK - początek
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    $nazwa = htmlspecialchars($rekord["nazwa"], ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
    echo "<p>" . $nazwa . "</p>";
}
// WIDOK - koniec
if ($rekord === false) {
    echo "<p>Nie udało się odczytać wszystkich danych.</p>";
}
mysqli_close($polaczenie);
?>
</body>
</html>
```

Gotowe kontrole zatrzymują program po błędzie połączenia lub zapytania. `MYSQLI_REPORT_OFF` oznacza, że sami sprawdzamy wyniki operacji. Ustawienie `utf8mb4` i zapis dokumentu w UTF-8 pozwalają wyświetlić nazwy miejsc. Konto `root` bez hasła stosujemy wyłącznie na lokalnym stanowisku XAMPP.

W bloku WIDOK pętla pobiera kolejne rekordy. Każde `echo` tworzy jeden akapit. `htmlspecialchars()` przygotowuje tekst do HTML. Zachowaj jej argumenty; nie musisz uczyć się ich ponownie. Końcowa kontrola odróżnia błąd odczytu od końca danych.

Po uruchomieniu powinieneś zobaczyć kolejno:

| Numer na stronie | Nazwa |
| --- | --- |
| 1 | Strokkur |
| 2 | Skogafoss |
| 3 | Seljalandsfoss |
| 4 | Fuglaskoðunarhús |
| 5 | kirkjuffell |
| 6 | Siedlisko wielorybów |
| 7 | Hekla |
| 8 | Godafoss |
| 9 | Dettifoss |

Jeśli nazw nie ma, zatrzymaj się na tym etapie. Sprawdź komunikat programu oraz wynik SQL w phpMyAdmin.

## 2. Wyświetlamy jedno zdjęcie

`Strokkur.jpg` w bazie jest zwykłym tekstem. Sam obraz znajduje się w pliku na dysku. Poprawna nazwa w bazie nie wystarczy, jeśli brakuje pliku zdjęcia.

Najprostszy obraz w HTML wygląda tak:

```html
<img src="Strokkur.jpg" alt="Strokkur" title="Strokkur" width="200">
```

`src` wskazuje plik. `alt` opisuje obraz, także gdy nie można go wczytać. `title` może pokazać nazwę po najechaniu. `width="200"` pozwala obejrzeć obraz w niewielkim rozmiarze bez tworzenia stylów.

Teraz użyj pierwszego rekordu zapytania. **Zastąp cały blok WIDOK** poniższym fragmentem. Nie dopisuj go po starej pętli, bo ta odczytała już wszystkie rekordy.

```php
$rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC);
if ($rekord) {
    $plik = htmlspecialchars($rekord["plik"], ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
    $nazwa = htmlspecialchars($rekord["nazwa"], ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
    echo '<img src="' . $plik . '" alt="' . $nazwa . '" title="' . $nazwa . '" width="200">';
}
```

Pobierasz jeden rekord, bez pętli. `if ($rekord)` pozwala użyć pól tylko wtedy, gdy rekord istnieje. Pole `plik` daje nazwę zdjęcia, a pole `nazwa` jego opis. Kropki łączą fragmenty HTML z wartościami.

Apostrofy otaczają tekst PHP. Cudzysłowy wewnątrz należą do atrybutów HTML. Wartości z bazy kodujemy przez `htmlspecialchars()`, aby pozostały tekstem w tych atrybutach. Korzystamy tutaj z nazw plików w niezmienionej bazie ćwiczeniowej.

Wynik: **jedno zdjęcie Strokkur**. Jedna wartość pola `plik` wskazuje jeden obraz. Po odświeżeniu zapytanie wykonuje się od początku.

## 3. Tworzymy dziewięć zdjęć

Potrafisz już pobrać rekord i wyświetlić obraz. Teraz powtórz te same instrukcje dla każdego rekordu. Zastąp blok WIDOK:

```php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    $plik = htmlspecialchars($rekord["plik"], ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
    $nazwa = htmlspecialchars($rekord["nazwa"], ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
    echo '<img src="' . $plik . '" alt="' . $nazwa . '" title="' . $nazwa . '" width="200">';
}
```

`$rekord` zawiera teraz dane bieżącego obiektu. Pierwszy ma `plik` równy `Strokkur.jpg`. Kolejny wskazuje `Skogafoss.jpg`.

Przy każdym sprawdzeniu warunku funkcja pobiera następny rekord. Dlatego pętla tworzy kolejne obrazy. Gdy rekordy się skończą, funkcja zwróci `null` i pętla się zatrzyma. Błąd odczytu zwraca `false`; obsługuje go kontrola po bloku WIDOK.

Wynik: **9 elementów img i 9 zdjęć**, jeśli pliki znajdują się we właściwym folderze. Każdy obraz ma własne `alt` i `title` z kolumny `nazwa`. Układ zdjęć zależy od szerokości okna.

## 4. Zdjęcie staje się odnośnikiem

W materiale „GET - pełne opracowanie” przekazywaliśmy numer obiektu przez GET. Przykładowy adres portalu to `obiekty.php?id=46`.

Uwaga na nazwę: w materiale „GET - pełne opracowanie” używaliśmy `obiekt.php`. W portalu egzaminacyjnym plik szczegółów nazywa się **`obiekty.php`**. Linki w tej lekcji wskazują tę drugą nazwę.

Dla jednego rekordu docelowy HTML wygląda tak:

```html
<a href="obiekty.php?id=46">
    <img src="Strokkur.jpg" alt="Strokkur" title="Strokkur" width="200">
</a>
```

Znacznik `a` otacza obraz. Dzięki temu kliknięcie zdjęcia przechodzi pod adres z `href`.

W przykładzie jednego rekordu z kroku 2, wewnątrz `if`, zamień samą instrukcję `echo` na:

```php
$idObiekt = (int)$rekord["idObiekt"];
echo '<a href="obiekty.php?id=' . $idObiekt . '">';
echo '<img src="' . $plik . '" alt="' . $nazwa . '" title="' . $nazwa . '" width="200">';
echo '</a>';
```

Identyfikator pochodzi z całkowitoliczbowej kolumny `idObiekt`. Znane `(int)` zapewnia zapis liczby w adresie. Pierwsze `echo` otwiera link, drugie tworzy obraz, a trzecie zamyka link.

Teraz zrób to dla wszystkich rekordów. Wstaw cały nowy blok WIDOK do programu z kroku 1:

```php
while ($rekord = mysqli_fetch_array($wynik, MYSQLI_ASSOC)) {
    $idObiekt = (int)$rekord["idObiekt"];
    $plik = htmlspecialchars($rekord["plik"], ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
    $nazwa = htmlspecialchars($rekord["nazwa"], ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
    echo '<a href="obiekty.php?id=' . $idObiekt . '">';
    echo '<img src="' . $plik . '" alt="' . $nazwa . '" title="' . $nazwa . '" width="200">';
    echo '</a>';
}
```

**Jeden rekord => jedno zdjęcie => jeden odnośnik z właściwym identyfikatorem.**

Strokkur prowadzi do `obiekty.php?id=46`, Skogafoss do `obiekty.php?id=47`, a Hekla do `obiekty.php?id=52`.

Plik szczegółów powstanie na następnej lekcji. Teraz sprawdzaj adres linku, nie gotowy opis obiektu. Jeśli `obiekty.php` jeszcze nie istnieje, kliknięcie zakończy się komunikatem o braku strony. Nie oznacza to błędu galerii. Wróć do `islandia.php` przyciskiem Wstecz.

## 5. Sprawdzamy działanie

| Co sprawdzam? | Oczekiwany wynik |
| --- | --- |
| Zapytanie SQL | 9 rekordów z Islandii |
| PHP w kroku 1 | 9 nazw obiektów |
| Galeria | 9 zdjęć |
| Odnośniki | Różne wartości `id`, zgodne z rekordami |
| Kliknięcie | Adres właściwego obiektu; opis wymaga pliku szczegółów |

W źródle strony zobaczysz HTML wygenerowany przez PHP. Możesz odszukać `img` i sprawdzić wartości `src`. Adres linku sprawdzisz także po najechaniu na zdjęcie.

Jeśli nazwa jest widoczna, a zdjęcia brakuje, sprawdź plik obrazu i ścieżkę. Porównaj wielkość liter. Nie zaczynaj od zmiany zapytania SQL.

Jeśli widzisz tylko jedno zdjęcie, sprawdź, czy używasz pętli z kroku 3 lub 4. Jeśli nie ma żadnych danych, wróć do kroku 1. Pusty wynik nie wykona ciała pętli ani razu.

## 8. Co już potrafisz?

Umiesz przejść od wyniku SELECT do nazw, obrazów i linków. Wiesz, że nazwa zdjęcia w bazie i plik obrazu to dwie różne rzeczy. Jedna iteracja pętli zamienia jeden rekord w jeden element galerii.

Identyfikator z linku wykorzystasz do pokazania szczegółów miejsca w materiale [Od zdjęcia do szczegółów obiektu]({{ '/07-projekt-inf03/10e-strona-szczegolow.html' | relative_url }}). Pomoc dotycząca wyglądu strony jest w [materiałach dodatkowych HTML i CSS]({{ '/06-html-css-dodatkowe/index.html' | relative_url }}).

## Pierwsza samodzielna próba

[Otwórz pierwszą próbę w lekcji podstawowej]({{ '/07-projekt-inf03/10c-galeria-w-petli.html' | relative_url }}).
Tam otrzymasz konkretny plik startowy, zachowanie do uzyskania i kontrolę wyniku.
Wróć do tego opracowania, jeżeli potrzebujesz obejrzeć pokaz jeszcze raz.

## Zastosuj w innym przypadku

[Wykonaj zadanie zastosowania]({{ '/07-projekt-inf03/10d-zdjecia-jako-linki.html' | relative_url }}).
To dalsza decyzja w tym samym mechanizmie, a nie nowy zestaw do zaliczenia przez zmianę nazw.
Nie liczymy tych odwołań jako kolejnych ćwiczeń.
