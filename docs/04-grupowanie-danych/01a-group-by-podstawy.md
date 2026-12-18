---
title: "GROUP BY - liczenie rekordów w grupach"
---

<a id="lekcja-5a---group-by-tworzymy-grupy-i-liczymy-rekordy"></a>

# GROUP BY - liczenie rekordów w grupach

Ilu turystów zdobyło każdą liczbę punktów?
Lista różnych wartości już nie wystarcza: organizator potrzebuje też liczby osób.
W danych Ewa i Paula mają po 23 punkty, Jowita i Adam po 11, a Monika 4.
Zdecyduj, co ma oznaczać jeden wiersz raportu: osobę czy całą grupę osób z takim samym wynikiem.
Pracuj w phpMyAdmin na niezmienionej bazie `Islandia`, w zakładce SQL.

<a id="1-spójrz-na-punkty-turystów"></a>
<a id="3-utwórz-grupy"></a>
<a id="4-policz-turystów-w-każdej-grupie"></a>
<a id="6-sprawdź-samodzielnie"></a>

## Jeden wiersz opisuje grupę

Połącz znane wartości punktów w grupy, a potem policz ich rekordy:

```sql
SELECT punkty, COUNT(*) AS liczbaTurystow FROM turysci GROUP BY punkty ORDER BY punkty;
```

| punkty | liczbaTurystow |
| --- | --- |
| 4 | 1 |
| 5 | 1 |
| 7 | 1 |
| 11 | 2 |
| 12 | 1 |
| 21 | 1 |
| 23 | 2 |
| 31 | 1 |
| 45 | 1 |
| 46 | 1 |
| 51 | 1 |

Otrzymasz **11 grup**, ale liczby osób dają razem **13**.
`GROUP BY punkty` określa, które osoby należą do tej samej grupy.
`COUNT(*)` liczy jej rekordy, a `AS liczbaTurystow` nadaje nazwę kolumnie z liczbą osób.
Wiersz `23 | 2` mówi o dwóch osobach, nie o turyście z ID 23.
Tutaj uczysz się liczyć grupy; samo usuwanie powtarzających się liczb punktów było celem `DISTINCT`.

<a id="5-najpierw-wybierz-rekordy-potem-je-pogrupuj"></a>

## Wybierz dane, które policzysz

W Islandii zapisano 9 obiektów należących do 5 różnych rodzajów.
Jak sprawdzić, ile z nich przypada na każdy identyfikator rodzaju?

```sql
SELECT idRodzaj, COUNT(*) AS liczbaObiektow FROM obiekty WHERE panstwo = 'Islandia' GROUP BY idRodzaj ORDER BY idRodzaj;
```

| idRodzaj | liczbaObiektow |
| --- | --- |
| 10 | 4 |
| 11 | 1 |
| 13 | 1 |
| 14 | 2 |
| 15 | 1 |

`WHERE` najpierw wybiera obiekty z Islandii.
Potem `GROUP BY` tworzy grupy spośród wybranych obiektów.
Licznik nie obejmuje obiektów z innych państw.
Typowy błąd to grupowanie po unikalnym ID, gdy raport ma opisywać wiele osób lub obiektów naraz.

## Ćwiczenia

<a id="ćwiczenie-1---ile-będzie-grup"></a>
<a id="ćwiczenie-2---ilu-turystów-ma-23-punkty"></a>
<a id="ćwiczenie-3---ile-grup-obiektów-powstanie"></a>

### Ćwiczenie 1 - co oznacza liczba obok 23?

W raporcie obok 23 widzisz 2.
Wskaż konkretne osoby tworzące ten wynik i wyjaśnij, dlaczego 23 nie oznacza liczby osób.
Następnie sprawdź w raporcie grupę z 11 punktami.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Odczytaj nagłówki obu kolumn. Mają różne role.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Ewa i Paula tworzą grupę `23 | 2`.
Pierwsza kolumna jest wspólną punktacją, druga liczbą rekordów z tą punktacją.
Grupę `11 | 2` tworzą Jowita i Adam.

</details>

### Ćwiczenie 2 - dlaczego każdy licznik wynosi jeden?

Autor chciał policzyć osoby z taką samą punktacją, ale pogrupował po `idTurysta`.
Przewidź liczbę grup i wartości COUNT dla poniższego zapytania.
Popraw kryterium grupowania i wybieraną kolumnę, żeby otrzymać raport punktacji.

```sql
SELECT idTurysta, COUNT(*) AS liczbaTurystow FROM turysci GROUP BY idTurysta ORDER BY idTurysta;
```

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

ID jest inne dla każdej osoby. Czy dwie osoby mogą wtedy trafić do wspólnej grupy?

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT punkty, COUNT(*) AS liczbaTurystow FROM turysci GROUP BY punkty ORDER BY punkty;
```
Błędnie dobrane grupowanie daje 13 grup po jednej osobie.
Grupowanie po punktach daje 11 grup, w tym dwie dwuosobowe.
Zapytanie po ID jest poprawne składniowo, ale nie realizuje zamówionego raportu.

</details>

<a id="2-zobacz-wszystkie-liczby-punktów"></a>

### Ćwiczenie 3 - uzgodnij liczby z importem

Raport obiektów Islandii ma liczniki `4, 1, 1, 2, 1`.
Wyjaśnij, dlaczego liczba grup wynosi 5, choć suma liczników wynosi 9.
Sprawdź wynik zapytaniem z przykładu.
Czy po usunięciu WHERE licznik nadal oznaczałby wyłącznie Islandię?

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Oddziel liczbę różnych rodzajów od liczby obiektów należących do tych rodzajów.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pięć wierszy to pięć rodzajów, a suma ich liczników to dziewięć obiektów.
Po usunięciu WHERE do grup trafiłyby także obiekty spoza Islandii, więc zmieniłoby się znaczenie raportu.
W aktualnym raporcie rodzaj 10 obejmuje 4, a rodzaj 14 dwa obiekty.

</details>

Więcej przykładów znajdziesz w [pełnym opracowaniu GROUP BY]({{ '/04-grupowanie-danych/01-group-by.html' | relative_url }}).
