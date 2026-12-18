---
title: "PHP do INF.03 - zacznij tutaj"
---

# PHP do INF.03 - zacznij tutaj

Ta ścieżka prowadzi od pierwszego skryptu w XAMPP do samodzielnego wykonania części PHP nieznanego zadania.
Nie jest listą rozwiązań do przepisania.
Pracuj po kolei i otwieraj rozwiązanie dopiero po własnej próbie.
Strona kursu działa na GitHub Pages; PHP uruchamiasz na swoim localhost.
Gotowe szkielety nie wymagają tworzenia HTML/CSS, a importy i polecenia dostajesz w lekcjach.

## Sześć etapów

| Etap | Co wykonasz | Warunek przejścia |
| --- | --- | --- |
| [Pierwszy skrypt w przeglądarce]({{ '/01-podstawy-php/01-podstawy-php.html' | relative_url }}) | Tablica, warunek, pętla i własna funkcja | Wynik tablicy jest we właściwej sekcji strony |
| [Dane z bazy trafiają na stronę]({{ '/02-php-i-mariadb/01-odczyt-danych.html' | relative_url }}) | Gotowe polecenie i mysqli; lista, tabela, obrazy | Rozpoznajesz pusty wynik i błąd; umiesz przenieść prezentację |
| [Kliknięcie prowadzi do rekordu]({{ '/05-php-i-html/02a-get-podstawy.html' | relative_url }}) | ID w linku i parametryzowany odczyt GET | Rozróżniasz brak parametru, zły format i brak rekordu |
| [Formularz zmienia zachowanie strony]({{ '/11-php-formularze-i-zapis/01-formularz-post.html' | relative_url }}) | POST, kilka pól, select, obliczenie, dwa formularze | Diagnozujesz metodę, nazwę pola, warunek i miejsce wyniku |
| [Formularz zapisuje dane]({{ '/12-php-inf03/05-formularz-zapisuje.html' | relative_url }}) | Walidacja, parametry zapisu i potwierdzenie z bazy | Zero jest dopuszczone; błąd i odświeżenie nie tworzą wpisu |
| [Kilka skryptów tworzy witrynę]({{ '/07-projekt-inf03/01-jak-zaplanowac-zadanie.html' | relative_url }}) | Plan, trzy przypadki i dwie autorskie próby | Składasz i sprawdzasz PHP bez zaglądania do rozwiązania |

W pierwszym etapie idziesz kolejno: [pierwszy skrypt]({{ '/01-podstawy-php/01-podstawy-php.html' | relative_url }}), [tablice]({{ '/01-podstawy-php/01a-tablice.html' | relative_url }}), [własne funkcje]({{ '/01-podstawy-php/02-wlasne-funkcje.html' | relative_url }}).
Korzystaj z przycisku „Następna lekcja”: prowadzi przez cały ten ciąg, także przez dawny projekt.
Nie musisz szukać dalszego ciągu w oddzielnym menu.
Po każdym etapie zapisz własny wniosek: co dostał skrypt, co zmienił i gdzie sprawdziłeś wynik.

## Co wynika z porównanych arkuszy?

Poniższa mapa dotyczy konkretnych wskazanych wersji.
Inne wersje z tej samej sesji mogą zawierać inne zadania.
To nie jest obietnica zakresu przyszłego egzaminu.

| Źródło i kod | Rzeczywista część skryptowa | Umiejętność PHP, lekcja i kontrola |
| --- | --- | --- |
| [Czerwiec 2026, INF.03-01-26.06-SG](https://arkusze.pl/egzamin-zawodowy-inf-03-2026-czerwiec/) | PHP: dwie listy na obu stronach, galeria, GET i szczegóły | [Islandia]({{ '/12-php-inf03/06-arkusz-islandia.html' | relative_url }}): kliknij 46, sprawdź kartę oraz 4 i 2 nazwy na obu stronach |
| [Styczeń 2026, INF.03-01-26.01-SG](https://arkusze.pl/egzamin-zawodowy-inf-03-2026-styczen/) | PHP: cena z dwóch pól i dwa losowe rekordy w ustalonych miejscach | [Samochody]({{ '/12-php-inf03/07-arkusz-samochody.html' | relative_url }}): 6 obliczeń i dwie kompletne konfiguracje |
| [Czerwiec 2025, INF.03-01-25.06-SG](https://arkusze.pl/egzamin-zawodowy-inf-03-2025-czerwiec/) | PHP: ranking, obrazy, odczyt POST i dodanie gry z punktami 0 | [Gry]({{ '/12-php-inf03/08-arkusz-gry.html' | relative_url }}): osobno GET i oba POST, dowód w nowym wierszu |
| [Styczeń 2025, INF.03-01-25.01-SG](https://arkusze.pl/egzamin-zawodowy-inf-03-2025-styczen/) | JavaScript w przeglądarce: raty i wybór z formularza | To nie jest wymaganie PHP; podobne rozumowanie ćwiczysz autorsko w [obliczeniach formularza]({{ '/12-php-inf03/04-formularze-i-obliczenia.html' | relative_url }}) |
| [Czerwiec 2024, INF.03-01-24.06-SG](https://arkusze.pl/egzamin-zawodowy-inf-03-2024-czerwiec/) | PHP: lista opisów z linkami do zdjęć oraz osobno licznik wycieczek | [Tabela danych]({{ '/05-php-i-html/01c-php-tabela-z-bazy.html' | relative_url }}), ćwiczenie Dwa niezależne wyniki: 13 i 9 w osobnych miejscach; to ćwiczenie mechanizmu, nie rekonstrukcja danych motory |
| [Styczeń 2024, INF.03-01-24.01-SG](https://arkusze.pl/egzamin-zawodowy-inf-03-2024-styczen/) | Skrypt w przeglądarce: dane kontaktowe i zgoda | Nie zaliczamy do wymagań PHP; walidację po stronie serwera ćwiczysz jako ogólną umiejętność |

Przeczytano polecenia praktyczne i zasady oceniania wszystkich sześciu wersji.
Dokumenty oceniania są podlinkowane na stronach sesji; w trzech opracowanych przypadkach także bezpośrednio.
Tabela funkcji w arkuszu jest pomocą składniową, a nie poleceniem użycia każdej pozycji.
Własne funkcje, walidacja, parametry, bezpieczne wypisywanie i przekierowanie po zapisie są tu ogólnymi umiejętnościami lub dobrymi praktykami.
Nie przedstawiamy ich jako osobnego kryterium każdego arkusza.

## Jak sprawdzać swoją pracę?

Najpierw uruchom dostarczony pusty szkielet.
Dodawaj jeden fragment PHP i po nim wykonuj test podany w lekcji.
Przed podpowiedzią zapisz przewidywany wynik; po poprawce sprawdź go na localhost.
Cały zakres PHP obejmuje teraz 63 samodzielne pozycje: 39 prób w sześciu etapach, 18 w rozszerzeniach, 3 autorskie zastosowania po arkuszach, ranking i 2 sprawdziany.
Starsze opracowania odsyłają do tych prób; powtórzonych pokazów i czynności technicznych nie liczymy ponownie.
Stary ranking pozostaje dodatkowym punktem kontrolnym, a nie pełnym sprawdzianem końcowym.
Sesje, edycja, usuwanie oraz podział na pliki są dostępne w rozszerzeniach PHP.
Nie są warunkiem przejścia do dwóch prób końcowych.
