---
title: "Konta i uprawnienia - wprowadzenie w phpMyAdmin"
mermaid: true
---

<a id="kto-może-czytać-plan-a-kto-go-zmieniać"></a>

# Konta i uprawnienia - wprowadzenie w phpMyAdmin

## Jedna osoba czyta, druga zmienia

Wiersz w tabeli `uczniowie` opisuje osobę, a konto MariaDB służy do logowania do serwera.

Dodanie ucznia do tabeli nie tworzy mu konta.

Wyobraź sobie dwa konta korzystające z tego samego planu:


<figure class="lesson-diagram">
<pre class="mermaid-source" hidden>
flowchart TB
    C["Czytelnik planu"] -->|może| O["Odczytać zajęcia"]
    C -.->|nie może| Z["Zmienić godzinę"]
    P["Planista"] -->|może| O
    P -->|może| Z
    classDef konto fill:#eaf1ff,stroke:#446aab,color:#152b51
    classDef akcja fill:#fff3dc,stroke:#b68324,color:#573b0d
    class C,P konto
    class O,Z akcja
</pre>
<p class="diagram-fallback">Czytelnik może odczytać zajęcia, ale nie może zmienić godziny.<br>
Planista może odczytać zajęcia i zmienić godzinę.</p>
<figcaption>To przyznane prawa rozstrzygają, które działanie jest dozwolone.</figcaption>
</figure>

## Gdzie pracujesz?

W lewym panelu phpMyAdmin kliknij **`uczniowie_ZS5_lab`**.

Sprawdź, czy ta sama nazwa jest widoczna nad otwartą tabelą.

Korzystasz z [laboratorium przygotowanego w lekcji o ograniczeniach]({{ '/10-projekt-bazy/03-ograniczenia.html#przygotuj-osobne-laboratorium' | relative_url }}).

Zestaw pochodzi z [lekcji INSERT]({{ '/10-projekt-bazy/02-uczniowie-zs5-insert.html' | relative_url }}).

Nie importuj go drugi raz i nie wykonuj tych prób w bazie wzorcowej `uczniowie_ZS5`.

Każdy blok wykonuj osobno w zakładce **SQL** wybranej bazy.

## 1. Przygotuj dwa konta w phpMyAdmin

Ten etap wykonaj na lokalnym serwerze z osobą mającą uprawnienia administratora.

Na stronie głównej phpMyAdmin wybierz **Konta użytkowników => Dodaj konto użytkownika**.

Przygotuj dwa nowe konta:

| Nazwa | Host | Rola w ćwiczeniu |
| --- | --- | --- |
| `zs5_czytelnik_lab` | `localhost` | Odczyt planu |
| `zs5_planista_lab` | `localhost` | Zmiana istniejącego planu |

W polu hosta wybierz połączenie lokalne, aby otrzymać `localhost`.

Dla każdego konta wpisz własne hasło i potwierdź je w drugim polu.

Nie publikuj haseł ani nie dopisuj ich do notatki z lekcji.

Przy tworzeniu kont nie zaznaczaj praw globalnych ani opcji automatycznego nadania wszystkich praw do bazy.

Jeśli któreś konto już istnieje, sprawdź z osobą prowadzącą, czy pochodzi z twojej wcześniejszej próby.

Nie nadpisuj istniejącego konta.

## 2. Ustaw prawa formularzem

Obok czytelnika wybierz **Edytuj uprawnienia**.

W części praw do konkretnej bazy wybierz **z listy** `uczniowie_ZS5_lab` i przejdź do jej uprawnień.

Zaznacz tylko **SELECT** i zapisz.

Czytelnik będzie mógł odczytywać tabele tej jednej bazy.

Dla planisty również wybierz bazę laboratoryjną, ale nie zaznaczaj praw do wszystkich jej tabel.

Przejdź do części praw do konkretnej tabeli i ustaw kolejno:

| Tabela w `uczniowie_ZS5_lab` | SELECT | UPDATE |
| --- | --- | --- |
| `klasy` | tak | nie |
| `sale` | tak | nie |
| `przedmioty` | tak | nie |
| `zajecia` | tak | tak |

Przed każdym zapisem sprawdź nazwę konta, bazy i tabeli widoczną w formularzu.

Pozostałe pola praw pozostaw niezaznaczone.

Prawo do całej bazy obejmuje wszystkie jej tabele, a prawo do `zajecia` obejmuje tylko tę tabelę.

`INSERT` pozwala dodawać nowe wiersze, więc planista zmieniający istniejący plan nie potrzebuje tego prawa.

Do ustawiania i sprawdzania praw używamy formularza, bez dodatkowych poleceń diagnostycznych.

## 3. Zaloguj się jako czytelnik

Otwórz osobne okno prywatne przeglądarki i formularz logowania phpMyAdmin.

Zaloguj się kontem `zs5_czytelnik_lab` z jego własnym hasłem.

Na stronie głównej sprawdź nazwę użytkownika w informacjach o serwerze.

Nowa karta w oknie administratora nie jest osobnym kontem.

Jeżeli twoja instalacja automatycznie loguje administratora, poproś o przygotowanie logowania kontem ćwiczeniowym, zanim wykonasz próby.

Wybierz w panelu **`uczniowie_ZS5_lab` => SQL** i odczytaj zajęcia:

```sql
SELECT id_zajec, data_zajec, godzina_rozpoczecia FROM zajecia;
```
Odczyt ma się udać.

Znajdź identyfikator wtorkowego spotkania z poprzedniej lekcji.

Dalej używamy przykładowego `40`, które musisz zastąpić swoim wynikiem.

Jako czytelnik spróbuj zmienić godzinę tego jednego spotkania:

**Baza wybrana w panelu: `uczniowie_ZS5_lab`.**

```sql
UPDATE zajecia SET godzina_rozpoczecia = '08:15:00' WHERE id_zajec = 40;
```
Baza ma odmówić, ponieważ czytelnik nie otrzymał prawa `UPDATE`.

Gdy zapis mimo to działa, przerwij próbę i sprawdź z osobą prowadzącą konto oraz pola praw w formularzu.

## 4. Zaloguj się jako planista

Zamknij sesję czytelnika i zaloguj się w nowej sesji jako `zs5_planista_lab`.

Sprawdź nazwę użytkownika i wybierz bazę laboratoryjną.

Z własnym identyfikatorem wykonaj podgląd:

```sql
SELECT * FROM zajecia WHERE id_zajec = 40;
```
Jeśli widzisz dokładnie jedno właściwe spotkanie, wykonaj tę samą zmianę godziny:

**Baza wybrana w panelu: `uczniowie_ZS5_lab`.**

```sql
UPDATE zajecia SET godzina_rozpoczecia = '08:15:00' WHERE id_zajec = 40;
```

```sql
SELECT * FROM zajecia WHERE id_zajec = 40;
```
Planista ma otrzymać zgodę, a odczyt ma pokazać godzinę `08:15:00`.

Jeśli ta godzina była już zapisana, brak nowej zmiany wartości nie oznacza odmowy prawa.

## 5. Odbierz prawo zmiany i sprawdź ponownie

Zamknij sesję planisty.

W sesji administratora otwórz **Konta użytkowników => planista => Edytuj uprawnienia => `uczniowie_ZS5_lab` => `zajecia`**.

Odznacz **UPDATE**, zostaw **SELECT** i zapisz.

Zaloguj się ponownie jako planista w nowej sesji i wybierz bazę laboratoryjną.

Odczyt nadal ma działać:

```sql
SELECT * FROM zajecia WHERE id_zajec = 40;
```
Teraz spróbuj zmienić godzinę na `08:30:00`:

**Baza wybrana w panelu: `uczniowie_ZS5_lab`.**

```sql
UPDATE zajecia SET godzina_rozpoczecia = '08:30:00' WHERE id_zajec = 40;
```
Baza ma odmówić, a poprzednia godzina `08:15:00` ma pozostać.

## Ćwiczenie 1 - czy planista może czytać uczniów?

W nowej sesji planisty spróbuj odczytać imiona z `uczniowie`.

Najpierw przewidź wynik na podstawie tabelki uprawnień.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 1</summary>

W tabelce nie przyznaliśmy planiście praw do danych uczniów.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 1</summary>

```sql
SELECT imie FROM uczniowie;
```
Oczekujesz odmowy odczytu.

Prawo do tabeli `zajecia` nie daje automatycznie praw do `uczniowie`.

Nie dodawaj nowego prawa tylko po to, aby oczekiwana odmowa zniknęła.

</details>

## Ćwiczenie 2 - czy odmowa cofnęła poprzednią zmianę?

Po odrzuconej próbie ustawienia `08:30:00` odczytaj to samo spotkanie.

Wyjaśnij, dlaczego jego godzina powinna nadal wynosić `08:15:00`.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 2</summary>

Odebranie prawa nie cofa zapisu wykonanego wcześniej, gdy konto miało to prawo.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 2</summary>

```sql
SELECT id_zajec, godzina_rozpoczecia FROM zajecia WHERE id_zajec = 40;
```
Odczyt pokaże `08:15:00`.

Ta zmiana wcześniej się udała, natomiast próba ustawienia `08:30:00` została odrzucona.

</details>

## Zadanie samodzielne - dobierz prawo do działania

Osoba ma tylko przenosić istniejące zajęcia do innej sali.

Czy potrzebuje `SELECT`, `UPDATE` i `INSERT`, czy wystarczą dwa z tych praw?

Wskaż tabelę, której dotyczy zmiana.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie samodzielne</summary>

Odczyt pozwala znaleźć spotkanie, a zmiana nie tworzy nowego wiersza.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie samodzielne</summary>

Potrzebuje `SELECT` do odczytu potrzebnych danych i `UPDATE` do tabeli `zajecia`.

Nie potrzebuje `INSERT`, ponieważ nie dodaje nowego spotkania.

Nie musi też otrzymać prawa zmiany wszystkich tabel bazy.

</details>

## 6. Usuń tylko konta ćwiczeniowe

Zamknij sesje obu kont ćwiczeniowych.

Jako administrator otwórz **Konta użytkowników** i zaznacz wyłącznie dwa konta utworzone do tej lekcji.

Wybierz ich usunięcie bez usuwania baz danych.

Spróbuj nowego logowania każdą z tych nazw z używanym wcześniej hasłem.

Nowe logowanie ma zostać odrzucone, choć dane planu pozostają w bazie.

Konto do logowania i wiersze zajęć to dwie różne rzeczy.
