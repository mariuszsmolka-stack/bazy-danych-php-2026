---
title: "Od zadania do programu - plan pracy"
---

<a id="9-ten-plan-przyda-się-też-później"></a>
<a id="od-zadania-do-programu---jak-zaplanować-rozwiązanie-inf03"></a>

# Od zadania do programu - plan pracy

Masz już odczyt, parametry, formularze i zapis.
Przed składaniem witryny rozdziel zadanie na małe części.
Nie zaczynaj od wklejenia całego rozwiązania.
Szkielet, import i polecenia są przygotowane; planujesz wyłącznie PHP.

| Pytanie do polecenia | Co zapisujesz w swoim planie |
| --- | --- |
| Co działa od razu po wejściu? | Odczyty i miejsca list, tabel lub obrazów |
| Co zależy od kliknięcia lub formularza? | Nazwy GET/POST, dopuszczalne wartości, odrębne akcje |
| Jeden rekord czy wiele? | Pojedynczy fetch, pętla albo dwa stałe miejsca |
| Gdzie pojawia się wynik? | Konkretny identyfikator sekcji gotowego szablonu |
| Czy zmieniają się dane? | Osobna kopia, kontrola stanu przed i po, przekierowanie po zapisie |
| Skąd wiem, że działa? | Przykład poprawny, graniczny, błędny i brak rekordu |

Uruchamiaj po każdym dodanym odczycie lub handlerze.
Gdy wynik znika, sprawdź po kolei metodę i nazwę pola, walidację, wykonanie, właściwą zmienną wyniku i miejsce wyświetlenia.
Nie zmieniaj tych pięciu rzeczy naraz.
**Typowy błąd:** „strona działa”, bo otwiera się nagłówek, mimo że formularz nigdy nie trafia do swojej gałęzi.

<a id="1-duże-zadanie-to-kilka-małych-zadań"></a>
<a id="2-trzy-części-aplikacji"></a>
<a id="3-co-zrobić-najpierw-a-co-później"></a>
<a id="4-czego-potrzebuję-do-kolejnego-kroku"></a>
<a id="5-dlaczego-najpierw-sql-a-potem-php"></a>
<a id="6-wykonaj--sprawdź--przejdź-dalej"></a>
<a id="7-gdy-coś-nie-działa"></a>
<a id="8-czy-umiem-zaplanować-pracę"></a>
<a id="pytanie-1---pierwsze-kroki"></a>
<a id="pytanie-2---za-dużo-obiektów"></a>
<a id="pytanie-3---jeden-zamiast-dziewięciu"></a>
<a id="pytanie-4---nazwa-jest-zdjęcia-nie-ma"></a>
<a id="czy-wiem-od-czego-zacząć"></a>

## Ćwiczenie. Najpierw plan, potem kilka skryptów

Wejście: galeria z GET i karta obiektu oraz dwie niezależne listy na obu stronach.
Przed następną lekcją zapisz pliki, wejścia, miejsca wyników i test dla każdej części.
Zaliczenie: plan obejmuje także pierwsze wejście i zły identyfikator.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Oddziel części bezwarunkowe od karty zależnej od id.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Galeria: brak formularza, trzy niezależne odczyty, listy i obrazy.
Karta: id z GET, walidacja, odczyt z parametrem, dwie listy i wybrany obiekt przechowywany osobno.
Testy: 9 obrazów, 4 i 2 nazwy na obu stronach, kliknięcie id 46, wejścia bez id, abc i 999.

</details>
