---
title: "SQL w szkolnej bazie - 30 zadań"
mermaid: true
---

<a id="zbiór-zadań-4---30-ćwiczeń-sql-na-bazie-uczniowie_zs5"></a>

# SQL w szkolnej bazie - 30 zadań

<link rel="stylesheet" href="{{ '/assets/css/sql-exercises.css' | relative_url }}">

Ćwiczysz na fikcyjnym planie szkoły przy ulicy Ogrodowej w Wałbrzychu.

Każde zadanie wykonasz niezależnie na świeżym imporcie, bez wykonywania wcześniejszych zadań.

Wszystkie zadania służą do odczytu danych, więc nie zmieniaj tabel ani zapisanych wierszy.

Najpierw spróbuj samodzielnie, a dopiero później otwórz podpowiedź lub rozwiązanie.

Otwarcie rozwiązania oznaczy zadanie na czerwono jako „Podejrzano rozwiązanie”, także po zamknięciu bloku i ponownym wejściu na stronę w tej przeglądarce.

Sama podpowiedź nie nadaje tego oznaczenia.

## Przygotuj bazę do ćwiczeń

W phpMyAdmin wybierz **Nowa => wpisz `uczniowie_ZS5_cwiczenia` => wybierz `utf8mb4_polish_ci` => Utwórz**.

W lewym panelu kliknij tę pustą bazę, a potem wybierz **Import**.

[Pobierz kompletną bazę uczniowie_ZS5-cwiczenia-select.sql]({{ '/assets/downloads/uczniowie_ZS5-cwiczenia-select.sql' | relative_url }}).

Wskaż pobrany plik, ustaw kodowanie **UTF-8** i wykonaj import jeden raz.

Plik jest zapisany w UTF-8 bez BOM i zawiera strukturę oraz dane, więc nie importuj później dodatkowych plików z wcześniejszych lekcji.

Jeśli baza już zawiera te tabele, sprawdź jej zawartość zamiast importować ponownie lub kasować bazę.

Przed odczytami sprawdź w panelu phpMyAdmin, czy nadal wybrana jest `uczniowie_ZS5_cwiczenia`.

W jej zakładce **SQL** wykonaj odczyt kontrolny.

`liczba_wierszy` poniżej jest nazwą wyniku liczenia nadaną przez `AS`, a nie kolumną w tabeli:

```sql
SELECT COUNT(*) AS liczba_wierszy FROM klasy;
SELECT COUNT(*) AS liczba_wierszy FROM sale;
SELECT COUNT(*) AS liczba_wierszy FROM przedmioty;
SELECT COUNT(*) AS liczba_wierszy FROM uczniowie;
SELECT COUNT(*) AS liczba_wierszy FROM zajecia;
```
Oczekujesz kolejno **6, 6, 6, 30, 40**.

W **uczniowie => Przeglądaj** sprawdź też zapis polskich liter, na przykład w danych Łukasza Lisa i Zofii Łoś.

Tabele i relacje są takie same jak w [projekcie bazy]({{ '/10-projekt-bazy/01-uczniowie-zs5.html' | relative_url }}), ale ten plik zawiera większy zestaw danych przeznaczony do zadań.

Identyfikatory nadaje baza, a rozwiązania odczytują opisy przez relacje zamiast zakładać konkretne numery ID.

## Dwa okresy planu

W całym zbiorze używamy tych samych nazw okresów:

| Okres | Pierwsza data | Ostatnia data | Granice |
| --- | --- | --- | --- |
| A | 2026-12-01 | 2026-12-04 | Obie daty wchodzą do okresu |
| B | 2026-12-07 | 2026-12-11 | Obie daty wchodzą do okresu |

<figure class="lesson-diagram">
<pre class="mermaid-source" hidden>
flowchart TB
    A["A: 1-4 grudnia 2026"] --> P["5-6 grudnia: poza oboma okresami"]
    P --> B["B: 7-11 grudnia 2026"]
</pre>
<p class="diagram-fallback">Okres A obejmuje 1-4 grudnia, a okres B 7-11 grudnia.<br>Daty 5-6 grudnia nie należą do żadnego z tych okresów.</p>
<figcaption>Granice okresów dotyczą dat, a pora rozpoczęcia jest osobnym warunkiem.</figcaption>
</figure>
## Spis sześciu bloków

- [Blok 1 - WHERE, zadania 01-05](#blok-where).
- [Blok 2 - GROUP BY, zadania 06-10](#blok-group-by).
- [Blok 3 - HAVING, zadania 11-15](#blok-having).
- [Blok 4 - LEFT JOIN, zadania 16-20](#blok-left-join).
- [Blok 5 - UNION i UNION ALL, zadania 21-25](#blok-union).
- [Blok 6 - zadania mieszane, zadania 26-30](#blok-mieszane).

## Nazwy kolumn w zadaniach

Używamy dokładnie tych tabel i kolumn, które znajdują się w pobranym pliku:

| Tabela | Kolumny zapisane w bazie |
| --- | --- |
| `klasy` | `id_klasy`, `oznaczenie` |
| `uczniowie` | `id_ucznia`, `imie`, `nazwisko`, `id_klasy` |
| `sale` | `id_sali`, `numer_sali` |
| `przedmioty` | `id_przedmiotu`, `nazwa` |
| `zajecia` | `id_zajec`, `id_klasy`, `id_sali`, `id_przedmiotu`, `data_zajec`, `godzina_rozpoczecia` |

Zapis `klasy.oznaczenie` oznacza kolumnę `oznaczenie` z tabeli `klasy`.

W rozwiązaniach zapisujemy pełne nazwy tabel, bez skrótów.

Liczniki, etykiety okresu i nagłówki wspólnej listy są tworzone przez zapytanie, więc nie szukaj ich jako dodatkowych kolumn w strukturze.

Na przykład:

```sql
SELECT COUNT(*) AS liczba_uczniow FROM uczniowie;
```

`COUNT(*)` liczy wiersze, a `AS liczba_uczniow` nadaje nazwę kolumnie tego wyniku.

Nie dodaje to kolumny do tabeli `uczniowie`.

W każdym zadaniu wskazujemy osobno kolumny z bazy i wartości, które trzeba obliczyć lub dopisać do wyniku.

<a id="blok-where"></a>

## Blok 1 - WHERE

<section class="sql-exercise" data-exercise-id="01" markdown="1">

### Zadanie 01 - Pierwszy tydzień

Sekretariat przygotowuje plan pierwszego z dwóch okresów.

Wypisz spotkania od **1 do 4 grudnia 2026 włącznie**, z obiema datami granicznymi.

Kolumny z bazy: `zajecia.data_zajec`, `zajecia.godzina_rozpoczecia`, `klasy.oznaczenie`, `przedmioty.nazwa`, `sale.numer_sali`.

Sortuj rosnąco według daty, godziny, klasy, przedmiotu i sali.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 01</summary>

Wybierasz wiersze po dacie, a nazwy odczytujesz z połączonych słowników.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="01">
<summary>Rozwiązanie - zadanie 01</summary>

```sql
SELECT zajecia.data_zajec, zajecia.godzina_rozpoczecia,
       klasy.oznaczenie, przedmioty.nazwa, sale.numer_sali
FROM zajecia
INNER JOIN klasy ON zajecia.id_klasy = klasy.id_klasy
INNER JOIN sale ON zajecia.id_sali = sale.id_sali
INNER JOIN przedmioty ON zajecia.id_przedmiotu = przedmioty.id_przedmiotu
WHERE zajecia.data_zajec BETWEEN '2026-12-01' AND '2026-12-04'
ORDER BY zajecia.data_zajec, zajecia.godzina_rozpoczecia, klasy.oznaczenie, przedmioty.nazwa, sale.numer_sali;
```

**Kontrola: 18 wierszy.**

Poniżej pierwsze trzy i ostatni wiersz uporządkowanego wyniku, czyli fragment do porównania.

| `data_zajec` | `godzina_rozpoczecia` | `oznaczenie` | `nazwa` | `numer_sali` |
| --- | --- | --- | --- | --- |
| 2026-12-01 | 08:00:00 | 3TI | Bazy danych | 205 |
| 2026-12-01 | 08:55:00 | 3TI | Programowanie obiektowe | 32 |
| 2026-12-01 | 11:00:00 | 3TI | Sieci komputerowe | 101 |
| 2026-12-04 | 11:40:00 | 4TI | Bazy danych | 32A |

`BETWEEN` obejmuje obie granice, więc zajęcia z 1 i 4 grudnia zostają w raporcie.

</details>

</section>

<section class="sql-exercise" data-exercise-id="02" markdown="1">

### Zadanie 02 - Poranne zajęcia

Chcesz sprawdzić, które spotkania zaczynają się przed poranną odprawą.

W całym planie wybierz zajęcia rozpoczynające się **przed `09:00:00`**, bez zajęć dokładnie o dziewiątej.

Kolumny z bazy: `zajecia.data_zajec`, `zajecia.godzina_rozpoczecia`, `klasy.oznaczenie`, `przedmioty.nazwa`, `sale.numer_sali`.

Sortuj rosnąco według daty, godziny, klasy, przedmiotu i sali.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 02</summary>

Sprawdź różnicę między znakami `<` i `<=`.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="02">
<summary>Rozwiązanie - zadanie 02</summary>

```sql
SELECT zajecia.data_zajec, zajecia.godzina_rozpoczecia,
       klasy.oznaczenie, przedmioty.nazwa, sale.numer_sali
FROM zajecia
INNER JOIN klasy ON zajecia.id_klasy = klasy.id_klasy
INNER JOIN sale ON zajecia.id_sali = sale.id_sali
INNER JOIN przedmioty ON zajecia.id_przedmiotu = przedmioty.id_przedmiotu
WHERE zajecia.godzina_rozpoczecia < '09:00:00'
ORDER BY zajecia.data_zajec, zajecia.godzina_rozpoczecia, klasy.oznaczenie, przedmioty.nazwa, sale.numer_sali;
```

**Kontrola: 17 wierszy.**

Poniżej pierwsze trzy i ostatni wiersz uporządkowanego wyniku, czyli fragment do porównania.

| `data_zajec` | `godzina_rozpoczecia` | `oznaczenie` | `nazwa` | `numer_sali` |
| --- | --- | --- | --- | --- |
| 2026-12-01 | 08:00:00 | 3TI | Bazy danych | 205 |
| 2026-12-01 | 08:55:00 | 3TI | Programowanie obiektowe | 32 |
| 2026-12-02 | 08:00:00 | 2TI | Aplikacje mobilne | 32A |
| 2026-12-11 | 08:00:00 | 4TP | Programowanie obiektowe | 204 |

Warunek `<` odrzuca równość, a wszystkie kolumny opisowe pochodzą ze słowników.

Żaden wynik nie może mieć godziny `09:00:00`, choć takie spotkania istnieją w danych.

</details>

</section>

<section class="sql-exercise" data-exercise-id="03" markdown="1">

### Zadanie 03 - Sale z literą

Nie każda etykieta z drzwi jest liczbą.

Znajdź w słowniku sal oznaczenia kończące się literą `A`, również wtedy, gdy sala nie ma zajęć.

Kolumna z bazy: `sale.numer_sali`.

Sortuj oznaczenia rosnąco jako tekst.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 03</summary>

Wzorzec ma dopuścić dowolny początek, ale wymagać `A` na końcu.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="03">
<summary>Rozwiązanie - zadanie 03</summary>

```sql
SELECT sale.numer_sali FROM sale WHERE sale.numer_sali LIKE '%A' ORDER BY sale.numer_sali;
```

**Kontrola: 2 wiersze.**

| `numer_sali` |
| --- |
| 105A |
| 32A |

`LIKE` porównuje tekst do wzorca, a `%` zastępuje dowolny początek etykiety.

`32A` i `105A` są etykietami, więc typ tekstowy zachowuje literę i nie służy tu do obliczeń.

</details>

</section>

<section class="sql-exercise" data-exercise-id="04" markdown="1">

### Zadanie 04 - Dwa dni, jedna godzina graniczna

Wybierasz poranne spotkania z dwóch dni organizacyjnych.

Wypisz zajęcia z **1 grudnia lub 7 grudnia 2026**, ale w obu dniach tylko te rozpoczynające się przed `09:00:00`.

W warunku zastosuj `AND` oraz `OR`, aby pokazać rolę nawiasów.

Kolumny z bazy: `zajecia.data_zajec`, `zajecia.godzina_rozpoczecia`, `klasy.oznaczenie`, `przedmioty.nazwa`, `sale.numer_sali`.

Sortuj rosnąco według daty, godziny, klasy, przedmiotu i sali.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 04</summary>

Najpierw obejmij nawiasem wybór dwóch dni, a potem dołącz wspólne ograniczenie godziny.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="04">
<summary>Rozwiązanie - zadanie 04</summary>

```sql
SELECT zajecia.data_zajec, zajecia.godzina_rozpoczecia,
       klasy.oznaczenie, przedmioty.nazwa, sale.numer_sali
FROM zajecia
INNER JOIN klasy ON zajecia.id_klasy = klasy.id_klasy
INNER JOIN sale ON zajecia.id_sali = sale.id_sali
INNER JOIN przedmioty ON zajecia.id_przedmiotu = przedmioty.id_przedmiotu
WHERE (zajecia.data_zajec = '2026-12-01' OR zajecia.data_zajec = '2026-12-07')
  AND zajecia.godzina_rozpoczecia < '09:00:00'
ORDER BY zajecia.data_zajec, zajecia.godzina_rozpoczecia, klasy.oznaczenie, przedmioty.nazwa, sale.numer_sali;
```

**Kontrola: 5 wierszy.**

| `data_zajec` | `godzina_rozpoczecia` | `oznaczenie` | `nazwa` | `numer_sali` |
| --- | --- | --- | --- | --- |
| 2026-12-01 | 08:00:00 | 3TI | Bazy danych | 205 |
| 2026-12-01 | 08:55:00 | 3TI | Programowanie obiektowe | 32 |
| 2026-12-07 | 08:00:00 | 3TI | Bazy danych | 205 |
| 2026-12-07 | 08:00:00 | 3TP | Aplikacje mobilne | 204 |
| 2026-12-07 | 08:30:00 | 4TI | Testowanie aplikacji | 32 |

Nawias sprawia, że granica godziny dotyczy obu wybranych dat.

Bez nawiasów zapis `data = ... OR data = ... AND godzina < ...` przepuściłby wszystkie zajęcia pierwszego dnia.

</details>

</section>

<section class="sql-exercise" data-exercise-id="05" markdown="1">

### Zadanie 05 - Plan bez wybranych sal

Dwie sale są poza zakresem twojego raportu.

Wypisz spotkania z okresu **B: 7-11 grudnia włącznie**, które nie odbywają się ani w `205`, ani w `32`.

Kolumny z bazy: `zajecia.data_zajec`, `zajecia.godzina_rozpoczecia`, `klasy.oznaczenie`, `przedmioty.nazwa`, `sale.numer_sali`.

Sortuj rosnąco według daty, godziny, klasy, przedmiotu i sali.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 05</summary>

Wyklucz etykiety sal, zamiast wpisywać ich identyfikatory.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="05">
<summary>Rozwiązanie - zadanie 05</summary>

```sql
SELECT zajecia.data_zajec, zajecia.godzina_rozpoczecia,
       klasy.oznaczenie, przedmioty.nazwa, sale.numer_sali
FROM zajecia
INNER JOIN klasy ON zajecia.id_klasy = klasy.id_klasy
INNER JOIN sale ON zajecia.id_sali = sale.id_sali
INNER JOIN przedmioty ON zajecia.id_przedmiotu = przedmioty.id_przedmiotu
WHERE zajecia.data_zajec BETWEEN '2026-12-07' AND '2026-12-11'
  AND sale.numer_sali NOT IN ('205', '32')
ORDER BY zajecia.data_zajec, zajecia.godzina_rozpoczecia, klasy.oznaczenie, przedmioty.nazwa, sale.numer_sali;
```

**Kontrola: 13 wierszy.**

Poniżej pierwsze trzy i ostatni wiersz uporządkowanego wyniku, czyli fragment do porównania.

| `data_zajec` | `godzina_rozpoczecia` | `oznaczenie` | `nazwa` | `numer_sali` |
| --- | --- | --- | --- | --- |
| 2026-12-07 | 08:00:00 | 3TP | Aplikacje mobilne | 204 |
| 2026-12-07 | 09:00:00 | 3TI | Programowanie obiektowe | 204 |
| 2026-12-07 | 10:00:00 | 2TI | Aplikacje mobilne | 32A |
| 2026-12-11 | 12:00:00 | 4TP | Testowanie aplikacji | 32A |

`NOT IN` sprawdza numer z drzwi, a filtr daty ogranicza raport do okresu B.

</details>

</section>

[Wróć do spisu bloków](#spis-sześciu-bloków).

<a id="blok-group-by"></a>

## Blok 2 - GROUP BY

<figure class="lesson-diagram">
<pre class="mermaid-source" hidden>
flowchart TB
    W["Wiersze pasujące do WHERE"] --> G["GROUP BY: osobne grupy"]
    G --> L["COUNT, MIN, MAX lub SUM w każdej grupie"]
    L --> H["HAVING: wybór całych grup"]
</pre>
<p class="diagram-fallback">Najpierw wybierasz wiersze, potem budujesz grupy i obliczasz ich wyniki.<br>Dopiero potem możesz wybrać grupy spełniające próg.</p>
<figcaption>Warunek pojedynczego wiersza i warunek całej grupy działają na różnych etapach.</figcaption>
</figure>

<section class="sql-exercise" data-exercise-id="06" markdown="1">

### Zadanie 06 - Liczebność klas

Przygotowujesz zestawienie klas, do których zapisano uczniów.

Dla każdej klasy mającej uczniów podaj ich liczbę.

Pokaż `klasy.oznaczenie` i policzoną liczbę uczniów danej klasy.

Wynik liczenia nazwij `liczba_uczniow`, używając `AS`, ponieważ nie jest to kolumna zapisana w tabeli.

Sortuj według oznaczenia klasy rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 06</summary>

Połącz osoby z klasami i zbuduj jedną grupę dla każdej klasy.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="06">
<summary>Rozwiązanie - zadanie 06</summary>

```sql
SELECT klasy.oznaczenie, COUNT(uczniowie.id_ucznia) AS liczba_uczniow
FROM klasy
INNER JOIN uczniowie ON klasy.id_klasy = uczniowie.id_klasy
GROUP BY klasy.oznaczenie
ORDER BY klasy.oznaczenie;
```

**Kontrola: 5 wierszy.**

| `oznaczenie` | `liczba_uczniow` |
| --- | --- |
| 2TI | 5 |
| 2TP | 4 |
| 3TI | 8 |
| 3TP | 6 |
| 4TI | 7 |

Każdy wiersz ucznia należy do jednej grupy, więc liczymy jego klucz główny.

</details>

</section>

<section class="sql-exercise" data-exercise-id="07" markdown="1">

### Zadanie 07 - Ile różnych sal?

Przedmiot może wracać wiele razy do tej samej sali.

Dla każdego przedmiotu mającego zajęcia policz **różne wykorzystywane sale** w całym planie.

Pokaż `przedmioty.nazwa` i policzoną liczbę różnych sal danego przedmiotu.

Wskazanie sali pochodzi z `zajecia.id_sali`, a wynik liczenia nazwij `liczba_sal`.

Sortuj według nazwy przedmiotu rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 07</summary>

Liczenie wszystkich wierszy zajęć nie jest liczeniem różnych sal.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="07">
<summary>Rozwiązanie - zadanie 07</summary>

```sql
SELECT przedmioty.nazwa, COUNT(DISTINCT zajecia.id_sali) AS liczba_sal
FROM przedmioty
INNER JOIN zajecia ON przedmioty.id_przedmiotu = zajecia.id_przedmiotu
GROUP BY przedmioty.nazwa
ORDER BY przedmioty.nazwa;
```

**Kontrola: 5 wierszy.**

| `nazwa` | `liczba_sal` |
| --- | --- |
| Aplikacje mobilne | 3 |
| Bazy danych | 4 |
| Programowanie obiektowe | 4 |
| Sieci komputerowe | 1 |
| Testowanie aplikacji | 4 |

`DISTINCT` wewnątrz `COUNT` usuwa powtórzenia identyfikatora sali w obrębie przedmiotu.

</details>

</section>

<section class="sql-exercise" data-exercise-id="08" markdown="1">

### Zadanie 08 - Pierwsze i ostatnie zajęcia

Szukasz godzin otwierających i zamykających plan każdego dnia.

Dla każdego dnia obecnego w planie podaj najwcześniejszą i najpóźniejszą godzinę rozpoczęcia.

Pokaż `zajecia.data_zajec` oraz najwcześniejszą i najpóźniejszą wartość `zajecia.godzina_rozpoczecia` dla tej daty.

Wyniki obliczeń nazwij `pierwsza_godzina` i `ostatnia_godzina`.

Sortuj chronologicznie według daty.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 08</summary>

Jedna grupa ma obejmować wszystkie spotkania z tej samej daty.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="08">
<summary>Rozwiązanie - zadanie 08</summary>

```sql
SELECT zajecia.data_zajec, MIN(zajecia.godzina_rozpoczecia) AS pierwsza_godzina,
       MAX(zajecia.godzina_rozpoczecia) AS ostatnia_godzina
FROM zajecia
GROUP BY zajecia.data_zajec
ORDER BY zajecia.data_zajec;
```

**Kontrola: 9 wierszy.**

| `data_zajec` | `pierwsza_godzina` | `ostatnia_godzina` |
| --- | --- | --- |
| 2026-12-01 | 08:00:00 | 11:45:00 |
| 2026-12-02 | 08:00:00 | 11:30:00 |
| 2026-12-03 | 08:00:00 | 11:15:00 |
| 2026-12-04 | 08:00:00 | 11:40:00 |
| 2026-12-07 | 08:00:00 | 10:00:00 |
| 2026-12-08 | 08:00:00 | 12:00:00 |
| 2026-12-09 | 08:30:00 | 12:00:00 |
| 2026-12-10 | 08:00:00 | 11:15:00 |
| 2026-12-11 | 08:00:00 | 12:00:00 |

`MIN` i `MAX` dotyczą godzin w obrębie dnia, a nie jednej globalnej granicy całego planu.

</details>

</section>

<section class="sql-exercise" data-exercise-id="09" markdown="1">

### Zadanie 09 - Zajęcia według sali i przedmiotu

Chcesz wiedzieć, jak rozkłada się wykorzystanie sal przez przedmioty.

Policz spotkania dla każdej **użytej pary sala + przedmiot** w całym planie.

Kolumny z bazy: `sale.numer_sali`, `przedmioty.nazwa`.

Dodaj liczbę spotkań tej pary, policzoną na podstawie `zajecia.id_zajec`, pod nazwą `liczba_spotkan`.

Sortuj najpierw według sali, potem nazwy przedmiotu, rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 09</summary>

Grupę wyznaczają dwie rzeczy, więc samo grupowanie po sali nie wystarczy.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="09">
<summary>Rozwiązanie - zadanie 09</summary>

```sql
SELECT sale.numer_sali, przedmioty.nazwa, COUNT(zajecia.id_zajec) AS liczba_spotkan
FROM zajecia
INNER JOIN sale ON zajecia.id_sali = sale.id_sali
INNER JOIN przedmioty ON zajecia.id_przedmiotu = przedmioty.id_przedmiotu
GROUP BY sale.numer_sali, przedmioty.nazwa
ORDER BY sale.numer_sali, przedmioty.nazwa;
```

**Kontrola: 16 wierszy.**

Poniżej pierwsze trzy i ostatni wiersz uporządkowanego wyniku, czyli fragment do porównania.

| `numer_sali` | `nazwa` | `liczba_spotkan` |
| --- | --- | --- |
| 101 | Sieci komputerowe | 4 |
| 204 | Aplikacje mobilne | 1 |
| 204 | Bazy danych | 2 |
| 32A | Testowanie aplikacji | 1 |

Jeden wiersz raportu oznacza liczbę spotkań jednego przedmiotu w jednej sali, a nie liczbę uczniów.

</details>

</section>

<section class="sql-exercise" data-exercise-id="10" markdown="1">

### Zadanie 10 - Rozkład poranków

Klasy mają różne proporcje wczesnych i późniejszych spotkań.

Przygotuj dwa krótkie zestawienia klas: pierwsze z liczbą spotkań przed `09:00:00`, a drugie z liczbą spotkań od `09:00:00`, z dziewiątą w drugiej części.

W każdym zestawieniu pokaż `klasy.oznaczenie` oraz liczbę pasujących spotkań, obliczoną na podstawie `zajecia.id_zajec`.

Policzony wynik nazwij `liczba_spotkan`.

W obu wynikach pokazuj klasy mające spotkania w danej części dnia i sortuj je według klasy rosnąco.

Porównaj liczby w obu tabelach, bez łączenia ich w jedno trudniejsze zapytanie.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 10</summary>

Wykonaj dwa odczyty z różnymi warunkami godziny i takim samym sposobem liczenia grup.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="10">
<summary>Rozwiązanie - zadanie 10</summary>

**Wersja Przed 09:00:00:**

```sql
SELECT klasy.oznaczenie, COUNT(zajecia.id_zajec) AS liczba_spotkan
FROM klasy
INNER JOIN zajecia ON klasy.id_klasy = zajecia.id_klasy
WHERE zajecia.godzina_rozpoczecia < '09:00:00'
GROUP BY klasy.oznaczenie
ORDER BY klasy.oznaczenie;
```

**Kontrola: 5 wierszy.**

| `oznaczenie` | `liczba_spotkan` |
| --- | --- |
| 2TI | 1 |
| 3TI | 8 |
| 3TP | 3 |
| 4TI | 4 |
| 4TP | 1 |

**Wersja Od 09:00:00:**

```sql
SELECT klasy.oznaczenie, COUNT(zajecia.id_zajec) AS liczba_spotkan
FROM klasy
INNER JOIN zajecia ON klasy.id_klasy = zajecia.id_klasy
WHERE zajecia.godzina_rozpoczecia >= '09:00:00'
GROUP BY klasy.oznaczenie
ORDER BY klasy.oznaczenie;
```

**Kontrola: 5 wierszy.**

| `oznaczenie` | `liczba_spotkan` |
| --- | --- |
| 2TI | 7 |
| 3TI | 4 |
| 3TP | 3 |
| 4TI | 6 |
| 4TP | 3 |

`WHERE` wybiera część dnia przed grupowaniem, a `COUNT` liczy wybrane spotkania każdej klasy.

Przy `09:00:00` pierwszy warunek jest fałszywy, a drugi prawdziwy.

</details>

</section>

[Wróć do spisu bloków](#spis-sześciu-bloków).

<a id="blok-having"></a>

## Blok 3 - HAVING

<section class="sql-exercise" data-exercise-id="11" markdown="1">

### Zadanie 11 - Najbardziej obciążone klasy

Do raportu trafiają tylko klasy z większą liczbą spotkań.

Pokaż klasy mające **co najmniej 8 spotkań** w całym planie.

Pokaż `klasy.oznaczenie` oraz liczbę spotkań danej klasy, policzoną na podstawie `zajecia.id_zajec`.

Wynik liczenia nazwij `liczba_spotkan`.

Sortuj liczbę spotkań malejąco, a przy remisie klasę rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 11</summary>

Próg dotyczy liczby wierszy całej grupy, a nie pojedynczych zajęć.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="11">
<summary>Rozwiązanie - zadanie 11</summary>

```sql
SELECT klasy.oznaczenie, COUNT(zajecia.id_zajec) AS liczba_spotkan
FROM klasy
INNER JOIN zajecia ON klasy.id_klasy = zajecia.id_klasy
GROUP BY klasy.oznaczenie
HAVING COUNT(zajecia.id_zajec) >= 8
ORDER BY liczba_spotkan DESC, klasy.oznaczenie;
```

**Kontrola: 3 wiersze.**

| `oznaczenie` | `liczba_spotkan` |
| --- | --- |
| 3TI | 12 |
| 4TI | 10 |
| 2TI | 8 |

`HAVING` wybiera gotowe grupy, a `>= 8` zachowuje także klasę dokładnie na granicy progu.

</details>

</section>

<section class="sql-exercise" data-exercise-id="12" markdown="1">

### Zadanie 12 - Przedmiot rozłożony na kilka dni

Kilka spotkań jednego dnia nie oznacza kilku różnych dni pracy.

Wybierz przedmioty mające zajęcia w **co najmniej 5 różnych dniach** całego planu.

Pokaż `przedmioty.nazwa` oraz liczbę różnych wartości `zajecia.data_zajec` danego przedmiotu.

Wynik liczenia nazwij `liczba_dni`.

Sortuj według nazwy przedmiotu rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 12</summary>

Najpierw usuń powtarzające się daty wewnątrz licznika danej grupy.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="12">
<summary>Rozwiązanie - zadanie 12</summary>

```sql
SELECT przedmioty.nazwa, COUNT(DISTINCT zajecia.data_zajec) AS liczba_dni
FROM przedmioty
INNER JOIN zajecia ON przedmioty.id_przedmiotu = zajecia.id_przedmiotu
GROUP BY przedmioty.nazwa
HAVING COUNT(DISTINCT zajecia.data_zajec) >= 5
ORDER BY przedmioty.nazwa;
```

**Kontrola: 4 wiersze.**

| `nazwa` | `liczba_dni` |
| --- | --- |
| Aplikacje mobilne | 5 |
| Bazy danych | 8 |
| Programowanie obiektowe | 9 |
| Testowanie aplikacji | 8 |

Liczymy różne daty, więc dwa spotkania przedmiotu tego samego dnia zwiększą wynik tylko o jeden.

</details>

</section>

<section class="sql-exercise" data-exercise-id="13" markdown="1">

### Zadanie 13 - Sala czynna rano i później

Szukasz sal wykorzystywanych w odległych porach dnia.

Pokaż użyte sale, których najwcześniejsze zajęcia w całym planie zaczynają się **przed `09:00:00`**, a najpóźniejsze **po `11:00:00`**.

Pokaż `sale.numer_sali` oraz najwcześniejszą i najpóźniejszą wartość `zajecia.godzina_rozpoczecia` dla danej sali.

Wyniki obliczeń nazwij `pierwsza_godzina` i `ostatnia_godzina`.

Sortuj według sali rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 13</summary>

To dwa warunki dla tej samej grupy, a nie wybór dwóch osobnych spotkań do wyniku.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="13">
<summary>Rozwiązanie - zadanie 13</summary>

```sql
SELECT sale.numer_sali, MIN(zajecia.godzina_rozpoczecia) AS pierwsza_godzina,
       MAX(zajecia.godzina_rozpoczecia) AS ostatnia_godzina
FROM sale
INNER JOIN zajecia ON sale.id_sali = zajecia.id_sali
GROUP BY sale.numer_sali
HAVING MIN(zajecia.godzina_rozpoczecia) < '09:00:00'
   AND MAX(zajecia.godzina_rozpoczecia) > '11:00:00'
ORDER BY sale.numer_sali;
```

**Kontrola: 4 wiersze.**

| `numer_sali` | `pierwsza_godzina` | `ostatnia_godzina` |
| --- | --- | --- |
| 204 | 08:00:00 | 12:00:00 |
| 205 | 08:00:00 | 12:00:00 |
| 32 | 08:00:00 | 11:30:00 |
| 32A | 08:00:00 | 12:00:00 |

`MIN` i `MAX` opisują grupę sali, a oba ostre porównania muszą być spełnione jednocześnie.

Sala `101` odpada, bo jej najpóźniejsze zajęcia zaczynają się dokładnie o `11:00:00`.

</details>

</section>

<section class="sql-exercise" data-exercise-id="14" markdown="1">

### Zadanie 14 - Zawsze o tej samej godzinie

Chcesz znaleźć regularną godzinę danego przedmiotu w danej klasie.

Znajdź pary **klasa + przedmiot** z co najmniej dwoma spotkaniami, które wszystkie zaczynają się o tej samej godzinie.

Kolumny z bazy: `klasy.oznaczenie`, `przedmioty.nazwa`.

Dodaj wspólną godzinę z `zajecia.godzina_rozpoczecia` pod nazwą `godzina` oraz policzoną liczbę spotkań pod nazwą `liczba_spotkan`.

Sortuj według klasy i nazwy przedmiotu rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 14</summary>

Grupa musi mieć co najmniej dwa wiersze oraz jedną wspólną godzinę.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="14">
<summary>Rozwiązanie - zadanie 14</summary>

```sql
SELECT klasy.oznaczenie, przedmioty.nazwa,
       MIN(zajecia.godzina_rozpoczecia) AS godzina, COUNT(zajecia.id_zajec) AS liczba_spotkan
FROM zajecia
INNER JOIN klasy ON zajecia.id_klasy = klasy.id_klasy
INNER JOIN przedmioty ON zajecia.id_przedmiotu = przedmioty.id_przedmiotu
GROUP BY klasy.oznaczenie, przedmioty.nazwa
HAVING COUNT(zajecia.id_zajec) >= 2
   AND MIN(zajecia.godzina_rozpoczecia) = MAX(zajecia.godzina_rozpoczecia)
ORDER BY klasy.oznaczenie, przedmioty.nazwa;
```

**Kontrola: 3 wiersze.**

| `oznaczenie` | `nazwa` | `godzina` | `liczba_spotkan` |
| --- | --- | --- | --- |
| 2TI | Programowanie obiektowe | 10:00:00 | 2 |
| 3TP | Aplikacje mobilne | 08:00:00 | 3 |
| 3TP | Programowanie obiektowe | 09:00:00 | 2 |

Równe minimum i maksimum oznaczają jedną godzinę w grupie, a próg liczby spotkań wyklucza przypadki jednorazowe.

</details>

</section>

<section class="sql-exercise" data-exercise-id="15" markdown="1">

### Zadanie 15 - Dzień jednej klasy

Niektóre daty w tym fikcyjnym planie należą tylko do jednej klasy.

Znajdź dni z co najmniej dwoma spotkaniami, w których wszystkie spotkania dotyczą jednej klasy.

Pokaż `zajecia.data_zajec`, oznaczenie jedynej klasy z `klasy.oznaczenie` oraz policzoną liczbę spotkań pod nazwą `liczba_spotkan`.

Sortuj chronologicznie.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 15</summary>

Grupuj tylko po dacie i sprawdź liczbę różnych klas w tej grupie.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="15">
<summary>Rozwiązanie - zadanie 15</summary>

```sql
SELECT zajecia.data_zajec, MIN(klasy.oznaczenie) AS oznaczenie, COUNT(zajecia.id_zajec) AS liczba_spotkan
FROM zajecia
INNER JOIN klasy ON zajecia.id_klasy = klasy.id_klasy
GROUP BY zajecia.data_zajec
HAVING COUNT(zajecia.id_zajec) >= 2 AND COUNT(DISTINCT zajecia.id_klasy) = 1
ORDER BY zajecia.data_zajec;
```

**Kontrola: 2 wiersze.**

| `data_zajec` | `oznaczenie` | `liczba_spotkan` |
| --- | --- | --- |
| 2026-12-01 | 3TI | 4 |
| 2026-12-11 | 4TP | 2 |

`COUNT(DISTINCT zajecia.id_klasy) = 1` wymaga jednej klasy w całym dniu, a nie jednej grupy dla każdej pary dzień + klasa.

`MIN(klasy.oznaczenie)` zwraca oznaczenie tej jedynej klasy, a `AS oznaczenie` zachowuje czytelny nagłówek wyniku.

</details>

</section>

[Wróć do spisu bloków](#spis-sześciu-bloków).

<a id="blok-left-join"></a>

## Blok 4 - LEFT JOIN
Zacznij od tabeli, której elementów nie wolno zgubić.

Brak dopasowania po prawej stronie jest pokazany jako `NULL`, więc nie oznacza zera ani pustego napisu.

<section class="sql-exercise" data-exercise-id="16" markdown="1">

### Zadanie 16 - Nieużyte sale

W słowniku są także sale czekające na pierwsze zajęcia.

Znajdź sale bez żadnego spotkania w całym planie.

Kolumna z bazy: `sale.numer_sali`.

Sortuj rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 16</summary>

Zachowaj wszystkie sale po lewej stronie i znajdź brak dopasowania po stronie zajęć.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="16">
<summary>Rozwiązanie - zadanie 16</summary>

```sql
SELECT sale.numer_sali
FROM sale
LEFT JOIN zajecia ON sale.id_sali = zajecia.id_sali
WHERE zajecia.id_zajec IS NULL
ORDER BY sale.numer_sali;
```

**Kontrola: 1 wiersz.**

| `numer_sali` |
| --- |
| 105A |

Klucz spotkania nie może być `NULL` w rzeczywistym wierszu, więc `NULL` po połączeniu oznacza brak zajęć.

</details>

</section>

<section class="sql-exercise" data-exercise-id="17" markdown="1">

### Zadanie 17 - Lista wszystkich klas

Lista ma zawierać także klasę, do której jeszcze nie zapisano uczniów.

Wypisz wszystkie klasy wraz z imieniem i nazwiskiem każdego przypisanego ucznia.

Klasa bez uczniów ma pozostać jako osobny wiersz, z `NULL` po stronie ucznia.

Kolumny z bazy: `klasy.oznaczenie`, `uczniowie.imie`, `uczniowie.nazwisko`.

Sortuj według klasy, nazwiska i imienia rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 17</summary>

Tabela klas ma wyznaczać, których wierszy nie wolno zgubić.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="17">
<summary>Rozwiązanie - zadanie 17</summary>

```sql
SELECT klasy.oznaczenie, uczniowie.imie, uczniowie.nazwisko
FROM klasy
LEFT JOIN uczniowie ON klasy.id_klasy = uczniowie.id_klasy
ORDER BY klasy.oznaczenie, uczniowie.nazwisko, uczniowie.imie;
```

**Kontrola: 31 wierszy.**

Poniżej pierwsze trzy i ostatni wiersz uporządkowanego wyniku, czyli fragment do porównania.

| `oznaczenie` | `imie` | `nazwisko` |
| --- | --- | --- |
| 2TI | Nina | Ćma |
| 2TI | Maja | Dąb |
| 2TI | Filip | Lis |
| 4TP | `NULL` | `NULL` |

`LEFT JOIN` zachowuje klasę bez uczniów, mimo że nie ma do niej dopasowanej osoby.

Brak dopasowania poznasz po `NULL` w kolumnach ucznia, które w istniejącym wierszu są wymagane.

Wiersz `4TP | NULL | NULL` nie jest fikcyjnym uczniem, tylko zachowaną klasą bez dopasowania.

</details>

</section>

<section class="sql-exercise" data-exercise-id="18" markdown="1">

### Zadanie 18 - Wszystkie przedmioty w raporcie okresu B

Raport ma zachować słownik przedmiotów, nawet gdy część z nich nie ma spotkań w okresie B.

Dla wszystkich przedmiotów pokaż datę i godzinę ich spotkań tylko z okresu B, od 7 do 11 grudnia włącznie.

Przedmiot bez spotkań w B ma pozostać z pustymi dopasowaniami `NULL`.

Kolumny z bazy: `przedmioty.nazwa`, `zajecia.data_zajec`, `zajecia.godzina_rozpoczecia`.

Sortuj według przedmiotu, daty i godziny rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 18</summary>

Filtr okresu określa, które zajęcia można dopasować, a nie które przedmioty wolno zostawić.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="18">
<summary>Rozwiązanie - zadanie 18</summary>

```sql
SELECT przedmioty.nazwa, zajecia.data_zajec, zajecia.godzina_rozpoczecia
FROM przedmioty
LEFT JOIN zajecia
  ON przedmioty.id_przedmiotu = zajecia.id_przedmiotu
 AND zajecia.data_zajec BETWEEN '2026-12-07' AND '2026-12-11'
ORDER BY przedmioty.nazwa, zajecia.data_zajec, zajecia.godzina_rozpoczecia;
```

**Kontrola: 24 wiersze.**

Poniżej pierwsze trzy i ostatni wiersz uporządkowanego wyniku, czyli fragment do porównania.

| `nazwa` | `data_zajec` | `godzina_rozpoczecia` |
| --- | --- | --- |
| Aplikacje mobilne | 2026-12-07 | 08:00:00 |
| Aplikacje mobilne | 2026-12-07 | 10:00:00 |
| Aplikacje mobilne | 2026-12-08 | 08:00:00 |
| Testowanie aplikacji | 2026-12-11 | 12:00:00 |

Daty w `ON` ograniczają dopasowania, zachowując wszystkie przedmioty po lewej stronie.

Ten sam filtr w `WHERE` usunąłby wiersze z `NULL`, więc zniknęłyby także przedmioty bez zajęć w B.

Zachowujesz dwa wiersze bez dopasowania: `Sieci komputerowe` oraz `Projektowanie stron WWW`.

</details>

</section>

<section class="sql-exercise" data-exercise-id="19" markdown="1">

### Zadanie 19 - Klasa bez zajęć z baz danych

Klasa może mieć inne przedmioty, ale ani jednego spotkania z baz danych.

Znajdź wszystkie klasy bez zajęć z przedmiotu **Bazy danych** w całym planie.

Uwzględnij także klasę, która nie ma żadnych zajęć.

Kolumna z bazy: `klasy.oznaczenie`.

Sortuj rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 19</summary>

Dopasowuj tylko spotkania z baz danych, a dopiero potem szukaj braku takiego dopasowania.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="19">
<summary>Rozwiązanie - zadanie 19</summary>

```sql
SELECT klasy.oznaczenie
FROM klasy
LEFT JOIN zajecia ON klasy.id_klasy = zajecia.id_klasy
LEFT JOIN przedmioty
  ON zajecia.id_przedmiotu = przedmioty.id_przedmiotu AND przedmioty.nazwa = 'Bazy danych'
GROUP BY klasy.oznaczenie
HAVING COUNT(przedmioty.id_przedmiotu) = 0
ORDER BY klasy.oznaczenie;
```

**Kontrola: 2 wiersze.**

| `oznaczenie` |
| --- |
| 2TP |
| 3TP |

Po lewej zachowujemy wszystkie klasy, a przy dopasowaniu przedmiotu uwzględniamy tylko Bazy danych.

`COUNT(przedmioty.id_przedmiotu)` pomija `NULL`, więc wynik `0` oznacza brak spotkań z tego przedmiotu, nawet gdy klasa ma inne zajęcia.

`3TP` ma inne zajęcia, natomiast `2TP` nie ma żadnych, ale obie klasy spełniają warunek.

</details>

</section>

<section class="sql-exercise" data-exercise-id="20" markdown="1">

### Zadanie 20 - Znikająca klasa

Ktoś zmienił rodzaj połączenia w liście wszystkich klas.

Poniższe zapytanie miało zachować wszystkie klasy, lecz zawiera błąd.

Wskaż dokładnie, który wiersz zniknie na tej bazie i dlaczego, a następnie popraw zapytanie.

Kolumny poprawnego raportu: `klasy.oznaczenie`, `uczniowie.imie`, `uczniowie.nazwisko`.

Sortuj według klasy, nazwiska i imienia rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

**Błędne zapytanie do sprawdzenia:**

```sql
SELECT klasy.oznaczenie, uczniowie.imie, uczniowie.nazwisko
FROM klasy
INNER JOIN uczniowie ON klasy.id_klasy = uczniowie.id_klasy
ORDER BY klasy.oznaczenie, uczniowie.nazwisko, uczniowie.imie;
```

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 20</summary>

Sprawdź, czy każda klasa ma dopasowanego ucznia.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="20">
<summary>Rozwiązanie - zadanie 20</summary>

```sql
SELECT klasy.oznaczenie, uczniowie.imie, uczniowie.nazwisko
FROM klasy
LEFT JOIN uczniowie ON klasy.id_klasy = uczniowie.id_klasy
ORDER BY klasy.oznaczenie, uczniowie.nazwisko, uczniowie.imie;
```

**Kontrola: 31 wierszy.**

Poniżej pierwsze trzy i ostatni wiersz uporządkowanego wyniku, czyli fragment do porównania.

| `oznaczenie` | `imie` | `nazwisko` |
| --- | --- | --- |
| 2TI | Nina | Ćma |
| 2TI | Maja | Dąb |
| 2TI | Filip | Lis |
| 4TP | `NULL` | `NULL` |

Połączenie wewnętrzne zachowuje tylko dopasowania, natomiast zewnętrzne pozostawia także klasę bez uczniów.

Błędna wersja daje 30 wierszy, a poprawna 31, bo wraca wiersz `4TP | NULL | NULL`.

</details>

</section>

[Wróć do spisu bloków](#spis-sześciu-bloków).

<a id="blok-union"></a>

## Blok 5 - UNION i UNION ALL
### Krótka ściąga - dwa wyniki w jednej liście

Obie części muszą zwracać **tę samą liczbę kolumn, w zgodnej kolejności i o zgodnych typach**.

`UNION` usuwa powtórzone **całe wiersze**, a `UNION ALL` je zachowuje.

Nazwy kolumn wyniku pochodzą z pierwszego odczytu.

Jeżeli sortujesz wspólny raport, zapisz jedno `ORDER BY` na końcu.

<figure class="lesson-diagram">
<pre class="mermaid-source" hidden>
flowchart TB
    L["Lista 1: Mysz"] --> U["UNION: Mysz"]
    R["Lista 2: Mysz"] --> U
    L --> A["UNION ALL: Mysz, Mysz"]
    R --> A
</pre>
<p class="diagram-fallback">Połączenie dwóch jednowierszowych list Mysz daje jeden wiersz przy UNION i dwa przy UNION ALL.</p>
<figcaption>Usuwanie powtórzeń dotyczy wartości wyniku, a nie liczby zapytań.</figcaption>
</figure>
W tym małym przykładzie wpisujemy napis bez odczytywania tabeli:

```sql
SELECT 'Mysz' AS sprzet UNION SELECT 'Mysz' ORDER BY sprzet;
```
Pierwsza wersja daje jeden wiersz `Mysz`.

```sql
SELECT 'Mysz' AS sprzet UNION ALL SELECT 'Mysz' ORDER BY sprzet;
```
Druga daje dwa wiersze `Mysz`.

Zadania poniżej zastosują tę samą różnicę do danych szkoły.

<section class="sql-exercise" data-exercise-id="21" markdown="1">

### Zadanie 21 - Sale użyte w obu okresach łącznie

Potrzebujesz jednej listy sal użytych w którymkolwiek okresie.

Połącz listę sal z okresu A i listę z okresu B w jedną listę bez powtórzeń.

Wystarczy użycie w A **lub** B, więc nie szukasz tylko części wspólnej.

Kolumna z bazy w obu częściach: `sale.numer_sali`.

Sortuj salę rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 21</summary>

Dwa odczyty mają zwracać po jednej kolumnie tego samego znaczenia.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="21">
<summary>Rozwiązanie - zadanie 21</summary>

```sql
SELECT sale.numer_sali
FROM sale
INNER JOIN zajecia ON sale.id_sali = zajecia.id_sali
WHERE zajecia.data_zajec BETWEEN '2026-12-01' AND '2026-12-04'
UNION
SELECT sale.numer_sali
FROM sale
INNER JOIN zajecia ON sale.id_sali = zajecia.id_sali
WHERE zajecia.data_zajec BETWEEN '2026-12-07' AND '2026-12-11'
ORDER BY numer_sali;
```

**Kontrola: 5 wierszy.**

| `numer_sali` |
| --- |
| 101 |
| 204 |
| 205 |
| 32 |
| 32A |

`UNION` usuwa powtórzone całe wiersze, więc sala użyta wiele razy albo w obu okresach pojawia się raz.

</details>

</section>

<section class="sql-exercise" data-exercise-id="22" markdown="1">

### Zadanie 22 - Klasy z dwóch źródeł

Lista uczniów i plan zajęć nie obejmują dokładnie tych samych klas.

Połącz oznaczenia klas obecnych na liście uczniów z oznaczeniami klas obecnych w planie zajęć.

Każda klasa ma wystąpić najwyżej raz.

Kolumna z bazy w obu częściach: `klasy.oznaczenie`.

Sortuj rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 22</summary>

Pierwszy odczyt ma opierać się na uczniach, a drugi na zajęciach.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="22">
<summary>Rozwiązanie - zadanie 22</summary>

```sql
SELECT klasy.oznaczenie
FROM klasy INNER JOIN uczniowie ON klasy.id_klasy = uczniowie.id_klasy
UNION
SELECT klasy.oznaczenie
FROM klasy INNER JOIN zajecia ON klasy.id_klasy = zajecia.id_klasy
ORDER BY oznaczenie;
```

**Kontrola: 6 wierszy.**

| `oznaczenie` |
| --- |
| 2TI |
| 2TP |
| 3TI |
| 3TP |
| 4TI |
| 4TP |

Źródła mogą się nakładać, dlatego końcowe usuwanie powtórzeń obejmuje cały połączony wynik.

`2TP` trafia z listy uczniów, a `4TP` z planu zajęć.

</details>

</section>

<section class="sql-exercise" data-exercise-id="23" markdown="1">

### Zadanie 23 - Dwa słowniki w jednej liście

Przygotowujesz wspólny wykaz zasobów opisanych tekstem.

Połącz wszystkie sale i wszystkie przedmioty w jeden raport.

Kolumny wyniku: `rodzaj`, `nazwa`.

`rodzaj` jest dodaną w zapytaniu etykietą `Sala` lub `Przedmiot`, a nie kolumną tabeli.

Pod wspólnym nagłówkiem `nazwa` umieść `sale.numer_sali` dla sal i `przedmioty.nazwa` dla przedmiotów.

Zachowaj wszystkie pozycje, również niewykorzystane w planie.

Sortuj według rodzaju i nazwy rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 23</summary>

Stały napis w pierwszej kolumnie może określać źródło danego wiersza.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="23">
<summary>Rozwiązanie - zadanie 23</summary>

```sql
SELECT 'Sala' AS rodzaj, sale.numer_sali AS nazwa FROM sale
UNION ALL
SELECT 'Przedmiot' AS rodzaj, przedmioty.nazwa FROM przedmioty
ORDER BY rodzaj, nazwa;
```

**Kontrola: 12 wierszy.**

| `rodzaj` | `nazwa` |
| --- | --- |
| Przedmiot | Aplikacje mobilne |
| Przedmiot | Bazy danych |
| Przedmiot | Programowanie obiektowe |
| Przedmiot | Projektowanie stron WWW |
| Przedmiot | Sieci komputerowe |
| Przedmiot | Testowanie aplikacji |
| Sala | 101 |
| Sala | 105A |
| Sala | 204 |
| Sala | 205 |
| Sala | 32 |
| Sala | 32A |

Obie listy mają dwie kolumny w tej samej kolejności, a etykieta rodzaju rozróżnia ich znaczenie.

</details>

</section>

<section class="sql-exercise" data-exercise-id="24" markdown="1">

### Zadanie 24 - Ten sam wynik czy nie?

Ta sama sala może być użyta w dwóch różnych okresach.

Najpierw przygotuj dwie listy, każdą bez powtórzeń wewnątrz: sale użyte w A i sale użyte w B.

Połącz je raz przez `UNION`, a raz przez `UNION ALL`.

Porównaj liczby wierszy i wskaż konkretną salę, której drugi wpis znika tylko w pierwszej wersji.

Kolumna obu wyników pochodzi z `sale.numer_sali`.

Sortuj oba wyniki według sali rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 24</summary>

Usunięcie powtórzeń w każdej części nie usuwa wspólnych wartości pomiędzy częściami.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="24">
<summary>Rozwiązanie - zadanie 24</summary>

**Wersja UNION:**

```sql
SELECT DISTINCT sale.numer_sali
FROM sale
INNER JOIN zajecia ON sale.id_sali = zajecia.id_sali
WHERE zajecia.data_zajec BETWEEN '2026-12-01' AND '2026-12-04'
UNION
SELECT DISTINCT sale.numer_sali
FROM sale
INNER JOIN zajecia ON sale.id_sali = zajecia.id_sali
WHERE zajecia.data_zajec BETWEEN '2026-12-07' AND '2026-12-11'
ORDER BY numer_sali;
```

**Kontrola: 5 wierszy.**

| `numer_sali` |
| --- |
| 101 |
| 204 |
| 205 |
| 32 |
| 32A |

**Wersja UNION ALL:**

```sql
SELECT DISTINCT sale.numer_sali
FROM sale
INNER JOIN zajecia ON sale.id_sali = zajecia.id_sali
WHERE zajecia.data_zajec BETWEEN '2026-12-01' AND '2026-12-04'
UNION ALL
SELECT DISTINCT sale.numer_sali
FROM sale
INNER JOIN zajecia ON sale.id_sali = zajecia.id_sali
WHERE zajecia.data_zajec BETWEEN '2026-12-07' AND '2026-12-11'
ORDER BY numer_sali;
```

**Kontrola: 8 wierszy.**

| `numer_sali` |
| --- |
| 101 |
| 204 |
| 205 |
| 205 |
| 32 |
| 32 |
| 32A |
| 32A |

Każdy odczyt ma `DISTINCT`, aby porównać powtórzenia między okresami, a nie wielokrotne użycie sali w jednym okresie.

`205`, `32` i `32A` występują w obu listach: wynik `UNION` ma 5 wierszy, a `UNION ALL` ma 8.

</details>

</section>

<section class="sql-exercise" data-exercise-id="25" markdown="1">

### Zadanie 25 - Raport chronologiczny z dwóch okresów

Odbiorca potrzebuje całego planu z informacją, z którego okresu pochodzi każde spotkanie.

Scal spotkania z A i B, dodając etykietę okresu i zachowując wszystkie wiersze.

Kolumny z bazy: `zajecia.data_zajec`, `zajecia.godzina_rozpoczecia`, `klasy.oznaczenie`, `przedmioty.nazwa`, `sale.numer_sali`.

Przed nimi dodaj kolumnę wyniku `okres`, wpisując w odpowiedniej części zapytania stałą etykietę `A` lub `B`, a nie odczytując jej z tabeli.

Posortuj dopiero cały końcowy raport według daty, godziny, klasy, przedmiotu i sali rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 25</summary>

Każda część dodaje inną etykietę, a jedno końcowe sortowanie dotyczy obu części.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="25">
<summary>Rozwiązanie - zadanie 25</summary>

```sql
SELECT 'A' AS okres, zajecia.data_zajec, zajecia.godzina_rozpoczecia,
       klasy.oznaczenie, przedmioty.nazwa, sale.numer_sali
FROM zajecia
INNER JOIN klasy ON zajecia.id_klasy = klasy.id_klasy
INNER JOIN sale ON zajecia.id_sali = sale.id_sali
INNER JOIN przedmioty ON zajecia.id_przedmiotu = przedmioty.id_przedmiotu
WHERE zajecia.data_zajec BETWEEN '2026-12-01' AND '2026-12-04'
UNION ALL
SELECT 'B' AS okres, zajecia.data_zajec, zajecia.godzina_rozpoczecia,
       klasy.oznaczenie, przedmioty.nazwa, sale.numer_sali
FROM zajecia
INNER JOIN klasy ON zajecia.id_klasy = klasy.id_klasy
INNER JOIN sale ON zajecia.id_sali = sale.id_sali
INNER JOIN przedmioty ON zajecia.id_przedmiotu = przedmioty.id_przedmiotu
WHERE zajecia.data_zajec BETWEEN '2026-12-07' AND '2026-12-11'
ORDER BY data_zajec, godzina_rozpoczecia, oznaczenie, nazwa, numer_sali;
```

**Kontrola: 40 wierszy.**

Poniżej pierwsze trzy i ostatni wiersz uporządkowanego wyniku, czyli fragment do porównania.

| `okres` | `data_zajec` | `godzina_rozpoczecia` | `oznaczenie` | `nazwa` | `numer_sali` |
| --- | --- | --- | --- | --- | --- |
| A | 2026-12-01 | 08:00:00 | 3TI | Bazy danych | 205 |
| A | 2026-12-01 | 08:55:00 | 3TI | Programowanie obiektowe | 32 |
| A | 2026-12-01 | 11:00:00 | 3TI | Sieci komputerowe | 101 |
| B | 2026-12-11 | 12:00:00 | 4TP | Testowanie aplikacji | 32A |

`UNION ALL` zachowuje wszystkie wiersze, a końcowe `ORDER BY` układa cały wynik, zamiast osobno sortować części.

Wynik ma 18 wierszy z etykietą A i 22 z etykietą B.

</details>

</section>

[Wróć do spisu bloków](#spis-sześciu-bloków).

<a id="blok-mieszane"></a>

## Blok 6 - zadania mieszane

<section class="sql-exercise" data-exercise-id="26" markdown="1">

### Zadanie 26 - Sale obciążone w okresie B

Przygotowujesz krótką listę częściej wykorzystywanych sal drugiego okresu.

Pokaż sale mające **co najmniej 5 spotkań w okresie B**, od 7 do 11 grudnia włącznie.

Pokaż `sale.numer_sali` oraz policzoną liczbę spotkań tej sali w okresie B pod nazwą `liczba_spotkan`.

Sortuj liczbę spotkań malejąco, a przy remisie salę rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 26</summary>

Najpierw rozstrzygnij, które spotkania należą do okresu, a potem które sale osiągnęły próg.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="26">
<summary>Rozwiązanie - zadanie 26</summary>

```sql
SELECT sale.numer_sali, COUNT(zajecia.id_zajec) AS liczba_spotkan
FROM sale
INNER JOIN zajecia ON sale.id_sali = zajecia.id_sali
WHERE zajecia.data_zajec BETWEEN '2026-12-07' AND '2026-12-11'
GROUP BY sale.numer_sali
HAVING COUNT(zajecia.id_zajec) >= 5
ORDER BY liczba_spotkan DESC, sale.numer_sali;
```

**Kontrola: 3 wiersze.**

| `numer_sali` | `liczba_spotkan` |
| --- | --- |
| 204 | 8 |
| 205 | 5 |
| 32A | 5 |

Filtr daty działa przed liczeniem, a próg liczby spotkań po zbudowaniu grup sal.

</details>

</section>

<section class="sql-exercise" data-exercise-id="27" markdown="1">

### Zadanie 27 - Plan sal, także tych wolnych

W raporcie wolna sala jest równie ważna jak zajęta.

Wypisz wszystkie sale i liczbę ich spotkań w okresie B, od 7 do 11 grudnia włącznie.

Pokaż także sale z wynikiem `0`.

Pokaż `sale.numer_sali` oraz policzoną liczbę spotkań tej sali w okresie B pod nazwą `liczba_spotkan`.

Sortuj według sali rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 27</summary>

Zachowaj słownik sal i licz tylko rzeczywiście dopasowane spotkania.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="27">
<summary>Rozwiązanie - zadanie 27</summary>

```sql
SELECT sale.numer_sali, COUNT(zajecia.id_zajec) AS liczba_spotkan
FROM sale
LEFT JOIN zajecia
  ON sale.id_sali = zajecia.id_sali
 AND zajecia.data_zajec BETWEEN '2026-12-07' AND '2026-12-11'
GROUP BY sale.numer_sali
ORDER BY sale.numer_sali;
```

**Kontrola: 6 wierszy.**

| `numer_sali` | `liczba_spotkan` |
| --- | --- |
| 101 | 0 |
| 105A | 0 |
| 204 | 8 |
| 205 | 5 |
| 32 | 4 |
| 32A | 5 |

Filtr w `ON` ogranicza dopasowania do B.

`COUNT(zajecia.id_zajec)` pomija `NULL`, więc wolna sala dostaje `0`.

`COUNT(*)` policzyłoby także zachowany pusty wiersz połączenia i błędnie dało `1`.

</details>

</section>

<section class="sql-exercise" data-exercise-id="28" markdown="1">

### Zadanie 28 - Zasoby, których nie użyto

Sprawdzasz, które elementy słowników nie pojawiły się w całym planie.

Przygotuj jeden raport nieużywanych sal oraz przedmiotów bez zajęć w A i B łącznie.

Kolumny wyniku: `rodzaj`, `nazwa`.

`rodzaj` jest dodaną w zapytaniu etykietą `Sala` lub `Przedmiot`, a nie kolumną tabeli.

Pod wspólnym nagłówkiem `nazwa` umieść `sale.numer_sali` dla sal i `przedmioty.nazwa` dla przedmiotów.

Sortuj według rodzaju i nazwy rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 28</summary>

Najpierw rozpoznaj brak spotkań dla każdego rodzaju zasobu, a potem połącz wyniki.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="28">
<summary>Rozwiązanie - zadanie 28</summary>

```sql
SELECT 'Sala' AS rodzaj, sale.numer_sali AS nazwa
FROM sale LEFT JOIN zajecia ON sale.id_sali = zajecia.id_sali
WHERE zajecia.id_zajec IS NULL
UNION ALL
SELECT 'Przedmiot' AS rodzaj, przedmioty.nazwa
FROM przedmioty LEFT JOIN zajecia ON przedmioty.id_przedmiotu = zajecia.id_przedmiotu
WHERE zajecia.id_zajec IS NULL
ORDER BY rodzaj, nazwa;
```

**Kontrola: 2 wiersze.**

| `rodzaj` | `nazwa` |
| --- | --- |
| Przedmiot | Projektowanie stron WWW |
| Sala | 105A |

Dwa połączenia zewnętrzne znajdują braki w różnych słownikach, a wspólne etykiety pozwalają złożyć jeden czytelny raport.

</details>

</section>

<section class="sql-exercise" data-exercise-id="29" markdown="1">

### Zadanie 29 - Porównanie obciążenia sal

Chcesz porównać dwa oddzielnie policzone okresy w jednym raporcie.

Przygotuj raport z kolumnami wyniku `okres`, `numer_sali`, `liczba_spotkan`, obliczając liczbę spotkań osobno dla A oraz B.

`numer_sali` pochodzi z `sale.numer_sali`, a `liczba_spotkan` jest wynikiem liczenia spotkań.

`okres` jest stałą etykietą `A` lub `B` wpisaną w zapytaniu, a nie kolumną w bazie.

W każdym okresie pokazuj **tylko sale użyte w tym okresie**.

Sortuj według okresu, a następnie sali rosnąco.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 29</summary>

Ustal, co ma oznaczać jeden wiersz raportu, zanim zaczniesz łączyć części.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="29">
<summary>Rozwiązanie - zadanie 29</summary>

```sql
SELECT 'A' AS okres, sale.numer_sali, COUNT(zajecia.id_zajec) AS liczba_spotkan
FROM sale INNER JOIN zajecia ON sale.id_sali = zajecia.id_sali
WHERE zajecia.data_zajec BETWEEN '2026-12-01' AND '2026-12-04'
GROUP BY sale.numer_sali
UNION ALL
SELECT 'B' AS okres, sale.numer_sali, COUNT(zajecia.id_zajec) AS liczba_spotkan
FROM sale INNER JOIN zajecia ON sale.id_sali = zajecia.id_sali
WHERE zajecia.data_zajec BETWEEN '2026-12-07' AND '2026-12-11'
GROUP BY sale.numer_sali
ORDER BY okres, numer_sali;
```

**Kontrola: 8 wierszy.**

| `okres` | `numer_sali` | `liczba_spotkan` |
| --- | --- | --- |
| A | 101 | 4 |
| A | 205 | 6 |
| A | 32 | 5 |
| A | 32A | 3 |
| B | 204 | 8 |
| B | 205 | 5 |
| B | 32 | 4 |
| B | 32A | 5 |

Każda część najpierw liczy własne grupy, a następnie oba zestawienia są scalane ze wskazaniem okresu.

</details>

</section>

<section class="sql-exercise" data-exercise-id="30" markdown="1">

### Zadanie 30 - Raport, który zawyża wynik

Raport zgłasza dla `3TI` więcej uczniów, niż rzeczywiście zapisano w tej klasie.

Sprawdź poniższe błędne zapytanie i napraw raport.

Poprawny raport ma osobno podawać rzeczywistą liczbę uczniów oraz spotkań każdej klasy, pozostawiając tylko klasy z **co najmniej 5 uczniami i co najmniej 8 spotkaniami**.

Pokaż `klasy.oznaczenie` oraz dwie osobno obliczone liczby: różnych `uczniowie.id_ucznia` pod nazwą `liczba_uczniow` i różnych `zajecia.id_zajec` pod nazwą `liczba_spotkan`.

Sortuj według klasy rosnąco i wyjaśnij na przykładzie `3TI`, skąd wzięło się zawyżenie.
<p class="sql-exercise__viewed" hidden>Podejrzano rozwiązanie</p>

**Błędne zapytanie do sprawdzenia:**

```sql
SELECT klasy.oznaczenie, COUNT(uczniowie.id_ucznia) AS liczba_uczniow,
       COUNT(zajecia.id_zajec) AS liczba_spotkan
FROM klasy
LEFT JOIN uczniowie ON klasy.id_klasy = uczniowie.id_klasy
LEFT JOIN zajecia ON klasy.id_klasy = zajecia.id_klasy
GROUP BY klasy.oznaczenie
HAVING COUNT(uczniowie.id_ucznia) >= 5 AND COUNT(zajecia.id_zajec) >= 8
ORDER BY klasy.oznaczenie;
```

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 30</summary>

Ten sam uczeń pojawia się po połączeniu tyle razy, ile jego klasa ma zajęć.

</details>

<details markdown="1" class="lesson-solution" data-sql-solution="30">
<summary>Rozwiązanie - zadanie 30</summary>

```sql
SELECT klasy.oznaczenie, COUNT(DISTINCT uczniowie.id_ucznia) AS liczba_uczniow,
       COUNT(DISTINCT zajecia.id_zajec) AS liczba_spotkan
FROM klasy
LEFT JOIN uczniowie ON klasy.id_klasy = uczniowie.id_klasy
LEFT JOIN zajecia ON klasy.id_klasy = zajecia.id_klasy
GROUP BY klasy.oznaczenie
HAVING COUNT(DISTINCT uczniowie.id_ucznia) >= 5 AND COUNT(DISTINCT zajecia.id_zajec) >= 8
ORDER BY klasy.oznaczenie;
```

**Kontrola: 3 wiersze.**

| `oznaczenie` | `liczba_uczniow` | `liczba_spotkan` |
| --- | --- | --- |
| 2TI | 5 | 8 |
| 3TI | 8 | 12 |
| 4TI | 7 | 10 |

Dwa niezależne powiązania „jedna klasa => wielu uczniów” i „jedna klasa => wiele spotkań” mnożą wiersze.

W `3TI` 8 uczniów i 12 spotkań tworzy 96 par, więc zwykłe oba liczniki pokazują 96.

`COUNT(DISTINCT ...)` liczy osobno różne klucze osób i różne klucze spotkań, a te same poprawione liczniki muszą wystąpić także w `HAVING`.

Samo dodanie `DISTINCT` po słowie `SELECT` nie naprawiłoby liczenia wewnątrz grup.

</details>

</section>

[Wróć do spisu bloków](#spis-sześciu-bloków).

## Po wykonaniu zadań

Zapisz własny przykład różnicy między brakiem dopasowania a liczbą `0`.

Wybierz też jeden raport, w którym usunięcie powtórzeń zmienia wynik, i wyjaśnij dlaczego.

Dokumentacja do sprawdzenia składni: [GROUP BY](https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/selecting-data/group-by) oraz [UNION](https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/selecting-data/set-operations/union).

<script defer src="{{ '/assets/js/sql-exercises.js' | relative_url }}"></script>
