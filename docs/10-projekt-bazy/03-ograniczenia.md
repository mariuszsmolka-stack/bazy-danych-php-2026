---
title: "Jak baza pilnuje poprawnych danych?"
mermaid: true
---

# Jak baza pilnuje poprawnych danych?

## Czy sala 205 może być na liście dwa razy?

W fikcyjnej szkole przy ulicy Ogrodowej w Wałbrzychu jest sala `205`.

W tabeli `sale` zapisaliśmy ją już podczas [lekcji INSERT]({{ '/10-projekt-bazy/02-uczniowie-zs5-insert.html' | relative_url }}).

Co powinno się stać, gdy spróbujesz dopisać ją drugi raz?


<figure class="lesson-diagram">
<pre class="mermaid-source" hidden>
flowchart TB
    S["Na liście jest już sala 205"] --> P["Próba dopisania sali 205"]
    P --> N["Odmowa - ta sala już istnieje"]
    S --> L["Dopisanie nowej sali LAB1"]
    L --> T["Zapis przyjęty"]
    classDef tak fill:#e7f6ec,stroke:#27844a,color:#163d24
    classDef nie fill:#fdebed,stroke:#b73949,color:#681c27
    class T tak
    class N nie
</pre>
<p class="diagram-fallback">Sala 205 już istnieje => drugi wpis 205 zostanie odrzucony.<br>
Nowa sala LAB1 => zapis zostanie przyjęty.</p>
<figcaption>Baza porównuje nowy wpis z tym, co już zapisano.</figcaption>
</figure>

## Przygotuj osobne laboratorium

Wszystkie próby wykonamy w kopii o nazwie **`uczniowie_ZS5_lab`**.

W phpMyAdmin wybierz **Nowa => wpisz `uczniowie_ZS5_lab` => wybierz `utf8mb4_polish_ci` => Utwórz**.

`utf8mb4` pozwala poprawnie zapisywać znaki, a `utf8mb4_polish_ci` ustala porównywanie i sortowanie po polsku.

Pobierz [uczniowie_ZS5-komplet.sql]({{ '/assets/downloads/uczniowie_ZS5-komplet.sql' | relative_url }}).

Plik nie przełącza bazy, więc dane trafią do bazy wybranej w panelu.

Kliknij **pustą bazę `uczniowie_ZS5_lab` => Import => wybierz plik => UTF-8 => Wykonaj**.

Jeżeli masz już tę bazę z danymi, nie importuj pliku ponownie i nie kasuj bazy.

Otwórz **Przeglądaj** dla każdej tabeli i porównaj zawartość z zestawem początkowym:

| Tabela | Liczba wierszy bezpośrednio po imporcie |
| --- | --- |
| `klasy` | 3 |
| `sale` | 3 |
| `przedmioty` | 4 |
| `uczniowie` | 8 |
| `zajecia` | 6 |

Jeśli wcześniej wykonałeś ćwiczenia, mogą istnieć dodatkowe wiersze lub tabele.

W takim przypadku sprawdź wykonane kroki zamiast odtwarzać całą bazę.

Przy dodawaniu danych zachowujemy znaną kolejność: **słowniki => uczniowie => zajęcia**.

Uczeń potrzebuje istniejącej klasy, a zajęcia istniejącej klasy, sali i przedmiotu.

Same zajęcia nie wymagają wcześniejszego dodania uczniów.

## 1. Dodaj nową salę i sprawdź wynik

W lewym panelu wybierz `uczniowie_ZS5_lab`, a następnie zakładkę **SQL**.

Najpierw odczytaj listę sal:

```sql
SELECT id_sali, numer_sali FROM sale;
```
Jeśli nie ma `LAB1`, dodaj tę fikcyjną salę:

**Baza wybrana w panelu: `uczniowie_ZS5_lab`.**

```sql
INSERT INTO sale (numer_sali) VALUES ('LAB1');
```
Otwórz **sale => Przeglądaj**.

Na liście ma być jeden nowy wiersz `LAB1` z identyfikatorem nadanym przez bazę.

Przy powtórce pomiń dodawanie, jeśli `LAB1` już istnieje.

## 2. Spróbuj powtórzyć salę 205

Przed wykonaniem zapisz, czy oczekujesz nowego wiersza, czy odmowy.

**Baza wybrana w panelu: `uczniowie_ZS5_lab`.**

```sql
INSERT INTO sale (numer_sali) VALUES ('205');
```
Baza odrzuci zapis, ponieważ sala `205` już istnieje.

Sprawdź ponownie **sale => Przeglądaj**.

Wciąż ma być tylko jeden wpis `205`.

Reguła **`UNIQUE`** oznacza tutaj: numer sali nie może się powtórzyć.

Ta reguła jest już ustawiona w tabeli, więc nie musisz jej teraz dodawać.

## 3. Spróbuj zapisać klasę bez oznaczenia

`NULL` oznacza brak wartości.

Sprawdź, czy baza przyjmie taki wpis:

**Baza wybrana w panelu: `uczniowie_ZS5_lab`.**

```sql
INSERT INTO klasy (oznaczenie) VALUES (NULL);
```
Baza odmówi, ponieważ oznaczenie klasy ma regułę **`NOT NULL`**.

W **klasy => Przeglądaj** nie pojawi się nowa klasa.

Pusty napis `''` to inna wartość niż `NULL`, więc samo `NOT NULL` go nie zabrania.

## 4. Rozpoznaj reguły w naszym projekcie

Otwórz **sale => Struktura** i znajdź `id_sali` oraz `numer_sali`.

| Co widzisz? | Co to znaczy na naszym przykładzie? |
| --- | --- |
| `id_sali` jako klucz główny | Ten numer identyfikuje konkretny wiersz sali |
| Autonumer przy `id_sali` | Baza pomaga nadać nowy identyfikator |
| `NOT NULL` przy wymaganej kolumnie | Nie wolno zapisać braku wartości |
| `UNIQUE` przy `numer_sali` | Nie wolno drugi raz dodać tej samej etykiety |
| Relacja `zajecia.id_sali => sale.id_sali` | Zajęcia mają wskazywać istniejącą salę |

`INT` i `VARCHAR` określają rodzaj danych, a powyższe reguły określają, jakie zapisy są dozwolone.

Nie dodajemy kolejnych ograniczeń ani nowych tabel do tego ćwiczenia.

## Ćwiczenie 1 - czy klasy też mogą się powtarzać?

Sprawdź w tabeli `klasy`, czy istnieje `3TI`.

Przewidź wynik próby ponownego dodania tej klasy, a potem wykonaj próbę.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 1</summary>

Porównaj regułę oznaczenia klasy z regułą numeru sali.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 1</summary>

```sql
SELECT id_klasy, oznaczenie FROM klasy WHERE oznaczenie = '3TI';
```
Odczyt pokaże jeden wiersz.

Teraz wykonaj:

**Baza wybrana w panelu: `uczniowie_ZS5_lab`.**

```sql
INSERT INTO klasy (oznaczenie) VALUES ('3TI');
```
Baza odrzuci powtórzenie dzięki `UNIQUE` na oznaczeniu klasy.

Ponowny odczyt nadal pokaże jedną `3TI`.

</details>

## Ćwiczenie 2 - numer z drzwi czy identyfikator?

Poniższy wynik jest przykładowy, więc twoje identyfikatory mogą być inne.

| id_sali | numer_sali |
| --- | --- |
| 12 | 205 |
| 13 | 32 |

Którą wartość z tej tabelki zapiszesz w `zajecia.id_sali`, aby wskazać salę `32`?

Potem odczytaj rzeczywisty identyfikator tej sali w swojej bazie.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 2</summary>

Numer z drzwi jest etykietą, a zajęcia wskazują wiersz sali.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 2</summary>

W przykładowej tabelce właściwym wskazaniem jest `13`.

W swojej bazie sprawdź:

```sql
SELECT id_sali, numer_sali FROM sale WHERE numer_sali = '32';
```
Użyjesz identyfikatora zwróconego przez ten odczyt, nawet jeśli jest inny niż `13`.

Relacja nie pozwoli wskazać sali, której nie ma w tabeli `sale`.

</details>

## Zadanie samodzielne - co wolno powtórzyć?

Dwóch uczniów z `3TI` ma to samo imię i nazwisko.

Wybierz, co może być wspólne: imię i nazwisko, `id_klasy` czy `id_ucznia`.

Wyjaśnij odpowiedź na przykładzie tych dwóch osób.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie samodzielne</summary>

Odróżnij identyfikator osoby od wskazania jej klasy.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie samodzielne</summary>

Imię i nazwisko mogą się powtarzać, bo różne osoby mogą nazywać się tak samo.

Wspólne `id_klasy` oznacza, że obie osoby należą do jednej klasy.

`id_ucznia` musi być różne, ponieważ identyfikuje konkretną osobę.

Dlatego nazwisko nie ma reguły `UNIQUE`.

</details>

## Gdy widzisz odmowę zapisu

Sprawdź, czy nie powtarzasz istniejącej etykiety albo nie pomijasz wymaganej wartości.

Odmowa jest w tych próbach oczekiwanym wynikiem, a nie powodem do usuwania reguł.

Zapisz jeden własny przykład: **co próbuję dodać => dlaczego baza to przyjmie lub odrzuci**.

Dalej: [połącz ucznia z klasą w phpMyAdmin]({{ '/10-projekt-bazy/04-alter-table-relacja.html' | relative_url }}).
