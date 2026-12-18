---
title: "Lista wartości z IN"
---

<a id="sql-0f---in-oraz-not-in"></a>
<a id="ćwiczenie-1---or-i-in"></a>

# Lista wartości z IN

Do losowania zaproszono osoby z dokładnie 11, 23 lub 45 punktami.
Czy chodzi o wszystkie liczby pomiędzy 11 a 45, czy tylko trzy wskazane wartości?
W danych Janek ma 12, Piotrek 21, a Grzesiek 45 punktów.
Najpierw zdecyduj, kto powinien zostać.
Pracuj w phpMyAdmin na niezmienionej bazie `Islandia`, w zakładce **SQL**.

<a id="1-cztery-albo-pięć-punktów"></a>
<a id="3-pomiń-wskazane-punkty"></a>

## Jeden zestaw, jedna sprawdzana kolumna

Zamiast powtarzać `punkty = 11 OR punkty = 23 OR punkty = 45`, zapisz listę:

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty IN (11, 23, 45);
```

| nick | punkty |
| --- | --- |
| Ewa | 23 |
| Paula | 23 |
| Grzesiek | 45 |
| Jowita | 11 |
| Adam | 11 |

Kolejność tych wierszy nie jest ustalona.

`IN` sprawdza przynależność do podanego zestawu.
Wynik ma **5 osób**, bo dwie mają 11 i dwie 23 punkty.
Janek i Piotrek odpadają: ich wartości są między granicami, ale nie ma ich na liście.
W nawiasie oddzielamy **wartości** przecinkami, nie powtarzamy nazwy kolumny.

## Zestaw wykluczeń

Co zrobić, jeśli te trzy wyniki zostały już obsłużone i szukamy pozostałych?

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty NOT IN (11, 23, 45);
```

Zostaje **8 osób**: Monika, Janek, Krzysiek, Ania, Ela, Piotrek, Tomek i Ola, bez ustalonej kolejności.
`NOT IN` odrzuca każdy wiersz z wartością należącą do listy.
Lista nie ustala kolejności wyniku i nie oznacza przedziału.
Brakującymi wartościami `NULL` na liście zajmiemy się w osobnej lekcji.

<a id="4-ćwiczenia"></a>

## Ćwiczenia

### Ćwiczenie 1 - czy kolejność listy sortuje wynik?

Ktoś zmienił listę `(11, 23, 45)` na `(45, 11, 23)`, żeby najpierw zobaczyć osoby z 45 punktami.
Przewidź, czy zmieni się zbiór osób i czy taki zapis gwarantuje ich kolejność.
Wykonaj oba odczyty i porównaj zawartość, nie sam układ na jednym ekranie.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Lista służy do sprawdzania przynależności. Przypomnij sobie, co SQL obiecywał o kolejności bez sortowania.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty IN (45, 11, 23);
```
Zbiór pozostaje taki sam: Ewa, Paula, Grzesiek, Jowita i Adam.
Żadna z tych wersji nie gwarantuje kolejności wierszy.
Do jej ustalania służy `ORDER BY`, a nie położenie liczby wewnątrz `IN`.

</details>

<a id="2-dwa-nicki"></a>
<a id="ćwiczenie-3---pomiń-dwa-wyniki"></a>

### Ćwiczenie 2 - jeden tekst czy dwa?

Chcesz otrzymać nicki Ani i Adama.
Warunek `nick IN ('Ania, Adam')` daje pusty wynik.
Wyjaśnij różnicę między jednym napisem a dwoma elementami listy, popraw zapytanie i sprawdź liczbę wierszy.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Przecinek wewnątrz jednej pary apostrofów staje się częścią napisu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick
FROM turysci
WHERE nick IN ('Ania', 'Adam');
```

| nick |
| --- |
| Ania |
| Adam |

Kolejność tych wierszy nie jest ustalona.
Dwa teksty mają osobne apostrofy.
W danych nie ma osoby o nicku `Ania, Adam`.

</details>

<a id="ćwiczenie-2---wartości-tekstowe"></a>

### Ćwiczenie 3 - wyklucz dwie wartości

Pokaż `nick` i `punkty` osób, które nie mają ani 11, ani 23 punktów.
Nie łącz zaprzeczeń przez `OR`; użyj jednej listy wykluczeń.
Przed wykonaniem wskaż cztery osoby, które powinny odpaść.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Jedna wartość na liście może pasować do więcej niż jednej osoby.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty NOT IN (11, 23);
```
Odpadają Ewa i Paula (23) oraz Jowita i Adam (11).
Wynik ma **9 osób**.
Wykluczasz wartości, a nie cztery konkretne ID.

</details>
