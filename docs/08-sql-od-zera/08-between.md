---
title: "Zakres wartości z BETWEEN"
---

<a id="sql-0h---between-i-not-between"></a>

# Zakres wartości z BETWEEN

Do etapu kwalifikują się wyniki od 11 do 23 punktów, razem z granicami.
Czy Janek z 12 i Piotrek z 21 punktami mają odpaść tylko dlatego, że nie trafili dokładnie w granice?
To całe pasmo wartości, a nie lista dwóch liczb.
Pracuj w phpMyAdmin na niezmienionej bazie `Islandia`, w zakładce **SQL**.

## Przedział zawiera obie granice

W danych Jowita i Adam mają po 11, Janek 12, Piotrek 21, a Ewa i Paula po 23 punkty.
Zdecyduj o każdej z tych osób, a potem wykonaj:

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty BETWEEN 11 AND 23;
```

| nick | punkty |
| --- | --- |
| Ewa | 23 |
| Janek | 12 |
| Paula | 23 |
| Piotrek | 21 |
| Jowita | 11 |
| Adam | 11 |

Kolejność tych wierszy nie jest ustalona.

Otrzymasz **6 osób**, w tym osoby z obu granic.
`BETWEEN 11 AND 23` oznacza to samo co `punkty >= 11 AND punkty <= 23`.
Słowo `AND` wewnątrz tej konstrukcji oddziela początek przedziału od końca.
`IN (11, 23)` pomijałoby Janka i Piotrka, bo dopuszczałoby tylko dwie wymienione wartości.

<a id="3-wybierz-wartości-poza-przedziałem"></a>
<a id="ćwiczenie-2---poza-przedziałem"></a>

## Co zostaje poza pasmem?

Jeżeli chcesz pozostałe wyniki, zaprzecz całemu przedziałowi:

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty NOT BETWEEN 11 AND 23;
```

| nick | punkty |
| --- | --- |
| Monika | 4 |
| Krzysiek | 5 |
| Ania | 7 |
| Ela | 51 |
| Tomek | 46 |
| Grzesiek | 45 |
| Ola | 31 |

Kolejność tych wierszy nie jest ustalona.

Zostaje **7 osób**.
Wyniki 11 i 23 nie należą do dopełnienia, bo weszły do przedziału.
Typowe błędy to pomylenie `IN` z przedziałem i podanie granic w odwrotnej kolejności.

<a id="4-ćwiczenia"></a>

## Ćwiczenia

<a id="1-podaj-dwie-granice"></a>
<a id="ćwiczenie-1---od-4-do-7"></a>
<a id="ćwiczenie-3---wybierz-warunek"></a>

### Ćwiczenie 1 - odwrócone granice

Szukasz `nick, punkty` osób z wynikiem od 4 do 7 włącznie.
Autor zapisał `punkty BETWEEN 7 AND 4` i nikogo nie znalazł.
Napraw granice i sprawdź, czy w wyniku są także osoby z dokładnie 4 i 7 punktami.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

BETWEEN nie przestawia automatycznie podanych końców.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty BETWEEN 4 AND 7;
```

| nick | punkty |
| --- | --- |
| Monika | 4 |
| Krzysiek | 5 |
| Ania | 7 |

Kolejność tych wierszy nie jest ustalona.
Monika i Ania potwierdzają włączenie obu granic.
Pierwotna wersja wymagałaby jednocześnie wartości co najmniej 7 i najwyżej 4, więc daje zero wierszy.

</details>

<a id="2-zapisz-ten-sam-przedział-krócej"></a>

### Ćwiczenie 2 - lista czy cały przedział?

Regulamin dopuszcza wszystkie wyniki od 45 do 51, z granicami.
Porównaj `IN (45, 51)` z odpowiednim `BETWEEN`.
Zapisz oba zapytania zwracające `nick, punkty` i wskaż rzeczywisty rekord, na którym widać różnicę.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź Tomka, zamiast porównywać tylko dwie skrajne liczby.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty IN (45, 51);
```

| nick | punkty |
| --- | --- |
| Ela | 51 |
| Grzesiek | 45 |

Kolejność tych wierszy nie jest ustalona.

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty BETWEEN 45 AND 51;
```

| nick | punkty |
| --- | --- |
| Ela | 51 |
| Tomek | 46 |
| Grzesiek | 45 |

Kolejność tych wierszy nie jest ustalona.
Tomek ma 46 punktów.
Pasuje do przedziału, ale nie do listy zawierającej tylko 45 i 51.

</details>

### Ćwiczenie 3 - bez obu granic

Tym razem szukasz wyników większych od 11 i mniejszych od 23.
Pokaż `nick, punkty`, bez osób dokładnie na granicach.
Zdecyduj, czy zwykłe `BETWEEN` nadal spełnia polecenie; jeśli nie, dobierz dwa porównania.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Nie zmieniaj przedziału na listę istniejących w nim wyników. Zapisz regułę, która działa także dla innych liczb.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty > 11 AND punkty < 23;
```

| nick | punkty |
| --- | --- |
| Janek | 12 |
| Piotrek | 21 |

Kolejność tych wierszy nie jest ustalona.
Zostają Janek i Piotrek.
Operatory `>` i `<` wykluczają granice, których zwykłe `BETWEEN` nie pomija.

</details>
