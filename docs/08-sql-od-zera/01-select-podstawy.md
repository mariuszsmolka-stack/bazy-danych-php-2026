---
title: "Pierwszy SELECT"
---

<a id="sql-0a---pierwsze-zapytanie-select"></a>

# Pierwszy SELECT

Przygotowujesz listę uczestników wycieczki.
Czy na kartce z samymi nickami potrzebujesz także numerów i punktów?
Wybierz potrzebne informacje, zanim zapiszesz zapytanie.
Pracuj w phpMyAdmin na niezmienionej bazie `Islandia`, w zakładce **SQL**.

<a id="1-zobacz-całą-tabelę"></a>
<a id="2-wybierz-jedną-kolumnę"></a>

## Dane, które już są w tabeli

Tabela `turysci` zawiera 13 osób i trzy kolumny.
Poniższe wiersze pochodzą z importu `baza1.sql`, nie z dodatkowej bazy.

| idTurysta | nick | punkty |
| --- | --- | --- |
| 1 | Ewa | 23 |
| 2 | Monika | 4 |
| 3 | Janek | 12 |
| 4 | Krzysiek | 5 |
| 5 | Paula | 23 |
| 6 | Ania | 7 |
| 7 | Ela | 51 |
| 8 | Piotrek | 21 |
| 9 | Tomek | 46 |
| 10 | Grzesiek | 45 |
| 11 | Ola | 31 |
| 12 | Jowita | 11 |
| 13 | Adam | 11 |

Kolejność tych wierszy nie jest ustalona.

## Wszystkie pola czy tylko potrzebne?

Najpierw obejrzyj całą tabelę:

```sql
SELECT * FROM turysci;
```

Wynik ma **13 wierszy i 3 kolumny**, jak w zestawieniu powyżej.
`SELECT` wybiera kolumny, `FROM turysci` wskazuje tabelę, a `*` oznacza wszystkie jej kolumny.
Na listę nicków wystarczy jedna z nich:

```sql
SELECT nick
FROM turysci;
```

Wynik ma **13 wierszy i jedną kolumnę** `nick`, zawierającą wszystkie nicki z zestawienia.
Nikt nie zniknął; zmieniło się tylko to, co pokazujesz o każdej osobie.

Na innym wydruku potrzebujesz nicka i punktów, bez numeru osoby.
Które nazwy wpiszesz po `SELECT`?

```sql
SELECT nick, punkty
FROM turysci;
```

Otrzymasz **13 wierszy i 2 kolumny**: `nick`, potem `punkty`.
Nazwy oddzielamy przecinkiem.
Kolejność nazw w `SELECT` ustala kolejność kolumn.
Nie ustala kolejności wierszy; bez `ORDER BY` nie zakładamy, kto będzie pierwszy.
Typowy błąd to wpisanie nazwy tabeli zamiast kolumny albo użycie `*`, gdy potrzebne są tylko dwa pola.

<a id="4-ćwiczenia"></a>

## Ćwiczenia

<a id="ćwiczenie-1---same-punkty"></a>
<a id="ćwiczenie-2---numer-i-nick"></a>

### Ćwiczenie 1 - czy powtarzające się punkty znikną?

Przewidź liczbę kolumn i wierszy po `SELECT punkty FROM turysci;`.
Ewa i Paula mają po 23 punkty.
Czy zobaczysz obie wartości, czy jedną?
Uruchom zapytanie i porównaj z przewidywaniem.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Oddziel wybór kolumn od usuwania powtórzeń. W tym zapytaniu nie ma polecenia usuwającego powtórzenia.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT punkty
FROM turysci;
```
Wynik ma **1 kolumnę i 13 wierszy**.
Wartość `23` pojawia się dwa razy, tak samo `11`.
Wybranie jednej kolumny nie scala osób.

</details>

<a id="3-wybierz-dwie-kolumny"></a>

### Ćwiczenie 2 - tabela i kolumny zamieniły się rolami

Chcesz otrzymać identyfikator i nick każdej osoby, bez punktów.
Ktoś zapisał błędnie `SELECT turysci FROM idTurysta, nick;`.
Nie zmieniaj danych ani nazw pól.
Popraw zapytanie i sprawdź, czy wynik ma dwie właściwe kolumny i 13 wierszy.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Wskaż, która nazwa oznacza całą tabelę, a które nazwy są nagłówkami jej kolumn.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT idTurysta, nick
FROM turysci;
```
Po `SELECT` znajdują się nazwy pól, a po `FROM` nazwa tabeli.
Wynik nie zawiera punktów.
Błędna wersja każe bazie szukać tabel o nazwach kolumn.

</details>
