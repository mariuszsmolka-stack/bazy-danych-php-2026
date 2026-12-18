---
title: "Lista wartości czy podsumowanie grup?"
---

<a id="lekcja-7a---distinct-lista-bez-powtórzeń"></a>
<a id="1-zobacz-powtarzające-się-wartości"></a>
<a id="3-lista-czy-liczenie"></a>

# Lista wartości czy podsumowanie grup?

Jedna osoba chce listę dostępnych wartości państwa do formularza, a druga raport liczby obiektów w każdej z nich.
Czy obie powinny dostać takie samo zapytanie?
W danych jest 25 obiektów: m.in. 9 z Islandii, 4 z Polski i 3 z Tanzanii.
Znany już DISTINCT usuwa powtórzone wiersze wyniku, a GROUP BY z COUNT liczy grupy.
Tutaj dobierzesz konstrukcję do zamówionego **rodzaju odpowiedzi**.
Pracuj w phpMyAdmin na niezmienionej bazie `Islandia`.

<a id="2-pokaż-każdą-wartość-tylko-raz"></a>
<a id="4-rodzaje-obiektów-z-islandii"></a>
<a id="6-co-warto-zapamiętać"></a>

## Najpierw ustal nagłówki raportu

Jeśli potrzebujesz wyłącznie dostępnych wartości `panstwo`, wybierz listę:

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

To **12 wartości**, po jednej kolumnie.
Wśród nich jest `Nairobi`, bo taki napis zapisano w imporcie; lista nie sprawdza jego poprawności geograficznej.

Jeśli obok każdej wartości ma być liczba obiektów, zmienia się pytanie:

```sql
SELECT panstwo, COUNT(*) AS liczbaObiektow FROM obiekty GROUP BY panstwo ORDER BY panstwo;
```

| panstwo | liczbaObiektow |
| --- | --- |
| Chiny | 1 |
| Islandia | 9 |
| Japonia | 1 |
| Laos | 1 |
| Malezja | 1 |
| Maroko | 1 |
| Nairobi | 1 |
| Nepal | 1 |
| Pakistan | 1 |
| Polska | 4 |
| Tanzania | 3 |
| USA | 1 |

Wynik także ma 12 wierszy, ale teraz każdy zawiera **wartość i licznik**.
Sama liczba wierszy nie wystarcza, żeby uznać raporty za równoważne.
Przy Islandii jest 9, a przy Polsce 4; DISTINCT nie oblicza tych liczb.
Typowy błąd to wybieranie konstrukcji po haśle „bez powtórzeń” bez sprawdzenia, czy zamówiono też obliczenie.

<a id="5-ćwiczenia"></a>

## Ćwiczenia

<a id="ćwiczenie-1---państwa-bez-powtórzeń"></a>
<a id="ćwiczenie-2---wybierz-właściwe-zapytanie"></a>

### Ćwiczenie 1 - dwa zamówienia z tej samej tabeli

Dla `obiekty.idRodzaj` przygotuj dwa raporty.
A ma zawierać tylko różne identyfikatory rodzaju, rosnąco.
B ma podawać identyfikator oraz liczbę obiektów tego rodzaju, też rosnąco po identyfikatorze.
Przed pisaniem SQL narysuj nagłówki obu wyników, potem sprawdź je w bazie.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Pierwszy raport odpowiada „jakie?”, drugi „ile każdego?”.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT DISTINCT idRodzaj FROM obiekty ORDER BY idRodzaj;
```

```sql
SELECT idRodzaj, COUNT(*) AS liczbaObiektow FROM obiekty GROUP BY idRodzaj ORDER BY idRodzaj;
```
Oba raporty mają 8 wierszy.
A ma jedną kolumnę, B dwie; w B dla rodzaju 10 licznik wynosi 12.
Rzeka z ID 18 nie występuje w `obiekty`, więc nie tworzy tam grupy.

</details>

### Ćwiczenie 2 - nie zgub pytania po dodaniu filtra

Potrzebujesz listy różnych identyfikatorów rodzaju wyłącznie dla Islandii, bez liczników.
Autor pokazał podsumowanie wszystkich rodzajów z poprzedniego ćwiczenia i stwierdził, że to wystarczy.
Wskaż dwie rozbieżności z zamówieniem, zapisz poprawny SQL i porównaj nagłówki oraz liczbę wierszy.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź osobno zakres wybranych obiektów i rodzaj odpowiedzi.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

```sql
SELECT DISTINCT idRodzaj FROM obiekty WHERE panstwo = 'Islandia' ORDER BY idRodzaj;
```
Trzeba ograniczyć obiekty przez WHERE i zrezygnować z licznika.
Wynik ma jedną kolumnę i 5 wierszy: 10, 11, 13, 14 i 15.
Nie wystarczy zmienić sam tytuł raportu.

</details>

Materiał dodatkowy pomaga wybrać między już poznanymi konstrukcjami.
Szczegóły kilku kolumn i liczenia różnych wartości znajdziesz w [rozwinięciu DISTINCT]({{ '/04-grupowanie-danych/03b-distinct-wiele-kolumn.html' | relative_url }}).
