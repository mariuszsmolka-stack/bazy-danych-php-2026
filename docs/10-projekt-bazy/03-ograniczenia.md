---
title: "Ograniczenia: jak baza pilnuje poprawności danych?"
---

# Ograniczenia: jak baza pilnuje poprawności danych?

## Gdy zapis nie pasuje do rzeczywistości

Sala `205` jest już w słowniku. Co się stanie, gdy ktoś dopisze ją drugi raz? Co z klasą bez oznaczenia albo zajęciami wskazującymi salę, której nie ma?

Baza może odrzucić taki zapis. Nie musi polegać wyłącznie na ostrożności osoby wpisującej dane. Najpierw zobaczysz te sytuacje, a potem powiążesz je z regułami w definicjach tabel.

## Przygotuj osobne laboratorium

Najpierw wykonaj [tworzenie tabel]({{ '/10-projekt-bazy/01-uczniowie-zs5.html' | relative_url }}) i poznaj [dodawanie danych przez INSERT]({{ '/10-projekt-bazy/02-uczniowie-zs5-insert.html' | relative_url }}). W kolejnych lekcjach korzystamy z tego samego zestawu, bez powtarzania kursu `INSERT`.

**Słowniki => uczniowie => zajęcia.** Uczeń wymaga istniejącej klasy, a zajęcia istniejącej klasy, sali i przedmiotu. Same zajęcia nie wymagają wcześniejszego dodania uczniów. Trzy słowniki można zasilać w dowolnej kolejności między sobą. To zależności naszego modelu, nie uniwersalna kolejność tabel w SQL.

W phpMyAdmin kliknij **Nowa => `uczniowie_ZS5_lab` => `utf8mb4_polish_ci` => Utwórz**. `utf8mb4` odpowiada za zapis znaków, a reguła `utf8mb4_polish_ci` za porównywanie i sortowanie po polsku.

Jeśli taka baza już istnieje, sprawdź jej zawartość. Nie usuwaj jej, żeby zacząć jeszcze raz. Import wykonujemy tylko do pustej bazy bez tabel. Przy gotowym zestawie przejdź do kontroli poniżej. Jeśli istniejąca baza zawiera inne dane, zatrzymaj się i ustal osobne środowisko ćwiczeń.

Pobierz [uczniowie_ZS5-komplet.sql]({{ '/assets/downloads/uczniowie_ZS5-komplet.sql' | relative_url }}). Plik zawiera pięć tabel i zestaw danych. **Nie ma w nim `CREATE DATABASE` ani `USE` wymuszającego nazwę bazy**; nazwa w komentarzu jest tylko opisem. Dlatego import trafi do bazy wybranej w panelu.

Sprawdź nazwę nad listą tabel, potem wybierz: **`uczniowie_ZS5_lab` => Import => plik `uczniowie_ZS5-komplet.sql` => UTF-8 (`utf-8`) => wykonaj**. Nie importuj potem dodatkowo pliku z samymi danymi.

W **SQL** wybranej bazy sprawdź przygotowanie:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
SHOW CREATE DATABASE uczniowie_ZS5_lab;
SELECT COUNT(*) AS klasy FROM klasy;
SELECT COUNT(*) AS sale FROM sale;
SELECT COUNT(*) AS przedmioty FROM przedmioty;
SELECT COUNT(*) AS uczniowie FROM uczniowie;
SELECT COUNT(*) AS zajecia FROM zajecia;
```
Wynik `baza` ma wynosić `uczniowie_ZS5_lab`, ustawienia zawierać `utf8mb4` i `utf8mb4_polish_ci`, a liczby bezpośrednio po imporcie kolejno **3, 3, 4, 8, 6**. Po wykonaniu ćwiczeń pojawią się dodatkowe wiersze i tabele. Przy powtórce porównaj je z wykonanymi krokami; nie importuj zestawu ponownie, żeby wyrównać liczby. Sprawdź też polskie litery w `uczniowie`, np. Łukasz Lis i Zofia Łoś.

Na zajęciach zatrzymuj się po próbach na porównanie wyniku. Samodzielnie przewiduj wynik przed wykonaniem, a potem korzystaj z osobnych podpowiedzi i rozwiązań.

Przed każdym blokiem zapisującym dane lub strukturę jest wybór bazy i odczyt jej nazwy. W phpMyAdmin sprawdź też nazwę w panelu **przed kliknięciem Wykonaj**. Jeśli jest inna, zatrzymaj się. Nie uruchamiaj wszystkich przykładów naraz: celowo błędne polecenia wykonujemy osobno.

## Jeden przykład: nowa sala i jej powtórzenie

W laboratorium dodaj fikcyjną salę `LAB03`. To dodatkowy wiersz ćwiczeniowy, nie zmiana schematu:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
INSERT INTO sale (numer_sali) VALUES ('LAB03');
```
Oczekujesz dodania jednego wiersza. Teraz osobno spróbuj dodać tę samą etykietę:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
INSERT INTO sale (numer_sali) VALUES ('LAB03');
```
Baza odrzuci powtórzenie, zwykle jako błąd `1062`. Przyczyną jest `UNIQUE` w `sale.numer_sali`. Nie poprawiaj tego przez usunięcie ograniczenia. Sprawdź istniejący wpis:

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = 'LAB03';
```
Ma istnieć **jeden**, a nie dwa wiersze `LAB03`. Jeśli sala istniała przed rozpoczęciem przykładu, nie dodawaj jej ponownie; przejdź do odczytu. Odrzucony zapis może zużyć numer autonumeru. Luka w numeracji nie oznacza brakującej sali.

## Nazwij reguły, które właśnie poznałeś

| Zapis | Jaką regułę ustala? | Przykład w naszym modelu |
| --- | --- | --- |
| `PRIMARY KEY` | Identyfikator wiersza jest unikalny i nie jest `NULL`. Tabela ma jeden klucz główny. | `sale.id_sali`. |
| `NOT NULL` | Wartość nie może być `NULL`, czyli brakiem wartości. | `klasy.oznaczenie`. |
| `UNIQUE` | Nie pozwala powtórzyć wartości według reguły porównywania. | `sale.numer_sali`. |
| `FOREIGN KEY ... REFERENCES ...` | Niepuste wskazanie musi prowadzić do istniejącego wiersza. | `zajecia.id_sali` wskazuje `sale.id_sali`. |

Skrócona składnia znana z projektu to `kolumna typ NOT NULL UNIQUE` oraz `FOREIGN KEY (kolumna) REFERENCES tabela(klucz)`. Pełne przykłady sprawdzisz przez:

```sql
SHOW CREATE TABLE uczniowie_ZS5_lab.klasy;
SHOW CREATE TABLE uczniowie_ZS5_lab.sale;
SHOW CREATE TABLE uczniowie_ZS5_lab.zajecia;
```
Nie ustawiamy `UNIQUE` na nazwisku ucznia. Różne osoby mogą mieć to samo nazwisko, a nawet to samo imię i nazwisko. Odróżnia je klucz główny.

### Klucz główny: identyfikator nie może wskazywać dwóch sal

Odczytaj rzeczywisty identyfikator sali `205` do zmiennej SQL. Zmienna z `@` przechowuje wynik w bieżącym połączeniu. Wykonuj cały blok razem, aby nie zgubić zmiennej między sesjami:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
SET @sala_205 = (SELECT id_sali FROM sale WHERE numer_sali = '205');
SELECT @sala_205 AS istniejacy_id;
INSERT INTO sale (id_sali, numer_sali) VALUES (@sala_205, 'PK03');
```
Odczyt ma pokazać jedną istniejącą wartość. `INSERT` zostanie odrzucony: identyfikator jest już zajęty. Etykieta `PK03` jest inna, więc w tej próbie problemem jest klucz główny. Poprawny sposób dodania nowej sali pokazał przykład `LAB03`: pomijasz identyfikator i pozwalasz nadać go bazie.

### NOT NULL: brak wartości a pusty napis

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
INSERT INTO klasy (oznaczenie) VALUES (NULL);
```
Zapis zostanie odrzucony, zwykle błędem `1048`. Kolumna wymaga wartości innej niż `NULL`. Poprawne oznaczenia, np. `3TI`, masz już w danych z lekcji `INSERT`.

**Pusty napis `''` nie jest `NULL`.** Samo `NOT NULL` go nie zabrania. Jeśli aplikacja wymaga niepustej etykiety, potrzebuje dodatkowej walidacji lub odpowiedniego ograniczenia. Nie zmieniamy teraz reguł tabel wzorcowych.

### FOREIGN KEY: liczba nie wystarczy, wskazywany wiersz musi istnieć

Znajdź bezpiecznie nieistniejący identyfikator sali i spróbuj użyć go w spotkaniu. `MAX` odczytuje największą wartość; w naszej wypełnionej tabeli następna jest wolna. W czasie ćwiczenia nikt inny nie dodaje sal.

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
SET @brak_sali = (SELECT MAX(id_sali) + 1 FROM sale);
SET @klasa = (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI');
SET @przedmiot = (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych');
SELECT id_sali FROM sale WHERE id_sali = @brak_sali;
INSERT INTO zajecia (id_klasy, id_sali, id_przedmiotu, data_zajec, godzina_rozpoczecia)
VALUES (@klasa, @brak_sali, @przedmiot, '2026-12-07', '08:00:00');
```
Odczyt sali nie zwróci wierszy. `INSERT` zostanie odrzucony, zwykle błędem `1452`. Sprawdź literówkę, wybraną bazę i istniejące sale. Nie wyłączaj kontroli kluczy obcych. Poprawny zapis powinien wskazywać identyfikator odczytany dla istniejącej sali, co przećwiczysz poniżej.

## Typ, ograniczenie, DEFAULT i autonumer to różne rzeczy

| Element | Jego rola |
| --- | --- |
| `INT`, `VARCHAR(10)` | Typ określa rodzaj wartości i jej zakres lub długość. |
| `NOT NULL`, `UNIQUE`, `CHECK`, klucze | Ograniczenia ustalają, jakie zapisy są dozwolone. |
| `DEFAULT 20` | Dostarcza wartość, gdy pominiesz kolumnę. Nie zabrania innej dozwolonej wartości. |
| `AUTO_INCREMENT` | Pomaga nadawać kolejne identyfikatory. Sam nie zastępuje reguły unikalności. |

### CHECK: liczba miejsc musi być dodatnia

Sprawdź serwer, na którym pracujesz:

```sql
SELECT VERSION() AS wersja, @@check_constraint_checks AS kontrola_check;
```
Przykład sprawdzono w MariaDB **10.4.32**, przy `kontrola_check = 1`. Starsze wydania sprzed 10.2.1 przyjmowały składnię `CHECK`, ale jej nie egzekwowały. Jeśli twoja próba zapisze zero zamiast je odrzucić, zatrzymaj się i sprawdź wersję oraz ustawienie z osobą prowadzącą. Nie traktuj samej obecności zapisu w definicji jako dowodu działania.

Utwórz dodatkową tabelę tylko w laboratorium. Jeżeli już istnieje, odczytaj jej definicję zamiast tworzyć ją ponownie:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
CREATE TABLE cw_sale_miejsca (
    id INT AUTO_INCREMENT PRIMARY KEY,
    etykieta VARCHAR(10) NOT NULL UNIQUE,
    liczba_miejsc INT NOT NULL DEFAULT 20,
    CONSTRAINT ck_cw_miejsca_dodatnie CHECK (liczba_miejsc > 0)
) ENGINE=InnoDB;
```
Najpierw poprawny zapis, bez podawania liczby miejsc:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
INSERT INTO cw_sale_miejsca (etykieta) VALUES ('A');
```

```sql
SELECT etykieta, liczba_miejsc FROM uczniowie_ZS5_lab.cw_sale_miejsca;
```
Zobaczysz `A` i `20`. `DEFAULT` uzupełnił pominiętą kolumnę. Teraz wykonaj osobno:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
INSERT INTO cw_sale_miejsca (etykieta, liczba_miejsc) VALUES ('B', 0);
```
Zero ma poprawny typ `INT`, lecz łamie `CHECK`. Baza odrzuci wiersz, zwykle błędem `4025`. Odczyt tabeli nadal pokaże tylko `A`. Wpisanie dodatniej liczby, np. `12`, spełni regułę.

## Ćwiczenie 1 - dobierz regułę do problemu

Do tabeli `cw_sale_miejsca` spróbuj dodać drugi wpis `A`, ale z liczbą miejsc `12`. Przed wykonaniem nazwij regułę, która rozstrzygnie wynik. Czy poprawna liczba miejsc wystarczy?

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 1</summary>

Porównaj nową etykietę z istniejącym wierszem. Każde ograniczenie jest sprawdzane niezależnie.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 1</summary>

W **SQL** bazy laboratoryjnej wykonaj osobno:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
INSERT INTO cw_sale_miejsca (etykieta, liczba_miejsc) VALUES ('A', 12);
```
Wiersz zostanie odrzucony przez `UNIQUE` na etykiecie. `12` spełnia `CHECK`, ale to nie znosi innych reguł. Odczyt tabeli nadal ma pokazywać jeden wiersz `A`, z wartością `20`.

</details>
## Ćwiczenie 2 - popraw wskazanie, nie wyłączaj relacji

Dodaj w laboratorium jedno nowe spotkanie: `3TI`, Bazy danych, sala `32A`, `2026-12-07`, `08:00:00`. Wykorzystaj odczyty do zmiennych z przykładu. Uzasadnij, skąd bierzesz każde wskazanie. To celowo nowy termin; wykonaj zapis raz.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 2</summary>

Odczytaj klasę, salę i przedmiot po unikalnych etykietach. Każdy odczyt musi wskazać jeden wiersz. Nie używaj numeru z drzwi jako identyfikatora.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 2</summary>

Wykonaj odczyty kontrolne:

```sql
SELECT id_klasy FROM uczniowie_ZS5_lab.klasy WHERE oznaczenie = '3TI';
SELECT id_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = '32A';
SELECT id_przedmiotu FROM uczniowie_ZS5_lab.przedmioty WHERE nazwa = 'Bazy danych';
```
Każdy wynik musi zawierać jeden wiersz. Dopiero wtedy wykonaj cały blok:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
SET @klasa = (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI');
SET @sala = (SELECT id_sali FROM sale WHERE numer_sali = '32A');
SET @przedmiot = (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych');
INSERT INTO zajecia (id_klasy, id_sali, id_przedmiotu, data_zajec, godzina_rozpoczecia)
VALUES (@klasa, @sala, @przedmiot, '2026-12-07', '08:00:00');
```

```sql
SELECT COUNT(*) AS nowe_spotkania FROM uczniowie_ZS5_lab.zajecia WHERE data_zajec = '2026-12-07' AND godzina_rozpoczecia = '08:00:00';
```
Wynik wynosi `1`, a wszystkich spotkań jest `7`. Trzy wskazania prowadzą do rzeczywistych wierszy. `INSERT` jest tu potrzebny, bo dodajesz spotkanie, zamiast zmieniać wtorkowe.

</details>
## Zadanie samodzielne - NULL, pusty napis i liczba dodatnia

W tabeli `cw_sale_miejsca` przewidź wynik dwóch prób: etykieta `NULL` z 12 miejscami oraz etykieta będąca pustym napisem `''` z 12 miejscami. Potem wykonaj próby osobno. Którą dodatkową potrzebę powinieneś zgłosić projektantowi, jeżeli pusta etykieta też jest niedopuszczalna?

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie samodzielne</summary>

`NULL` oznacza brak wartości. Pusty napis jest wartością tekstową długości zero. Sprawdź, czy w definicji jest reguła zabraniająca właśnie takiego tekstu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie samodzielne</summary>

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
INSERT INTO cw_sale_miejsca (etykieta, liczba_miejsc) VALUES (NULL, 12);
```
Ta próba zostanie odrzucona przez `NOT NULL`. Osobno wykonaj:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
INSERT INTO cw_sale_miejsca (etykieta, liczba_miejsc) VALUES ('', 12);
```

```sql
SELECT etykieta, CHAR_LENGTH(etykieta) AS znaki, liczba_miejsc FROM uczniowie_ZS5_lab.cw_sale_miejsca ORDER BY id;
```
Druga próba przejdzie: zobaczysz dodatkowy wiersz z długością etykiety `0` i liczbą miejsc `12`. Nie było wcześniej pustej etykiety, więc `UNIQUE` jej nie blokuje. Zgłoś wymaganie „etykieta nie może być pusta ani składać się ze spacji”. Potrzebuje osobnej reguły; nie zmieniaj przy tej okazji tabel wzorcowych.

</details>
## Co zapisać we własnej notatce?

Opisz jeden zapis odrzucony mimo poprawnego typu. Dopisz, gdzie znalazłeś dowód, że wiersz nie powstał. Przy ponownym przejściu odczytaj istniejące wiersze ćwiczeniowe; nie kasuj bazy i nie powtarzaj poprawnych zapisów.

Kolejny krok: [dodanie relacji przez ALTER TABLE]({{ '/10-projekt-bazy/04-alter-table-relacja.html' | relative_url }}).

Źródło: [ograniczenia w dokumentacji MariaDB](https://mariadb.com/docs/server/reference/sql-statements/data-definition/constraint).
