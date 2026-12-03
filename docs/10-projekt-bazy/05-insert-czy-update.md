---
title: "INSERT czy UPDATE? Dodanie spotkania a zmiana planu"
---

# INSERT czy UPDATE? Dodanie spotkania a zmiana planu

## Dodatkowe zajęcia czy przeniesione spotkanie?

- Dopisz dodatkowe zajęcia => `INSERT INTO`. Powstaje nowy wiersz. Wróć do [gotowego przykładu INSERT]({{ '/10-projekt-bazy/02-uczniowie-zs5-insert.html#etap-3---konkretne-zajęcia' | relative_url }}).
- Przenieś już zapisane zajęcia => `UPDATE`. Zmieniasz wartość w istniejącym wierszu.

Wtorkowe Bazy danych klasy `3TI`, **2026-12-01 o 08:00:00**, mają odbyć się w sali `32` zamiast `205`. Nie dopisujemy drugiego spotkania i nie przenosimy wszystkich zajęć tej klasy.

Pracujesz na fikcyjnym planie zajęć ZS5 przy ul. Ogrodowej w Wałbrzychu. Korzystasz z danych z [lekcji INSERT]({{ '/10-projekt-bazy/02-uczniowie-zs5-insert.html' | relative_url }}): 3 klasy, 3 sale, 4 przedmioty, 8 uczniów i 6 spotkań. Nie dodawaj tego zestawu drugi raz.

Wszystkie zmiany z tej lekcji wykonuj w **`uczniowie_ZS5_lab`**, przygotowanej [według instrukcji laboratorium]({{ '/10-projekt-bazy/03-ograniczenia.html#przygotuj-osobne-laboratorium' | relative_url }}). Baza wzorcowa `uczniowie_ZS5` pozostaje bez zmian. W phpMyAdmin wybierz bazę laboratoryjną i zakładkę **SQL**. Wykonuj bloki osobno, w podanej kolejności. Rozwiązanie uruchamiaj tylko wtedy, gdy nie wykonałeś już danego kroku.
Jeśli wykonałeś dodatkowe spotkanie z lekcji o ograniczeniach, masz 7 spotkań zamiast 6. To nie przeszkadza: w tej lekcji liczba przed zmianą i po niej ma być taka sama.

## Krótka składnia

`UPDATE tabela SET kolumna = nowa_wartosc WHERE warunek;`

`SET` wskazuje zmienianą kolumnę i wartość. `WHERE` wybiera wiersz. Klucz obcy nadal obowiązuje: do `id_sali` trafia identyfikator istniejącej sali.

Zmienne `@spotkanie` i `@nowa_sala` poniżej otrzymają wyniki odczytów z twojej bazy. Nie są stałymi numerami. W końcowym bloku ustawisz je ponownie, żeby cały zapis działał także po zmianie połączenia w phpMyAdmin.

## 1. Znajdź dokładnie to spotkanie

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
SELECT z.id_zajec, k.oznaczenie, p.nazwa,
       z.data_zajec, z.godzina_rozpoczecia, s.numer_sali
FROM zajecia AS z
INNER JOIN klasy AS k ON z.id_klasy = k.id_klasy
INNER JOIN przedmioty AS p ON z.id_przedmiotu = p.id_przedmiotu
INNER JOIN sale AS s ON z.id_sali = s.id_sali
WHERE k.oznaczenie = '3TI' AND p.nazwa = 'Bazy danych'
  AND z.data_zajec = '2026-12-01'
  AND z.godzina_rozpoczecia = '08:00:00';
```
Oczekujesz dokładnie jednego wiersza: `3TI`, Bazy danych, podany termin i sala `205`. Zapisz rzeczywiste `id_zajec`. Jeśli wierszy jest zero albo więcej niż jeden, **zatrzymaj się** i sprawdź dane. Jeśli jest jeden, lecz sala to już `32`, zmiana została wcześniej wykonana; przejdź do kontroli zamiast dodawać drugi wiersz.

## 2. Odczytaj identyfikator nowej sali

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = '32';
```
Ma pojawić się dokładnie jeden wiersz. Zapisz `id_sali`. **Numer sali `32` jest etykietą z drzwi. Nie oznacza identyfikatora `32`.** Brak sali to powód do sprawdzenia importu słownika, nie do zgadywania liczby.

## 3. Sprawdź ten sam WHERE przed zapisem

Wykonaj blok odczytowy. Podzapytania wybierają identyfikatory po znanych opisach. Nawiasy pozwalają użyć wyniku jednego zapytania jako wartości:

```sql
USE uczniowie_ZS5_lab;
SET @spotkanie = (
    SELECT z.id_zajec FROM zajecia AS z
    INNER JOIN klasy AS k ON z.id_klasy = k.id_klasy
    INNER JOIN przedmioty AS p ON z.id_przedmiotu = p.id_przedmiotu
    WHERE k.oznaczenie = '3TI' AND p.nazwa = 'Bazy danych'
      AND z.data_zajec = '2026-12-01'
      AND z.godzina_rozpoczecia = '08:00:00'
);
SET @nowa_sala = (SELECT id_sali FROM sale WHERE numer_sali = '32');
SELECT @spotkanie AS znalezione_id_zajec, @nowa_sala AS znalezione_id_sali;
SELECT id_zajec, id_sali, data_zajec, godzina_rozpoczecia
FROM zajecia WHERE id_zajec = @spotkanie;
```
Ostatni `SELECT` ma zwrócić dokładnie jeden wiersz. Identyfikatory nie mogą być `NULL`. Warunek `WHERE id_zajec = @spotkanie` będzie taki sam w `UPDATE`. Gdy podzapytanie znajdzie wiele spotkań, dostaniesz błąd zamiast jednego identyfikatora. Nie dopisuj `LIMIT 1`, żeby ukryć niejednoznaczność.

## 4. Zmień salę jednego spotkania

Zrób zdjęcie lub notatkę wyniku „przed”. Po sprawdzeniu warunku wykonaj **cały** blok w SQL bazy laboratoryjnej:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
SET @spotkanie = (
    SELECT z.id_zajec FROM zajecia AS z
    INNER JOIN klasy AS k ON z.id_klasy = k.id_klasy
    INNER JOIN przedmioty AS p ON z.id_przedmiotu = p.id_przedmiotu
    WHERE k.oznaczenie = '3TI' AND p.nazwa = 'Bazy danych'
      AND z.data_zajec = '2026-12-01'
      AND z.godzina_rozpoczecia = '08:00:00'
);
SET @nowa_sala = (SELECT id_sali FROM sale WHERE numer_sali = '32');
SET @liczba_przed = (SELECT COUNT(*) FROM zajecia);
SELECT id_zajec, id_sali, data_zajec, godzina_rozpoczecia
FROM zajecia WHERE id_zajec = @spotkanie;
UPDATE zajecia SET id_sali = @nowa_sala WHERE id_zajec = @spotkanie;
SELECT ROW_COUNT() AS zmienione_wiersze;
SELECT @liczba_przed AS przed, COUNT(*) AS po FROM zajecia;
```
Przy pierwszym przejściu z `205` do `32` oczekujesz jednej zmiany. Odczyt kontrolny z tym samym `WHERE` jest bezpośrednio przed `UPDATE`, a wartości są pobrane ponownie w tym samym połączeniu. To ćwiczenie wykonujesz sam, bez równoczesnej edycji planu przez inną osobę.

Jeżeli wcześniejszy podgląd nie zwrócił dokładnie jednego wiersza, nie uruchamiaj bloku zapisu. Nie jest to automatyczny formularz zabezpieczający każdy możliwy błąd operatora.

## 5. Odczytaj wynik po zmianie

```sql
USE uczniowie_ZS5_lab;
SELECT z.id_zajec, k.oznaczenie, p.nazwa,
       z.data_zajec, z.godzina_rozpoczecia, s.numer_sali
FROM zajecia AS z
INNER JOIN klasy AS k ON z.id_klasy = k.id_klasy
INNER JOIN przedmioty AS p ON z.id_przedmiotu = p.id_przedmiotu
INNER JOIN sale AS s ON z.id_sali = s.id_sali
WHERE k.oznaczenie = '3TI' AND p.nazwa = 'Bazy danych'
  AND z.data_zajec = '2026-12-01'
  AND z.godzina_rozpoczecia = '08:00:00';
```
Porównaj z notatką:

| Cecha | Przed | Po |
| --- | --- | --- |
| Identyfikator spotkania | Wartość odczytana z twojej bazy | Ta sama wartość |
| Klasa i przedmiot | 3TI, Bazy danych | 3TI, Bazy danych |
| Data i godzina | 2026-12-01, 08:00:00 | 2026-12-01, 08:00:00 |
| Sala | 205 | 32 |
| Liczba wszystkich spotkań | Zanotowana liczba | Ta sama liczba |

Zmieniło się wskazanie sali **jednego spotkania**. Uczniowie, data i pozostałe zajęcia nie zostały zmienione. Nie zmieniałeś też numeru sali w słowniku.

## Dwa różne powody wyniku „0 zmian”

Nie opieraj diagnozy wyłącznie na komunikacie klienta, który może rozróżniać wiersze znalezione i rzeczywiście zmienione inaczej.

- `SELECT` z tym samym `WHERE` jest pusty => warunek nie znalazł spotkania.
- `SELECT` zwraca jeden wiersz, a jego sala jest już `32` => wiersz istnieje, lecz przypisujesz obecną wartość.

Sprawdź drugi przypadek, powtarzając blok zmiany tylko wtedy, gdy podgląd nadal wskazuje jeden właściwy wiersz. `ROW_COUNT()` wyniesie `0`, ale spotkanie nadal istnieje. To nie powód do wykonania `INSERT`.

## Typowe błędy

- Zmiana wszystkich sal => zabrakło `WHERE` lub warunek był za szeroki. Najpierw porównaj podgląd; nie próbuj naprawiać tego zgadywaniem kolejnego masowego zapisu.
- Odmowa klucza obcego => podane `id_sali` nie wskazuje sali. Odczytaj słownik po numerze.
- Podzapytanie zwraca więcej niż jeden wiersz => opis spotkania nie jest jednoznaczny. Odczytaj wszystkie wyniki i ustal przyczynę.
- Zmienna jest `NULL` po zmianie sesji => odczytaj identyfikatory ponownie w tym samym bloku, w którym ich używasz.

**Przykład do przeczytania, bez uruchamiania:**

```sql
UPDATE zajecia SET id_sali = @nowa_sala;
```
Brak `WHERE` oznacza próbę przypisania tej sali wszystkim wierszom `zajecia`. To nie jest przeniesienie jednych zajęć. Nie wykonuj tego przykładu nawet w laboratorium.

## Ćwiczenie 1 - zmień godzinę jednego spotkania

Przenieś czwartkowe Bazy danych `3TI` z `2026-12-03`, z `09:50:00` na `10:00:00`. Sala ma zostać `32`. Znajdź rzeczywisty `id_zajec`, sprawdź go przez `SELECT` z warunkiem po kluczu głównym i dopiero wykonaj zapis. Nie zmieniaj wtorku.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 1</summary>

Samo oznaczenie klasy pasuje do kilku spotkań. Po znalezieniu właściwego wiersza użyj jego klucza głównego.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 1</summary>

```sql
USE uczniowie_ZS5_lab;
SET @czwartek = (
    SELECT z.id_zajec FROM zajecia AS z
    INNER JOIN klasy AS k ON z.id_klasy = k.id_klasy
    INNER JOIN przedmioty AS p ON z.id_przedmiotu = p.id_przedmiotu
    WHERE k.oznaczenie = '3TI' AND p.nazwa = 'Bazy danych'
      AND z.data_zajec = '2026-12-03' AND z.godzina_rozpoczecia = '09:50:00'
);
SELECT * FROM zajecia WHERE id_zajec = @czwartek;
```
Jeżeli widzisz dokładnie jeden właściwy wiersz, wykonaj cały blok:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
SET @czwartek = (
    SELECT z.id_zajec FROM zajecia AS z
    INNER JOIN klasy AS k ON z.id_klasy = k.id_klasy
    INNER JOIN przedmioty AS p ON z.id_przedmiotu = p.id_przedmiotu
    WHERE k.oznaczenie = '3TI' AND p.nazwa = 'Bazy danych'
      AND z.data_zajec = '2026-12-03' AND z.godzina_rozpoczecia = '09:50:00'
);
SELECT * FROM zajecia WHERE id_zajec = @czwartek;
UPDATE zajecia SET godzina_rozpoczecia = '10:00:00' WHERE id_zajec = @czwartek;
SELECT id_zajec, data_zajec, godzina_rozpoczecia, id_sali
FROM zajecia WHERE id_zajec = @czwartek;
```
Oczekujesz jednej zmiany i godziny `10:00:00`. Wskazanie sali i data pozostają takie same. Przy ponownym przejściu odczytaj aktualny termin; stary warunek z `09:50:00` nie znajdzie już zmienionego wiersza. Nie twórz drugich zajęć.

</details>
## Ćwiczenie 2 - napraw zbyt szeroki warunek

Ktoś chce zmienić tylko wtorkowe spotkanie, ale proponuje `WHERE id_klasy = ...`. Wyjaśnij problem i przygotuj bezpieczniejszy podgląd. Nie uruchamiaj zapisu z tym szerokim warunkiem.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 2</summary>

Jedna klasa ma wiele spotkań. Data i przedmiot pomagają znaleźć właściwe, a jego klucz główny wybiera wiersz do zmiany.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 2</summary>

```sql
USE uczniowie_ZS5_lab;
SELECT z.id_zajec, k.oznaczenie, p.nazwa,
       z.data_zajec, z.godzina_rozpoczecia, s.numer_sali
FROM zajecia AS z
INNER JOIN klasy AS k ON z.id_klasy = k.id_klasy
INNER JOIN przedmioty AS p ON z.id_przedmiotu = p.id_przedmiotu
INNER JOIN sale AS s ON z.id_sali = s.id_sali
WHERE k.oznaczenie = '3TI' AND p.nazwa = 'Bazy danych'
  AND z.data_zajec = '2026-12-01'
  AND z.godzina_rozpoczecia = '08:00:00';
```
Szeroki warunek objąłby także inne zajęcia `3TI`. Odczytaj z wyniku jedno `id_zajec`, a potem sprawdź `SELECT ... WHERE id_zajec = @spotkanie` jak w głównym przykładzie. Dopiero po kontroli ten sam warunek może trafić do `UPDATE`. Nie wykonujemy dodatkowej zmiany sali w tym zadaniu.

</details>
## Zadanie samodzielne - wybierz działanie z opisu

Dobierz polecenie i skutek dla trzech sytuacji: A - dodano dodatkowe spotkanie w piątek; B - przesunięto godzinę istniejących środowych zajęć; C - wiersz ma już salę, którą ponownie wybierasz. Wskaż, czy liczba spotkań wzrośnie i co sprawdzisz przed zapisem.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie samodzielne</summary>

Pytaj, czy pojawia się nowe spotkanie, czy zmienia się opis istniejącego. Ponowne wybranie tej samej wartości nie tworzy nowego spotkania.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie samodzielne</summary>

A => `INSERT`, liczba wzrośnie o jeden; sprawdź słowniki i czy tego spotkania nie zapisano wcześniej. B => `UPDATE`, liczba bez zmian; znajdź dokładnie jedno spotkanie, odczytaj klucz i sprawdź ten sam `WHERE`. C => nie potrzeba nowego zapisu; `SELECT` potwierdza istniejący wiersz i obecną salę. Ewentualny `UPDATE` tą samą wartością da zero rzeczywistych zmian, a liczba spotkań pozostanie taka sama.

</details>
## Własny wniosek

Zapisz, czym różni się numer sali od jej identyfikatora. Dołącz własne „przed / po” dla zmiany godziny. Nie powtarzaj `INSERT`, żeby odtworzyć stan z początku lekcji.

Dalej: [konta MariaDB i zakres uprawnień]({{ '/10-projekt-bazy/06-konta-mariadb.html' | relative_url }}).

Źródło: [UPDATE w dokumentacji MariaDB](https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/changing-deleting-data/update).
