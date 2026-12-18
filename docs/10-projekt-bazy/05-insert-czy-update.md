---
title: "Zmieniamy salę jednych zajęć - UPDATE krok po kroku"
mermaid: true
---

# Zmieniamy salę jednych zajęć - UPDATE krok po kroku

## Jedno spotkanie zmienia salę

`3TI` ma Bazy danych **2026-12-01 o 08:00:00** w sali `205`.

Zajęcia przenosimy do `32`, ale nie dodajemy nowego spotkania.


<figure class="lesson-diagram">
<pre class="mermaid-source" hidden>
flowchart TB
    A["PRZED: sala 205"] --> S["Zmieniamy salę jednego spotkania"]
    S --> B["PO: sala 32"]
    B --> C["Ta sama klasa, data i godzina"]
    classDef przed fill:#fff3dc,stroke:#b68324,color:#573b0d
    classDef po fill:#e7f6ec,stroke:#27844a,color:#163d24
    class A przed
    class B,C po
</pre>
<p class="diagram-fallback">Przed zmianą: sala 205.<br>
Po zmianie: sala 32.<br>
To nadal jedno i to samo spotkanie.</p>
<figcaption>Zmienia się sala, a nie tożsamość spotkania.</figcaption>
</figure>

## Gdzie pracujesz?

W lewym panelu phpMyAdmin kliknij **`uczniowie_ZS5_lab`**.

Sprawdź, czy ta sama nazwa jest widoczna nad otwartą tabelą.

Korzystasz z [laboratorium przygotowanego w lekcji o ograniczeniach]({{ '/10-projekt-bazy/03-ograniczenia.html#przygotuj-osobne-laboratorium' | relative_url }}).

Zestaw pochodzi z [lekcji INSERT]({{ '/10-projekt-bazy/02-uczniowie-zs5-insert.html' | relative_url }}).

Nie importuj go drugi raz i nie wykonuj tych prób w bazie wzorcowej `uczniowie_ZS5`.

Każdy blok wykonuj osobno w zakładce **SQL** wybranej bazy.

**Dodatkowe spotkanie => `INSERT`, zmiana istniejącego spotkania => `UPDATE`.**

Dodawanie nowych zajęć przećwiczyłeś już w [lekcji INSERT]({{ '/10-projekt-bazy/02-uczniowie-zs5-insert.html' | relative_url }}).

## 1. Znajdź klasę i przedmiot

```sql
SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI';
SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych';
```
Każdy odczyt ma zwrócić dokładnie jeden identyfikator.

Zanotuj oba wyniki.

W dalszym przykładzie przyjmujemy `id_klasy = 7` i `id_przedmiotu = 21`, tak jak w przykładowej mapie z lekcji INSERT.

W swoich poleceniach zastąp te liczby wynikami ze swojej bazy.

## 2. Znajdź dokładnie to spotkanie

```sql
SELECT id_zajec, id_sali, data_zajec, godzina_rozpoczecia
FROM zajecia
WHERE id_klasy = 7
  AND id_przedmiotu = 21
  AND data_zajec = '2026-12-01'
  AND godzina_rozpoczecia = '08:00:00';
```
Oczekujesz jednego wiersza.

Jeśli wynik jest pusty albo zawiera kilka wierszy, zatrzymaj się i sprawdź dane.

Załóżmy, że w wyniku odczytałeś `id_zajec = 40`.

To tylko liczba przykładowa, więc dalej zamiast `40` wpisuj swój wynik.

## 3. Odczytaj identyfikator sali 32

```sql
SELECT id_sali, numer_sali FROM sale WHERE numer_sali = '32';
```
W przykładzie wynikiem jest `id_sali = 13`.

Nie wpisujemy numeru `32` do kolumny identyfikatora tylko dlatego, że taki numer wisi na drzwiach.

W poniższych poleceniach zastąp `13` rzeczywistym identyfikatorem sali `32`.

## 4. Najpierw podgląd, potem zmiana

Wykonaj odczyt z takim samym warunkiem, jaki za chwilę trafi do zmiany:

```sql
SELECT * FROM zajecia WHERE id_zajec = 40;
```
Sprawdź, czy to dokładnie jedno właściwe spotkanie.

Zanotuj jego salę, datę i godzinę.

Dopiero po tym sprawdzeniu wykonaj:

**Baza wybrana w panelu: `uczniowie_ZS5_lab`.**

```sql
UPDATE zajecia SET id_sali = 13 WHERE id_zajec = 40;
```
Przeczytaj polecenie od lewej do prawej:

| Fragment | Co robi? |
| --- | --- |
| `UPDATE zajecia` | Zmieniamy istniejące zajęcia |
| `SET id_sali = 13` | Przypisujemy odczytaną salę |
| `WHERE id_zajec = 40` | Wybieramy jedno odczytane spotkanie |

## 5. Sprawdź wynik

```sql
SELECT * FROM zajecia WHERE id_zajec = 40;
```
Odczytaj też listę sal, aby porównać identyfikator z numerem na drzwiach:

```sql
SELECT id_sali, numer_sali FROM sale;
```
Porównaj wynik z notatką:

| Co sprawdzasz? | Przed | Po |
| --- | --- | --- |
| Sala spotkania | 205 | 32 |
| Data | 2026-12-01 | 2026-12-01 |
| Godzina | 08:00:00 | 08:00:00 |
| Identyfikator spotkania | Twój wynik | Ten sam wynik |
| Liczba spotkań | Liczba z widoku Przeglądaj | Taka sama liczba |

Jeśli sala była już `32`, polecenie nie zmieni wartości, ale spotkanie nadal istnieje.

Pusty wynik odczytu oznacza coś innego: nie znaleziono wiersza z podanym identyfikatorem.

## Ćwiczenie 1 - zmień godzinę czwartkowych zajęć

Znajdź Bazy danych `3TI` z `2026-12-03`, rozpoczynające się o `09:50:00`.

Zmień godzinę tego jednego spotkania na `10:00:00`, pozostawiając salę bez zmian.

Najpierw odczytaj identyfikator i sprawdź wiersz po tym identyfikatorze.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 1</summary>

Wyszukaj czwartek zamiast wtorku, a potem zmień tylko kolumnę godziny.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 1</summary>

```sql
SELECT id_zajec, id_sali, data_zajec, godzina_rozpoczecia
FROM zajecia
WHERE id_klasy = 7
  AND id_przedmiotu = 21
  AND data_zajec = '2026-12-03'
  AND godzina_rozpoczecia = '09:50:00';
```
Podstaw własne identyfikatory klasy i przedmiotu.

Jeżeli odczytany `id_zajec` wyniósł przykładowo `41`, podgląd wygląda tak:

```sql
SELECT * FROM zajecia WHERE id_zajec = 41;
```
Jeśli widzisz dokładnie jeden właściwy wiersz, wykonaj zmianę z własnym identyfikatorem:

**Baza wybrana w panelu: `uczniowie_ZS5_lab`.**

```sql
UPDATE zajecia SET godzina_rozpoczecia = '10:00:00' WHERE id_zajec = 41;
```

```sql
SELECT * FROM zajecia WHERE id_zajec = 41;
```
Godzina ma wynosić `10:00:00`, a data i sala mają pozostać bez zmian.

Przy powtórce stary warunek z godziną `09:50:00` nie znajdzie już zmienionego spotkania.

</details>

## Ćwiczenie 2 - dlaczego sama klasa to za mało?

Ktoś chce zmienić tylko wtorek, ale wybiera wszystkie zajęcia `3TI`.

Sprawdź taki podgląd z własnym identyfikatorem klasy:

```sql
SELECT id_zajec, data_zajec, godzina_rozpoczecia FROM zajecia WHERE id_klasy = 7;
```
Dlaczego nie wolno użyć tego samego szerokiego warunku do zmiany sali jednego spotkania?

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 2</summary>

Policz zwrócone spotkania i porównaj ich terminy.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 2</summary>

Warunek wybiera kilka różnych spotkań `3TI`.

Zmiana objęłaby je wszystkie, więc musisz najpierw ustalić właściwe `id_zajec`.

Potem sprawdź jeden wiersz przez `SELECT` z warunkiem po tym identyfikatorze.

Nie wykonuj zapisu z szerokim warunkiem ani polecenia `UPDATE` bez `WHERE`.

</details>

## Zadanie samodzielne - dodać czy zmienić?

Dobierz polecenie do dwóch sytuacji: dodatkowe spotkanie w piątek oraz zmiana sali zajęć zapisanych już na środę.

Wskaż też, w której sytuacji liczba spotkań wzrośnie.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie samodzielne</summary>

Rozstrzygnij, czy powstaje nowe spotkanie, czy poprawiasz istniejące.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie samodzielne</summary>

Dodatkowy piątek => `INSERT`, więc liczba spotkań wzrośnie o jeden.

Zmiana sali środy => `UPDATE`, więc liczba spotkań pozostanie taka sama.

Przed zmianą środy musisz znaleźć dokładnie jeden właściwy wiersz.

</details>

Dalej: [sprawdź, kto może odczytywać i zmieniać plan]({{ '/10-projekt-bazy/06-konta-mariadb.html' | relative_url }}).
