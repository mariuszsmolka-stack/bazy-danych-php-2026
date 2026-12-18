---
title: "Sortowanie i LIMIT"
---

<a id="sql-0d---sortowanie-i-ograniczanie-wyników"></a>

# Sortowanie i LIMIT

Na dyplomy jest pięć miejsc.
Wygrywa większa liczba punktów, a przy remisie pierwszeństwo ma mniejsze ID.
Ewa i Paula mają po 23 punkty; tylko jedna zmieści się na końcu piątki.
Jak zapewnić wynik zgodny z regułą, zamiast polegać na przypadkowym układzie tabeli?
Pracuj w phpMyAdmin na niezmienionej bazie `Islandia`, w zakładce **SQL**.

<a id="1-od-największej-liczby-punktów"></a>
<a id="2-od-najmniejszej-liczby-punktów"></a>

## Najpierw ustal pierwszeństwo

W danych Ela ma 51, Tomek 46, Grzesiek 45, Ola 31 punktów.
Ewa z ID 1 i Paula z ID 5 remisują na kolejnym miejscu.
Zdecyduj, która dostanie piąty dyplom, a potem wykonaj:

```sql
SELECT nick, punkty
FROM turysci
ORDER BY punkty DESC, idTurysta ASC
LIMIT 5;
```

| nick | punkty |
| --- | --- |
| Ela | 51 |
| Tomek | 46 |
| Grzesiek | 45 |
| Ola | 31 |
| Ewa | 23 |

`ORDER BY punkty DESC` ustawia większe wyniki wcześniej.
`idTurysta ASC` rozstrzyga remis rosnącym ID.
`LIMIT 5` pozostawia najwyżej pięć pierwszych wierszy tak uporządkowanego wyniku.
Ewa otrzymuje piąte miejsce; Paula odpada przez regułę remisu.
ID jest unikalne, więc po jego uwzględnieniu kolejność jest jednoznaczna.

## Kolejność to nie filtr

`ASC` oznacza rosnąco, a `DESC` malejąco.
Bez `LIMIT` sortowanie nadal pokazałoby wszystkich 13 turystów, tylko w innej kolejności.
Samo `LIMIT 5` bez `ORDER BY` nie oznacza „pięciu najlepszych”.
Typowy błąd to sortowanie tylko po punktach i oczekiwanie ustalonej osoby na granicy remisu.
Napisz drugie kryterium, jeśli reguła wyboru go wymaga.

<a id="4-ćwiczenia"></a>

## Ćwiczenia

<a id="ćwiczenie-2---pięć-najwyższych-wyników"></a>

### Ćwiczenie 1 - odczytaj odwrotny ranking

Przewidź trzy wiersze i ich kolejność, zanim wykonasz zapytanie:

```sql
SELECT nick, punkty
FROM turysci
ORDER BY punkty ASC, idTurysta ASC
LIMIT 3;
```

Czy ASC zmieniło punktację, czy tylko układ wyniku?

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Najmniejsza liczba ma być pierwsza. LIMIT zadziała dopiero na uporządkowanym wyniku.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

| nick | punkty |
| --- | --- |
| Monika | 4 |
| Krzysiek | 5 |
| Ania | 7 |
To Monika, Krzysiek i Ania w podanej kolejności.
Dane w tabeli się nie zmieniły; ASC ustaliło kolejność, a LIMIT ograniczył wynik.

</details>

<a id="3-pokaż-tylko-trzy-osoby"></a>
<a id="ćwiczenie-1---trzy-najniższe-wyniki"></a>

### Ćwiczenie 2 - trzy wiersze to niekoniecznie podium

Zapytanie `SELECT nick, punkty FROM turysci LIMIT 3;` ma rzekomo pokazać podium.
Wyjaśnij, czego nie gwarantuje, i popraw je zgodnie z regułą większych punktów oraz mniejszego ID przy remisie.
Porównaj wynik z trzema największymi wartościami w danych.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Ograniczenie liczby wierszy nie mówi, które osoby mają być pierwsze.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
ORDER BY punkty DESC, idTurysta ASC
LIMIT 3;
```

| nick | punkty |
| --- | --- |
| Ela | 51 |
| Tomek | 46 |
| Grzesiek | 45 |
Samo LIMIT nie wybiera najlepszych.
Poprawny ranking zaczyna się od Eli, Tomka i Grześka.

</details>

### Ćwiczenie 3 - zmieniono regulamin remisu

Pozostaje pięć dyplomów i pierwszeństwo większych punktów.
Teraz przy równych punktach nick późniejszy alfabetycznie ma być pierwszy, a dopiero przy takim samym nicku decyduje mniejsze ID.
Pokaż `nick, punkty`, zachowaj pięć miejsc i sprawdź, kto zastąpi Ewę.
Nie odwracaj całego rankingu.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Każda kolumna ORDER BY ma własny kierunek. Zmieniło się tylko rozstrzygnięcie remisu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
ORDER BY punkty DESC, nick DESC, idTurysta ASC
LIMIT 5;
```

| nick | punkty |
| --- | --- |
| Ela | 51 |
| Tomek | 46 |
| Grzesiek | 45 |
| Ola | 31 |
| Paula | 23 |
Piąta jest teraz Paula, przed Ewą przy remisie 23 punktów.
Pierwsze cztery osoby pozostają bez zmian, bo mają różne, wyższe wyniki.

</details>
