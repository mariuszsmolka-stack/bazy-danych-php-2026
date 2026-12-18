---
title: "Filtrowanie przez WHERE"
---

<a id="sql-0b---where-wybieramy-rekordy"></a>

# Filtrowanie przez WHERE

Na liście są wszyscy uczestnicy, ale potrzebujesz karty Ewy.
Czy wystarczy usunąć kolumny z `SELECT`, żeby pozostała tylko ta osoba?
W tabeli nadal jest 13 turystów; rekord Ewy ma `idTurysta = 1`, `nick = Ewa`, `punkty = 23`.
Pracuj w phpMyAdmin na niezmienionej bazie `Islandia`, w zakładce **SQL**.

<a id="1-znajdź-jedną-osobę"></a>
<a id="2-porównaj-liczby"></a>
<a id="3-większe-i-mniejsze"></a>

## Kolumny to nie wiersze

Zdecyduj osobno, **co pokażesz** i **kogo wybierzesz**.
Chcesz widzieć nick i punkty, ale tylko dla Ewy:

```sql
SELECT nick, punkty
FROM turysci
WHERE nick = 'Ewa';
```

| nick | punkty |
| --- | --- |
| Ewa | 23 |

`SELECT nick, punkty` wybiera kolumny.
`WHERE nick = 'Ewa'` sprawdza każdy wiersz i pozostawia spełniający warunek.
Tekst zapisujemy w apostrofach; liczba w prostym porównaniu ich nie potrzebuje.

## Czy kolumna warunku musi być na wydruku?

Ewa i Paula mają po 23 punkty.
Chcesz wypisać tylko ich nicki, a punkty wykorzystać do wyboru osób.
Zdecyduj, gdzie umieścić nazwę `punkty`:

```sql
SELECT nick
FROM turysci
WHERE punkty = 23;
```

| nick |
| --- |
| Ewa |
| Paula |

Kolejność tych wierszy nie jest ustalona.

Kolumna użyta w warunku nie musi występować w `SELECT`.
Typowy błąd to zmiana samej listy kolumn z nadzieją, że odfiltruje osoby.
`SELECT punkty FROM turysci;` nadal zwraca wszystkich 13 turystów.
Na tej lekcji używamy jednego warunku równości.
Granice typu „co najmniej” rozstrzygniesz w następnej lekcji o porównywaniu wartości.

<a id="4-ćwiczenia"></a>

## Ćwiczenia

<a id="ćwiczenie-1---paula"></a>
<a id="ćwiczenie-2---najwyżej-5-punktów"></a>
<a id="ćwiczenie-3---więcej-niż-45-punktów"></a>

### Ćwiczenie 1 - dwie różne poprawki

Raport ma pokazywać tylko nicki osób z 23 punktami.
Porównaj `SELECT nick FROM turysci;` z `SELECT nick, punkty FROM turysci WHERE punkty = 23;`.
Wskaż, co każdy z nich robi niezgodnie z zamówieniem, i zapisz poprawne zapytanie.
Sprawdź zarówno nagłówki, jak i osoby w wyniku.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Jedna wersja pomija ograniczenie wierszy, druga pokazuje dodatkową kolumnę.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick
FROM turysci
WHERE punkty = 23;
```
Pierwsza wersja pokazuje 13 osób zamiast dwóch.
Druga wybiera właściwe osoby, ale niepotrzebnie pokazuje punkty.
Poprawny wynik to jedna kolumna z Ewą i Paulą, bez ustalonej kolejności.

</details>

### Ćwiczenie 2 - pusto nie znaczy błąd składni

W zestawieniu danych nie ma nicka `Mewa`.
Przewidź, co pokaże poniższe zapytanie, i uruchom je.
Czy trzeba „naprawiać” `SELECT`, żeby poprawnie zgłosić brak takiej osoby?

```sql
SELECT nick, punkty
FROM turysci
WHERE nick = 'Mewa';
```

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź warunek w każdym z 13 wierszy, zamiast dopisywać brakującą osobę.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Wynik ma **0 wierszy**.
Zapytanie jest poprawne, ale żaden nick nie spełnia warunku.
Nie dopisujemy danych, żeby uzyskać wynik.

</details>
