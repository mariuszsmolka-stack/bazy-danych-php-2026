---
title: "Unikalne wyniki z DISTINCT"
---

<a id="sql-0k---distinct-usuwamy-powtórzenia"></a>

# Unikalne wyniki z DISTINCT

Tworzysz listę występujących wyników punktowych, a nie listę osób.
Czy 23 punkty trzeba na niej pokazać dwa razy tylko dlatego, że zdobyły je Ewa i Paula?
W tabeli jest 13 turystów; wartości 11 oraz 23 powtarzają się po dwa razy.
Pracuj w phpMyAdmin na niezmienionej bazie `Islandia`, w zakładce **SQL**.

<a id="jedna-kolumna"></a>

## Zmieniasz wynik, nie tabelę

Zwykły `SELECT punkty FROM turysci;` pokazuje 13 wierszy.
Jeżeli każda różna liczba ma wystąpić tylko raz, zdecyduj się na `DISTINCT`:

```sql
SELECT DISTINCT punkty
FROM turysci;
```

| punkty |
| --- |
| 23 |
| 4 |
| 12 |
| 5 |
| 7 |
| 51 |
| 21 |
| 46 |
| 45 |
| 31 |
| 11 |

Kolejność tych wierszy nie jest ustalona.

Wynik ma **11 wierszy**.
Nie kasujesz żadnej osoby; usuwane są wyłącznie powtórzone wiersze wyniku zapytania.
Nie otrzymujesz jeszcze informacji, ile osób ma daną liczbę punktów.
Do liczenia grup wrócimy po lekcjach o złączeniach.

<a id="dwie-kolumny"></a>

## Co się stanie po dodaniu drugiej kolumny?

Ewa i Paula mają tę samą punktację, ale różne nicki.
Czy te dwa wiersze nadal są identyczne, gdy pokażesz także nick?

```sql
SELECT DISTINCT nick, punkty
FROM turysci;
```

Wynik ma **13 wierszy**, bo każda para `nick, punkty` jest w tych danych inna.
`Ewa, 23` różni się od `Paula, 23`.
`DISTINCT` porównuje cały wybrany zestaw kolumn, a nie każdą kolumnę osobno.

Sprawdź potem `SELECT idTurysta, nick, punkty FROM turysci;`.
Nadal zobaczysz 13 osób, w tym obie z wynikiem 23.
Bez ORDER BY żaden z tych odczytów nie gwarantuje kolejności wierszy.
Typowy błąd to oczekiwanie, że DISTINCT zmieni tabelę albo usunie powtórzone punkty pomimo pokazania różnych nicków.

## Ćwiczenia

<a id="ćwiczenie-1"></a>
<a id="ćwiczenie-2"></a>
<a id="ćwiczenie-3"></a>

### Ćwiczenie 1 - lista do wyboru państwa

Z tabeli `obiekty` przygotuj alfabetyczną listę różnych wartości `panstwo`, po jednej kolumnie i bez powtórzeń.
Nie poprawiaj importu.
W danych występuje także `Nairobi`; w raporcie pokaż wartość zapisaną w bazie, nawet jeśli nie jest nazwą państwa.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Pytanie dotyczy listy dostępnych wartości, a nie liczby obiektów w każdej z nich.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT DISTINCT panstwo FROM obiekty ORDER BY panstwo;
```

| panstwo |
| --- |
| Chiny |
| Islandia |
| Japonia |
| Laos |
| Malezja |
| Maroko |
| Nairobi |
| Nepal |
| Pakistan |
| Polska |
| Tanzania |
| USA |
To 12 różnych wartości kolumny, nie gwarancja 12 poprawnych nazw państw.

</details>

### Ćwiczenie 2 - dlaczego znów jest trzynaście?

Przewidź liczbę wierszy po `SELECT DISTINCT idTurysta, punkty FROM turysci;`.
Nie usuwaj ID z zapytania tylko po to, żeby otrzymać mniej wierszy.
Wyjaśnij, co sprawia, że dwa wiersze z punktacją 11 są tu różne.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Zidentyfikuj obie osoby i porównaj wszystkie wybrane kolumny, nie samą punktację.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT DISTINCT idTurysta, punkty
FROM turysci;
```
Otrzymasz **13 wierszy**.
Jowita ma ID 12, a Adam 13; pary `(12, 11)` i `(13, 11)` są różne.
Jedna liczba punktów może więc pozostać w wielu wynikowych wierszach.

</details>

### Ćwiczenie 3 - różne pary po filtrowaniu

Pokaż różne pary `panstwo, idRodzaj` tylko dla obiektów z Islandii.
Uporządkuj je rosnącym `idRodzaj`.
Nie zastępuj oznaczenia rodzaju nazwą z innej tabeli; łączenie tabel będzie kolejnym etapem.
Przewidź, czy dziewięć obiektów musi dać dziewięć par.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Najpierw ogranicz obiekty do państwa. Potem usuń identyczne pary wybranych wartości.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT DISTINCT panstwo, idRodzaj FROM obiekty WHERE panstwo = 'Islandia' ORDER BY idRodzaj;
```

| panstwo | idRodzaj |
| --- | --- |
| Islandia | 10 |
| Islandia | 11 |
| Islandia | 13 |
| Islandia | 14 |
| Islandia | 15 |
Wynik ma 5 par, choć obiektów Islandii jest 9.
Kilka obiektów należy do tego samego rodzaju.

</details>
