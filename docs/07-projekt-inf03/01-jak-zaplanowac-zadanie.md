---
title: "Od zadania do programu - plan pracy"
---

<a id="9-ten-plan-przyda-się-też-później"></a>
<a id="od-zadania-do-programu---jak-zaplanować-rozwiązanie-inf03"></a>

<a id="ćwiczenie-najpierw-plan-potem-kilka-skryptów"></a>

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


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Zastosowanie - zaplanuj nową witrynę

Przygotujesz podział odpowiedzialności przed pisaniem, potrzebny w nieznanym zadaniu egzaminacyjnym.
Zacznij od `plan.html` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/plan.html`.
Najpierw planujesz działanie nowych części witryny, żeby nie układać kodu metodą prób przypadkowych.
Masz gotowy plan.html: szkic dwóch plików, katalog.php i koszt.php, oraz pola liczba i wariant w formularzu.
Katalog ma pokazać wszystkie oferty z tablicy, a koszt.php ma po POST sprawdzić pola, obliczyć koszt i wpisać go do gotowej sekcji wynik.
Bez wysłania formularza ta sekcja pozostaje pusta; błędna liczba ma dać komunikat bez kosztu.
Zapisz dla każdego pliku wejście, czynność PHP, miejsce wyniku i dwa testy, następnie wybierz kolejność uruchamiania.
Zaliczenie: plan oddziela pokazanie katalogu od obsługi żądania i obejmuje GET, poprawny POST oraz odrzucony POST.

Zaliczenie: tabela planu zawiera oba pliki, nazwy pól, właściwą sekcję i oczekiwane wyniki 40 oraz błąd dla 0.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Oddziel źródła danych od momentu uruchomienia skryptu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

| Plik | Wejście i wynik | Próby |
| --- | --- | --- |
| katalog.php | Tablica ofert, każdy wpis w gotowym miejscu listy | Wszystkie wpisy, potem zmieniona cena jednego wpisu |
| koszt.php | POST: liczba i wariant; walidacja, obliczenie, sekcja wynik | 2 zwykłe po 20 zł dają 40; liczba 0 daje błąd |

Najpierw uruchom katalog, potem puste GET kalkulatora, potem poprawny POST i walidację.
Przy braku wyniku sprawdzaj kolejno żądanie, warunek i sekcję, zamiast zmieniać wszystkie naraz.
Plan dobiera test do zachowania, nie tylko do nazwy pliku.

</details>
