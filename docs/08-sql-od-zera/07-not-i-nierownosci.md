---
title: "Porównywanie wartości"
---

<a id="sql-0g---operatory-porównania-i-not"></a>

# Porównywanie wartości

Regulamin mówi: „co najmniej 23 punkty”.
Czy Ewa i Paula, które mają dokładnie 23, powinny wejść do wyniku?
To decyzja o granicy, a nie o nazwie osoby.
Pracuj w phpMyAdmin na niezmienionej bazie `Islandia`, w zakładce **SQL**.

<a id="1-zaprzecz-warunkowi"></a>
<a id="2-różne-od-jednej-liczby"></a>
<a id="4-wybierz-właściwe-porównanie"></a>

## Dwa znaki, dwa różne wyniki

W danych Ewa i Paula mają po 23 punkty, Ola 31, Grzesiek 45, Tomek 46, a Ela 51.
Przed uruchomieniem porównaj warunki `> 23` i `>= 23`.

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty > 23;
```

| nick | punkty |
| --- | --- |
| Ela | 51 |
| Tomek | 46 |
| Grzesiek | 45 |
| Ola | 31 |

Kolejność tych wierszy nie jest ustalona.

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty >= 23;
```

| nick | punkty |
| --- | --- |
| Ewa | 23 |
| Paula | 23 |
| Ela | 51 |
| Tomek | 46 |
| Grzesiek | 45 |
| Ola | 31 |

Kolejność tych wierszy nie jest ustalona.

Pierwsze zapytanie daje **4 wiersze**, drugie **6**.
Różnicę tworzą rzeczywiste rekordy Ewy i Pauli, więc granica nie jest tylko hipotetyczna.

| Zapis | Znaczenie |
| --- | --- |
| `=` | Dokładnie tyle. |
| `<>` lub `!=` | Inna wartość. |
| `>` i `<` | Więcej lub mniej, bez równości. |
| `>=` i `<=` | Co najmniej lub najwyżej, z równością. |

## Zaprzeczenie całego warunku

Kogo pomijamy, gdy nie chcemy osób z co najmniej 23 punktami?

```sql
SELECT nick, punkty
FROM turysci
WHERE NOT (punkty >= 23);
```

Otrzymasz **7 osób**: Monikę (4), Janka (12), Krzyśka (5), Anię (7), Piotrka (21), Jowitę (11) i Adama (11), bez ustalonej kolejności.
`NOT` odwraca warunek w nawiasie.
Dla zapisanych liczb ten warunek jest równoważny `punkty < 23`.
O brakujących wartościach `NULL` będzie osobna lekcja.
Typowy błąd to użycie `>` dla słów „co najmniej”, przez co odpada równość.

<a id="5-ćwiczenia"></a>

## Ćwiczenia

<a id="ćwiczenie-1---zaprzecz-porównaniu"></a>
<a id="ćwiczenie-3---bez-litery-j-na-początku"></a>

### Ćwiczenie 1 - zniknął rekord na granicy

Polecenie brzmi: pokaż `nick` i `punkty` osób mających najwyżej 5 punktów.
Autor użył `WHERE punkty < 5` i dostał tylko Monikę.
Wskaż brakującą osobę na podstawie danych, popraw warunek i wykonaj zapytanie.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź, czy słowo „najwyżej” dopuszcza dokładnie 5.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty <= 5;
```

| nick | punkty |
| --- | --- |
| Monika | 4 |
| Krzysiek | 5 |

Kolejność tych wierszy nie jest ustalona.
Brakowało Krzyśka z 5 punktami.
Granica należy do wyniku, więc potrzebne jest `<=`.

</details>

### Ćwiczenie 2 - kto spełnia zaprzeczenie?

Przewidź, czy Grzesiek z 45 punktami spełnia `NOT (punkty > 45)`.
Zapisz wynik logiczny dla 45, 46 i 51, potem wyświetl nicki i punkty osób spełniających to zaprzeczenie.
Nie zamieniaj go na wykluczenie tylko jednej osoby.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Najpierw oceń porównanie w nawiasie, dopiero potem je odwróć.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
WHERE NOT (punkty > 45);
```
Dla 45 wynik jest prawdziwy, dla 46 i 51 fałszywy.
Zapytanie zwraca **11 osób**, w tym Grześka; odpadają Tomek i Ela.
To to samo co `punkty <= 45`, a nie `punkty < 45`.

</details>

<a id="3-nicki-które-nie-pasują"></a>
<a id="ćwiczenie-2---nie-11"></a>

### Ćwiczenie 3 - nie ten wynik

Przygotuj listę `nick, punkty` dla osób z wynikiem innym niż 11.
Dobierz jeden operator i sprawdź, które dwa rekordy zniknęły.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Nie pytamy o większe ani mniejsze wyniki; oba kierunki są dopuszczalne.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT nick, punkty
FROM turysci
WHERE punkty <> 11;
```
Wynik ma **11 osób**.
Brakuje Jowity i Adama, którzy mają po 11 punktów.
W MariaDB można tu także użyć `!=`.

</details>
