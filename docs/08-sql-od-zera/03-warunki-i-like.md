---
title: "Kilka warunków w WHERE"
---

<a id="sql-0c---kilka-warunków-i-like"></a>

# Kilka warunków w WHERE

Na listę zaproszeń trafiają osoby z co najmniej 23 punktami, ale Ewa już odebrała zaproszenie.
Czy wystarczy spełnić jeden warunek, czy potrzebne są oba?
W danych Ewa i Paula mają po 23, Piotrek 21, a Ela 51 punktów.
Pracuj w phpMyAdmin na niezmienionej bazie `Islandia`, w zakładce **SQL**.

<a id="1-and---oba-warunki"></a>
<a id="2-or---wystarczy-jeden"></a>
<a id="3-like---fragment-tekstu"></a>

## Przetłumacz regułę, zanim napiszesz SQL

Rozbij zamówienie na dwie decyzje o jednym wierszu: punkty są wystarczające i nick jest inny niż Ewa.
Obie muszą być prawdziwe, więc łączymy je przez `AND`.

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty >= 23 AND nick <> 'Ewa';
```

| nick | punkty |
| --- | --- |
| Paula | 23 |
| Ela | 51 |
| Tomek | 46 |
| Grzesiek | 45 |
| Ola | 31 |

Kolejność tych wierszy nie jest ustalona.

Wynik ma **5 osób**.
Ewa odpada przez drugi warunek, a Piotrek przez pierwszy.
To nie jest wyszukiwanie fragmentu nicka; wzorce `LIKE` poznasz osobno.

## Dwie drogi wejścia do wyniku

W drugim zestawieniu chcemy osoby z dokładnie 4 lub dokładnie 5 punktami.
Czy turysta musi mieć jednocześnie obie liczby?

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty = 4 OR punkty = 5;
```

| nick | punkty |
| --- | --- |
| Monika | 4 |
| Krzysiek | 5 |

Kolejność tych wierszy nie jest ustalona.

`OR` dopuszcza wiersz, gdy spełnia przynajmniej jeden warunek.
`AND` wymaga obu; przy `punkty = 4 AND punkty = 5` nie zostałby żaden wiersz.
Na tej lekcji układamy krótkie reguły.
Diagnozą mieszanki `AND` i `OR` z nawiasami zajmiemy się w lekcji „Kolejność warunków”.

<a id="4-ćwiczenia"></a>

## Ćwiczenia

<a id="ćwiczenie-1---między-10-a-13"></a>
<a id="ćwiczenie-2---4-lub-5-punktów"></a>
<a id="ćwiczenie-3---nick-na-p"></a>

### Ćwiczenie 1 - raport przepuszcza wszystkich

Raport ma pokazywać `nick, punkty` osób z co najmniej 45 punktami, z pominięciem Eli.
Autor użył poniższego zapytania.
Wskaż, dlaczego przechodzi np. Monika z 4 punktami, i popraw jedno połączenie warunków.

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty >= 45 OR nick <> 'Ela';
```

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Warunek o nicku jest prawdziwy dla prawie każdej osoby. Czy to ma wystarczyć do zaproszenia?

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty >= 45 AND nick <> 'Ela';
```

| nick | punkty |
| --- | --- |
| Tomek | 46 |
| Grzesiek | 45 |

Kolejność tych wierszy nie jest ustalona.
Błędna wersja zwraca wszystkich 13 turystów: także Ela ma dostatecznie dużo punktów.
`AND` wymusza oba wymagania i pozostawia Tomka oraz Grześka.

</details>

### Ćwiczenie 2 - dwie oddzielne grupy wyników

Organizujesz pomoc dla osób z najwyżej 5 punktami oraz wyróżnienie osób z co najmniej 45.
W jednym wyniku pokaż `nick` i `punkty` obu grup.
Zdecyduj, czy osoba ma spełniać oba wymagania, czy wystarczy jedno.
Przewidź liczbę wierszy i sprawdź ją zapytaniem.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Przedziały nie nakładają się. Wymaganie obu naraz pozostawiłoby pusty wynik.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty <= 5 OR punkty >= 45;
```

| nick | punkty |
| --- | --- |
| Monika | 4 |
| Krzysiek | 5 |
| Ela | 51 |
| Tomek | 46 |
| Grzesiek | 45 |

Kolejność tych wierszy nie jest ustalona.
Wynik ma **5 osób**.
Punkty są niskie lub wysokie, a nie jednocześnie niskie i wysokie.

</details>

### Ćwiczenie 3 - sprawdź regułę dla jednego rekordu

Wróć do reguły zaproszeń: co najmniej 23 punkty i nick inny niż Ewa.
Dla Ewy (23), Pauli (23) i Piotrka (21) zapisz osobno wynik każdego warunku oraz decyzję całego `AND`.
Nie wystarczy przepisać listy z ekranu; wyjaśnij różne powody odmowy.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Dwa odrzucone rekordy nie muszą odpadać przez ten sam fragment warunku.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

| Osoba | `punkty >= 23` | `nick <> 'Ewa'` | Całe AND |
| --- | --- | --- | --- |
| Ewa | Prawda | Fałsz | Fałsz |
| Paula | Prawda | Prawda | Prawda |
| Piotrek | Fałsz | Prawda | Fałsz |

Ta sama odmowa może wynikać z różnych niespełnionych wymagań.

</details>
