---
title: "Wzorce tekstowe z LIKE"
---

<a id="sql-0e---like-not-like-i-znaki-wzorca"></a>
<a id="część-i---podstawowe-wzorce"></a>
<a id="7-porównaj-dwa-wzorce"></a>

# Wzorce tekstowe z LIKE

Szukasz nicków z literą `a`.
Czy ma stać na początku, gdziekolwiek, czy dokładnie na trzecim miejscu trzyznakowego nicka?
W tabeli są m.in. Ania, Adam, Janek, Paula, Ewa, Ela i Ola.
Zdecyduj, które z tych wymagań naprawdę otrzymałeś.
Pracuj w phpMyAdmin na niezmienionej bazie `Islandia`, w zakładce **SQL**.

<a id="6-fragment-w-środku"></a>
<a id="część-ii---przypadki-szczególne"></a>
<a id="ćwiczenie-1---początek-m"></a>

## Początek, fragment i jedno miejsce

Najpierw szukamy początku nicka:

```sql
SELECT nick
FROM turysci
WHERE nick LIKE 'a%';
```

| nick |
| --- |
| Ania |
| Adam |

Kolejność tych wierszy nie jest ustalona.

Znak `%` zastępuje dowolną liczbę znaków, także zero.
W tej bazie kolumna `nick` używa `utf8_polish_ci`, więc porównanie nie rozróżnia małej i wielkiej litery: pasują Ania oraz Adam.
To właściwość ustawień kolumny, nie reguła każdej bazy.

Teraz litera `a` może być w dowolnym miejscu:

```sql
SELECT nick
FROM turysci
WHERE nick LIKE '%a%';
```

| nick |
| --- |
| Ewa |
| Monika |
| Janek |
| Paula |
| Ania |
| Ela |
| Ola |
| Jowita |
| Adam |

Kolejność tych wierszy nie jest ustalona.

Wynik ma **9 nicków**, nie dwa.
Dwa znaki `%` dopuszczają tekst przed literą i po niej.

A jeśli cały nick ma mieć trzy znaki i kończyć się na `a`?

```sql
SELECT nick
FROM turysci
WHERE nick LIKE '__a';
```

| nick |
| --- |
| Ewa |
| Ela |
| Ola |

Kolejność tych wierszy nie jest ustalona.

Każdy `_` zastępuje **dokładnie jeden znak**.
Nicki Ania i Adam nie pasują, bo mają po cztery znaki.
Tak dobrane dane odróżniają wszystkie trzy wzorce, a nie tylko ich zapis.

## Koniec napisu i zaprzeczenie

Do końcówki `ek` może prowadzić dowolnie długi początek:

```sql
SELECT nick
FROM turysci
WHERE nick LIKE '%ek';
```

| nick |
| --- |
| Janek |
| Krzysiek |
| Piotrek |
| Tomek |
| Grzesiek |

Kolejność tych wierszy nie jest ustalona.

Jeśli pomijamy cały wzorzec, używamy `NOT LIKE`:

```sql
SELECT nick
FROM turysci
WHERE nick NOT LIKE 'J%';
```

Wynik ma **11 nicków**, bez Janka i Jowity.
`=` porównuje pełny napis: `nick = 'J%'` szukałoby dosłownego `J%` i w tej bazie nie znalazłoby nikogo.
Typowy błąd to traktowanie `_` jak dowolnie długiego fragmentu albo użycie `=` zamiast `LIKE`.

<details markdown="1" class="lesson-solution">
<summary>Gdy szukasz dosłownego znaku % lub _</summary>

Gdy szukasz dosłownego `%` lub `_`, wskaż znak ucieczki przez `ESCAPE`.
To krótkie doświadczenia na jawnych napisach, bez dopisywania rekordów:

```sql
SELECT '50%' LIKE '%!%%' ESCAPE '!' AS pasuje;
```

```sql
SELECT 'a_b' LIKE '%!_%' ESCAPE '!' AS pasuje;
```

Oba wyniki to `1`, czyli prawda.
`!%` i `!_` oznaczają dosłowne znaki, a skrajne `%` nadal pozwalają na inne znaki.
`SELECT` może obliczyć wyrażenie bez `FROM`; `AS pasuje` nadaje nazwę kolumnie.

</details>

## Ćwiczenia

<a id="1-zaczyna-się-od-j"></a>
<a id="2-dokładnie-cztery-znaki-po-j"></a>
<a id="3-dokładnie-pięć-znaków-po-j"></a>
<a id="4-dwa-dowolne-znaki-i-litera-a"></a>
<a id="5-kończy-się-na-ek"></a>
<a id="8-dosłowne-znaki--i-_"></a>
<a id="ćwiczenie-2---dokładnie-trzy-znaki"></a>
<a id="ćwiczenie-3---wybierz-właściwy-znak"></a>

### Ćwiczenie 1 - dlaczego Moniki nie znaleziono?

Szukasz nicków zaczynających się od `M`, o dowolnej dalszej długości.
Zapytanie z `WHERE nick = 'M%'` daje pusty wynik.
Napraw je bez zmiany wzorca i pokaż tylko kolumnę `nick`.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Czy znak procentu ma być częścią zapisanego nicka, czy ma pełnić rolę wzorca?

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick
FROM turysci
WHERE nick LIKE 'M%';
```

| nick |
| --- |
| Monika |
Zmieniamy porównanie na `LIKE`.
Monika pasuje do wzorca, ale jej nick nie jest dosłownie napisem `M%`.

</details>

### Ćwiczenie 2 - odczytaj długość wzorca

Porównaj `nick LIKE 'J%'` oraz `nick LIKE 'J____'`.
Przewidź, które zapytanie znajdzie Janka, a które Jowitę, i zapisz długość obu nicków.
Wykonaj dwa odczyty z jedną kolumną `nick`.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Policz podkreślenia; litera przed nimi również zajmuje jedno miejsce.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick
FROM turysci
WHERE nick LIKE 'J%';
```

| nick |
| --- |
| Janek |
| Jowita |

Kolejność tych wierszy nie jest ustalona.

```sql
SELECT nick
FROM turysci
WHERE nick LIKE 'J____';
```

| nick |
| --- |
| Janek |
Janek ma 5 znaków, Jowita 6.
Procent nie narzuca dalszej długości, a cztery podkreślenia po `J` narzucają łącznie 5 znaków.

</details>

### Ćwiczenie 3 - końcówka i dokładna długość

Wyświetl tylko nicki mające dokładnie pięć znaków i kończące się na `ek`.
Nie wyliczaj gotowych nicków w warunku.
Dobierz wzorzec, który odrzuci dłuższe nicki o tej samej końcówce.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Od całej długości odejmij dwa znaki znanej końcówki. Reszta to dokładna liczba miejsc.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick
FROM turysci
WHERE nick LIKE '___ek';
```

| nick |
| --- |
| Janek |
| Tomek |

Kolejność tych wierszy nie jest ustalona.
Pasują Janek i Tomek.
Piotrek, Krzysiek i Grzesiek też kończą się na `ek`, ale są dłużsi.
Wzorzec `%ek` nie spełniałby wymagania długości.

</details>
