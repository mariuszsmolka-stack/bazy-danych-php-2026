---
title: "Kolejność warunków"
---

<a id="sql-0j---and-or-not-i-kolejność-warunków"></a>
<a id="1-trzy-sposoby-łączenia-warunków"></a>
<a id="2-kolejność-not-and-or"></a>

# Kolejność warunków

Raport miał pokazać Ewę lub Olę, ale tylko z wynikiem ponad 30 punktów.
Na ekranie są obie, choć Ewa ma 23, a Ola 31 punktów.
Który fragment zapytania przepuścił Ewę?
Znasz już osobno `AND`, `OR`, `NOT` i `LIKE`.
Teraz diagnozujesz wynik, który nie zgadza się z zamówieniem.
Pracuj w phpMyAdmin na niezmienionej bazie `Islandia`, w zakładce **SQL**.

<a id="3-nawias-zmienia-wynik"></a>
<a id="4-połącz-and-or-i-not"></a>

## Zapytanie działa, lecz odpowiada na inne pytanie

Najpierw przewidź wynik wersji bez nawiasu:

```sql
SELECT nick, punkty
FROM turysci
WHERE nick = 'Ewa' OR nick = 'Ola' AND punkty > 30;
```

| nick | punkty |
| --- | --- |
| Ewa | 23 |
| Ola | 31 |

Kolejność tych wierszy nie jest ustalona.

`AND` wiąże mocniej niż `OR`.
Baza odczytuje to jako `nick = 'Ewa' OR (nick = 'Ola' AND punkty > 30)`.
Ewa spełnia pierwszy człon i nie musi spełniać warunku o punktach.
To poprawna składnia, ale inna reguła niż zamówiona.

## Obejmij warunkiem obie możliwości

Jak zapisać wymaganie, żeby punkty dotyczyły także Ewy?

```sql
SELECT nick, punkty
FROM turysci
WHERE (nick = 'Ewa' OR nick = 'Ola') AND punkty > 30;
```

| nick | punkty |
| --- | --- |
| Ola | 31 |

Zostaje tylko Ola.
Ewa jest rzeczywistym rekordem pokazującym różnicę między wynikami.
Gdyby obie osoby miały ponad 30 punktów, sam ten test nie wykryłby pomyłki.
Dlatego przy sprawdzaniu reguły wybieramy także rekord, który spełnia jedną część, lecz nie drugą.

W połączeniach warunków najpierw działa `NOT`, potem `AND`, a na końcu `OR`.
Nawias wskazuje, które warunki traktujemy jako całość, także przy zaprzeczeniu.
Nie dodawaj nawiasów na chybił trafił: najpierw nazwij regułę, którą mają wyrażać.

<a id="5-ćwiczenia"></a>

## Ćwiczenia

<a id="ćwiczenie-1---przewidź-wynik"></a>
<a id="ćwiczenie-2---dwa-początki-nicka"></a>
<a id="ćwiczenie-3---wybierz-sposób-połączenia"></a>

### Ćwiczenie 1 - co dokładnie zaprzeczasz?

Porównaj `NOT (punkty < 10) OR nick = 'Adam'` z `NOT (punkty < 10 OR nick = 'Adam')`.
Dane: Adam ma 11 punktów.
Przewidź, czy przejdzie w każdej wersji, następnie wykonaj odczyty `nick, punkty` i porównaj zawartość.
Nie ograniczaj wyjaśnienia do stwierdzenia, że nawiasy są inne.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Ustal, czy NOT obejmuje sam warunek o punktach, czy całą alternatywę.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
WHERE NOT (punkty < 10) OR nick = 'Adam';
```

```sql
SELECT nick, punkty
FROM turysci
WHERE NOT (punkty < 10 OR nick = 'Adam');
```
Pierwszy odczyt daje 10 osób, drugi 9.
Adam przechodzi w pierwszym: ma co najmniej 10 punktów, a dodatkowo spełnia drugą możliwość.
W drugim odpada, bo całe wyrażenie w nawiasie jest dla niego prawdziwe, a NOT je odwraca.
To jedyna różnica zbiorów na tych danych.

</details>

### Ćwiczenie 2 - wskaż rekord ujawniający błąd

Chcesz `nick, punkty` osób z ponad 30 punktami, których nick zaczyna się od E lub P.
Autor zapisał poniższe zapytanie.
Znajdź w rzeczywistej tabeli osobę, która nie powinna przejść, a przechodzi.
Popraw grupowanie warunków i sprawdź wynik.

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty > 30 AND nick LIKE 'E%' OR nick LIKE 'P%';
```

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź osobę o nicku na P z wynikiem mniejszym od wymaganego. Czy warunek punktowy rzeczywiście jej dotyczy?

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty > 30 AND (nick LIKE 'E%' OR nick LIKE 'P%');
```

| nick | punkty |
| --- | --- |
| Ela | 51 |
Błędna wersja daje Elę (51), Paulę (23) i Piotrka (21).
Paula i Piotrek są dowodami pomyłki: drugi wzorzec omija wymóg punktów.
Po poprawce zostaje tylko Ela.

</details>

### Ćwiczenie 3 - zapisz regułę od początku

Wyświetl `nick, punkty` osób z mniej niż 10 punktami lub o nicku Adam, ale z całego wyniku wyklucz Monikę.
Nie zaczynaj od wcześniejszego zapytania.
Najpierw zaznacz dwie drogi zakwalifikowania i wspólne wykluczenie, potem zapisz SQL.
Sprawdź, czy wykluczenie działa także dla osoby z małą liczbą punktów.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Wspólne wymaganie powinno dotyczyć obu sposobów wejścia do wyniku.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
WHERE (punkty < 10 OR nick = 'Adam') AND NOT (nick = 'Monika');
```

| nick | punkty |
| --- | --- |
| Krzysiek | 5 |
| Ania | 7 |
| Adam | 11 |

Kolejność tych wierszy nie jest ustalona.
Wynik ma 3 osoby.
Monika spełnia część o niskich punktach, ale odpada przez wspólne wykluczenie po nawiasie.

</details>
