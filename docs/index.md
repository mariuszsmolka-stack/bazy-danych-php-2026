---
title: Spis treści
---

# Bazy danych i PHP - aplikacje WWW w XAMPP

Ten kurs jest przeznaczony dla uczniów technikum informatycznego. Zaczynamy od podstaw baz danych i języka SQL.

Następnie poznajemy PHP i tworzymy aplikacje korzystające z bazy MariaDB. Pracujemy w XAMPP, phpMyAdmin i Visual Studio Code.

Materiały przygotowują do egzaminu INF.03.

## Spis treści

### Organizacja kursu

[Baza Islandia - import, tabele i relacje]({{ '/00-organizacja/01-baza-islandia.html' | relative_url }}) - przygotowanie danych do lekcji 2.

### SQL OD ZERA - DLA POCZĄTKUJĄCYCH

1. [Wprowadzenie]({{ '/08-sql-od-zera/index.html' | relative_url }}).
2. [SQL 0A - Pierwsze zapytanie SELECT]({{ '/08-sql-od-zera/01-select-podstawy.html' | relative_url }}).
3. [SQL 0B - WHERE. Wybieramy rekordy]({{ '/08-sql-od-zera/02-where-podstawy.html' | relative_url }}).
4. [SQL 0C - Kilka warunków i LIKE]({{ '/08-sql-od-zera/03-warunki-i-like.html' | relative_url }}).
5. [SQL 0D - Sortowanie i ograniczanie wyników]({{ '/08-sql-od-zera/04-sortowanie-limit.html' | relative_url }}).
6. [SQL 0E - LIKE, NOT LIKE i znaki wzorca]({{ '/08-sql-od-zera/05-like-maski.html' | relative_url }}).
7. [SQL 0F - IN oraz NOT IN]({{ '/08-sql-od-zera/06-in-not-in.html' | relative_url }}).
8. [SQL 0G - Operatory porównania i NOT]({{ '/08-sql-od-zera/07-not-i-nierownosci.html' | relative_url }}).
9. [SQL 0H - BETWEEN i NOT BETWEEN]({{ '/08-sql-od-zera/08-between.html' | relative_url }}).
10. [SQL 0I - NULL, IS NULL i IS NOT NULL]({{ '/08-sql-od-zera/09-null.html' | relative_url }}).
11. [SQL 0J - AND, OR, NOT i kolejność warunków]({{ '/08-sql-od-zera/10-warunki-logiczne.html' | relative_url }}).
12. [SQL 0K - DISTINCT. Usuwamy powtórzenia]({{ '/08-sql-od-zera/12-distinct.html' | relative_url }}).

- [ZBIÓR ZADAŃ 1 - SELECT. 20 zadań]({{ '/08-sql-od-zera/11-zadania-select.html' | relative_url }}).

### KLUCZE, RELACJE I ZŁĄCZENIA SQL

1. [Wprowadzenie do modułu]({{ '/09-klucze-i-zlaczenia/index.html' | relative_url }}).
2. [SQL 1A - Encja, atrybut i klucz główny]({{ '/09-klucze-i-zlaczenia/01-encja-i-klucz-glowny.html' | relative_url }}).
3. [SQL 1B - Klucz obcy i relacje]({{ '/09-klucze-i-zlaczenia/02-klucz-obcy-i-relacje.html' | relative_url }}).
4. [SQL 1C - INNER JOIN]({{ '/09-klucze-i-zlaczenia/03-inner-join.html' | relative_url }}).
5. [SQL 1D - LEFT JOIN]({{ '/09-klucze-i-zlaczenia/04-left-join.html' | relative_url }}).
6. [SQL 1E - RIGHT JOIN]({{ '/09-klucze-i-zlaczenia/05-right-join.html' | relative_url }}).
7. [SQL 1F - Pułapki złączeń SQL]({{ '/09-klucze-i-zlaczenia/06-pulapki-zlaczen.html' | relative_url }}).
8. [SQL 1G - Łączenie trzech tabel]({{ '/09-klucze-i-zlaczenia/07-trzy-tabele.html' | relative_url }}).
9. [ZBIÓR ZADAŃ 2 - Klucze i JOIN. 20 zadań]({{ '/09-klucze-i-zlaczenia/08-zadania-klucze-i-join.html' | relative_url }}).

### Projekt bazy danych

[Budujemy bazę uczniowie_ZS5 - od projektu do tabel]({{ '/10-projekt-bazy/01-uczniowie-zs5.html' | relative_url }}) - od sytuacji szkolnej do pięciu pustych tabel w MariaDB.

[Wypełniamy bazę uczniowie_ZS5 - INSERT krok po kroku]({{ '/10-projekt-bazy/02-uczniowie-zs5-insert.html' | relative_url }}) - słowniki, uczniowie, spotkania i dwa warianty importu danych.

- [Jak baza pilnuje poprawnych danych?]({{ '/10-projekt-bazy/03-ograniczenia.html' | relative_url }}).
- [Łączymy ucznia z klasą w phpMyAdmin]({{ '/10-projekt-bazy/04-alter-table-relacja.html' | relative_url }}).
- [Zmieniamy salę jednych zajęć - UPDATE krok po kroku]({{ '/10-projekt-bazy/05-insert-czy-update.html' | relative_url }}).
- [Kto może czytać plan, a kto go zmieniać?]({{ '/10-projekt-bazy/06-konta-mariadb.html' | relative_url }}).
- [Zbiór zadań 4 - 30 ćwiczeń SQL na bazie uczniowie_ZS5]({{ '/10-projekt-bazy/07-zbior-zadan-select.html' | relative_url }}).

### 01 - Podstawy PHP

1. [Lekcja 1 - podstawy PHP i pierwsze tablice]({{ '/01-podstawy-php/01-podstawy-php.html' | relative_url }}) - uruchamianie skryptów, zmienne, pętle i tablice.

### 02 - PHP i MariaDB

2. [Lekcja 2 - PHP i odczytywanie danych z bazy Islandia]({{ '/02-php-i-mariadb/01-odczyt-danych.html' | relative_url }}) - połączenie, `SELECT` i pobieranie rekordów przez `mysqli`.

### Zapytania SQL

3. [Lekcja 3 - Cztery zapytania SQL]({{ '/03-zapytania-inf03/01-cztery-zapytania.html' | relative_url }}).
4. [Lekcja 4 - Wykonanie zapytań SQL w PHP]({{ '/03-zapytania-inf03/02-wyniki-zapytan-w-php.html' | relative_url }}).
5. [Lekcja 5A - podstawy GROUP BY]({{ '/04-grupowanie-danych/01a-group-by-podstawy.html' | relative_url }}).
6. [Lekcja 5B - SUM, AVG, MIN i MAX]({{ '/04-grupowanie-danych/01b-obliczenia-w-grupach.html' | relative_url }}).
7. [Lekcja 5C - GROUP BY z dwiema kolumnami i JOIN]({{ '/04-grupowanie-danych/01c-group-by-i-join.html' | relative_url }}).
8. [Lekcja 6A - podstawy HAVING]({{ '/04-grupowanie-danych/02a-having-podstawy.html' | relative_url }}).
9. [Lekcja 6B - WHERE i HAVING]({{ '/04-grupowanie-danych/02b-where-i-having.html' | relative_url }}).
10. [Lekcja 6C - HAVING i JOIN]({{ '/04-grupowanie-danych/02c-having-i-join.html' | relative_url }}).
    - [ZBIÓR ZADAŃ 3 - GROUP BY I HAVING. 20 zadań]({{ '/04-grupowanie-danych/04-zadania-group-by-having.html' | relative_url }}).
11. [Lekcja 7A - podstawy DISTINCT]({{ '/04-grupowanie-danych/03a-distinct-podstawy.html' | relative_url }}).
12. [Lekcja 7B - DISTINCT i DISTINCTROW]({{ '/04-grupowanie-danych/03b-distinct-wiele-kolumn.html' | relative_url }}).

### PHP i wyświetlanie danych

13. [Lekcja 8A - PHP generuje HTML]({{ '/05-php-i-html/01a-php-tworzy-html.html' | relative_url }}).
14. [Lekcja 8B - lista danych z MariaDB]({{ '/05-php-i-html/01b-php-lista-z-bazy.html' | relative_url }}).
15. [Lekcja 8C - tabela danych z MariaDB]({{ '/05-php-i-html/01c-php-tabela-z-bazy.html' | relative_url }}).

### Parametry GET

16. [Lekcja 9A - podstawy GET]({{ '/05-php-i-html/02a-get-podstawy.html' | relative_url }}).
17. [Lekcja 9B - rekord z MariaDB]({{ '/05-php-i-html/02b-get-rekord-z-bazy.html' | relative_url }}).
18. [Lekcja 9C - linki do rekordów]({{ '/05-php-i-html/02c-get-linki-do-rekordow.html' | relative_url }}).

### Projekt INF.03

19. [Od zadania do programu - jak zaplanować rozwiązanie INF.03?]({{ '/07-projekt-inf03/01-jak-zaplanowac-zadanie.html' | relative_url }}).
20. [Lekcja 10A - Od SELECT do nazw obiektów]({{ '/07-projekt-inf03/10a-nazwy-z-bazy.html' | relative_url }}).
21. [Lekcja 10B - Jedna nazwa pliku, jedno zdjęcie]({{ '/07-projekt-inf03/10b-jedno-zdjecie.html' | relative_url }}).
22. [Lekcja 10C - Galeria zdjęć z pętli]({{ '/07-projekt-inf03/10c-galeria-w-petli.html' | relative_url }}).
23. [Lekcja 10D - Zdjęcie jako link do obiektu]({{ '/07-projekt-inf03/10d-zdjecia-jako-linki.html' | relative_url }}).
24. [Lekcja 10E - Od zdjęcia do szczegółów obiektu]({{ '/07-projekt-inf03/10e-strona-szczegolow.html' | relative_url }}).

### SPRAWDZIAN SAMODZIELNOŚCI

Ukończyłeś lekcje 1-10E? Sprawdź, czy umiesz samodzielnie połączyć SQL, PHP i GET.

[Sprawdzian samodzielności - Ranking turystów]({{ '/07-projekt-inf03/sprawdzian-samodzielnosci.html' | relative_url }}).

### Pełne opracowania - dodatkowe

- [GROUP BY - pełne opracowanie]({{ '/04-grupowanie-danych/01-group-by.html' | relative_url }}).
- [HAVING - pełne opracowanie]({{ '/04-grupowanie-danych/02-having.html' | relative_url }}).
- [DISTINCT i DISTINCTROW - pełne opracowanie]({{ '/04-grupowanie-danych/03-distinct-i-distinctrow.html' | relative_url }}).
- [Lekcja 8 - pełne opracowanie]({{ '/05-php-i-html/01-generowanie-html-z-bazy.html' | relative_url }}).
- [Lekcja 9 - pełne opracowanie]({{ '/05-php-i-html/02-get-parametry-url.html' | relative_url }}).
- [Pełny przykład po etapach 10A-10D - Od zapytania SQL do galerii zdjęć]({{ '/07-projekt-inf03/02-galeria-z-bazy.html' | relative_url }}).

### HTML/CSS i ściągi - dodatkowe

- [HTML i CSS - materiały dodatkowe INF.03]({{ '/06-html-css-dodatkowe/index.html' | relative_url }}).
- [Ściąga PHP INF.03 - funkcje z arkusza]({{ '/00-organizacja/02-sciaga-php-inf03.html' | relative_url }}).
- [Ściąga VS Code i Emmet]({{ '/00-organizacja/03-sciaga-vscode-emmet.html' | relative_url }}).
- [Ściąga HTML i CSS - INF.03]({{ '/06-html-css-dodatkowe/03-sciaga-html-css-inf03.html' | relative_url }}).

## Jak pracować?

Czytaj wyjaśnienia, uruchamiaj przykłady i wykonuj ćwiczenia po kolei. Lekcja 1 nie wymaga połączenia z bazą. Przed lekcją 2 przygotuj bazę `Islandia` według instrukcji importu.

GitHub Pages prezentuje materiały. Kod PHP działa lokalnie w XAMPP; ta strona nie wykonuje skryptów PHP ani zapytań do Twojej bazy.

## Odniesienie do egzaminu

Kurs przygotowuje do INF.03. Materiałem odniesienia jest arkusz CKE **INF.03-01-26.06-SG**, egzamin praktyczny z czerwca 2026, dotyczący portalu turystycznego. Stosujemy proceduralne funkcje `mysqli`. Pełny arkusz PDF nie jest częścią publikacji.
