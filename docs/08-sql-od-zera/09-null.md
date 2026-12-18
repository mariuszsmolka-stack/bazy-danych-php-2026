---
title: "Brak danych: NULL"
---

<a id="sql-0i---null-is-null-i-is-not-null"></a>
<a id="2-szukaj-przez-is-null"></a>

# Brak danych: NULL

Przeglądasz opisy miejsc turystycznych.
Czy pusty opis, brak znanej wartości i liczba zero mówią to samo?
Najpierw ustal, jakich danych naprawdę szukasz.
Pracuj w phpMyAdmin na niezmienionej bazie `Islandia`, w zakładce **SQL**.

<a id="1-brak-wartości-to-nie-zero"></a>
<a id="4-pułapka-not-in"></a>

## Trzy różne wartości

W tabeli `obiekty` część opisów ma zapisany pusty tekst `''`.
Nie ma w niej opisu z `NULL`; także wszyscy turyści mają zapisane punkty.
Żeby zobaczyć sam brak wartości bez zmiany importu, uruchom jawny przykład:

```sql
SELECT NULL AS brak_wartosci, 0 AS zero, '' AS pusty_tekst;
```

| brak_wartosci | zero | pusty_tekst |
| --- | --- | --- |
| `NULL` | 0 | `''` |

`NULL` oznacza brak wartości, `0` jest znaną liczbą, a `''` znanym tekstem o długości zero.
Nie dopisujemy fikcyjnych rekordów do tabeli.
`SELECT` może obliczyć wartości bez `FROM`, a `AS` nadaje nagłówki wynikowi.

## Który warunek sprawdza brak?

Porównaj trzy wartości pytaniem „czy jej brakuje?”:

```sql
SELECT NULL IS NULL AS brak, 0 IS NULL AS zero, '' IS NULL AS pusty;
```

| brak | zero | pusty |
| --- | --- | --- |
| 1 | 0 | 0 |

`1` oznacza prawdę, `0` fałsz.
Do szukania brakującej wartości służy `IS NULL`, a do zapisanej `IS NOT NULL`.

Sprawdź dwa różne pytania o rzeczywiste opisy:

```sql
SELECT idObiekt, nazwa FROM obiekty WHERE opis = '';
```

Otrzymasz **14 wierszy** z pustym tekstem w `opis`, m.in. Kadamaian i K2.

```sql
SELECT idObiekt, nazwa FROM obiekty WHERE opis IS NULL;
```

Tutaj otrzymasz **0 wierszy**.
Pytania są różne, dlatego inne wyniki są prawidłowe.

<a id="3-dlaczego-nie--null"></a>
<a id="ćwiczenie-1---prawda-czy-nie-wiadomo"></a>

## Dlaczego nie znak równości?

Nie znamy wartości ukrytej za `NULL`, więc zwykłe porównanie z nią też jest nierozstrzygnięte:

```sql
SELECT NULL = NULL AS rowne, NULL <> NULL AS rozne;
```

Oba wyniki to `NULL`, czyli „nie wiadomo” (`UNKNOWN`).
`WHERE` zachowuje tylko wiersze z warunkiem prawdziwym; fałsz i „nie wiadomo” odpadają.
Typowy błąd to `= NULL` lub traktowanie pustego tekstu jak braku wartości.

<a id="5-ćwiczenia"></a>

## Ćwiczenia

<a id="ćwiczenie-2---zapisane-punkty"></a>
<a id="ćwiczenie-3---brak-wyniku"></a>

### Ćwiczenie 1 - brak czy nierozstrzygnięte porównanie?

Przewidź wynik `SELECT 5 = NULL AS wynik;`.
Następnie zapisz osobny odczyt, który naprawdę odpowiada na pytanie, czy wartości `5` brakuje.
Porównaj wyniki, nie zmieniając tabel.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Zwykła równość i sprawdzenie braku są dwiema różnymi czynnościami.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT 5 = NULL AS wynik;
```

```sql
SELECT 5 IS NULL AS wynik;
```
Pierwszy wynik to `NULL`, drugi `0`.
Liczba 5 jest znana i nie jest brakiem wartości.

</details>

### Ćwiczenie 2 - raport niegotowych opisów jest pusty

Zamówiono listę `idObiekt, nazwa` miejsc z opisem zapisanym jako pusty tekst.
Autor użył `WHERE opis IS NULL` i zgłosił, że nie ma nic do uzupełnienia.
Zdecyduj, czy odczyt sprawdził właściwą sytuację, popraw go i porównaj liczbę wierszy.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Ustal, jaką konkretnie wartość zapisano w nieuzupełnionych opisach tego importu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT idObiekt, nazwa FROM obiekty WHERE opis = '';
```
Wynik ma 14 wierszy zamiast zera.
W tym zadaniu szukamy pustego tekstu, więc potrzebne jest `= ''`, nie `IS NULL`.

</details>

### Ćwiczenie 3 - nieznana wartość na liście wykluczeń

Przewidź wynik dwóch wyrażeń: `1 NOT IN (2, 3)` i `1 NOT IN (2, NULL)`.
Czy dopisanie nieznanej wartości daje pewność, że 1 nie należy do listy?
Uruchom dwa odczyty bez tabeli.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Jedno porównanie na drugiej liście pozostaje nierozstrzygnięte.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT 1 NOT IN (2, 3) AS wynik;
```

```sql
SELECT 1 NOT IN (2, NULL) AS wynik;
```
Pierwszy wynik to 1, drugi `NULL`.
Nie znamy drugiego elementu, więc nie możemy wykluczyć, że był równy 1.
Gdy taki warunek jest w `WHERE`, nie przepuszcza wiersza.
Nie dodawaj `NULL` do listy `NOT IN`, aby zwyczajnie wykluczyć znane wartości.

</details>
