---
title: "Wprowadzenie do SQL"
---

<a id="sql-od-zera---wprowadzenie"></a>

# Wprowadzenie do SQL

<a id="kolejność-w-tym-dziale"></a>

## Co przechowuje baza danych?

Baza danych przechowuje uporządkowane informacje. W bazie **Islandia** są między innymi informacje o turystach i obiektach turystycznych.

Informacje są zapisane w **tabelach**. Tabela przypomina arkusz z wierszami i kolumnami. Na początek zajrzymy tylko do tabeli `turysci`.

| idTurysta | nick | punkty |
| ---: | --- | ---: |
| 1 | Ewa | 23 |
| 2 | Monika | 4 |
| 3 | Janek | 12 |

Jeden wiersz tabeli to **rekord**. Rekord `1, Ewa, 23` opisuje jedną osobę.

Kolumna mówi, jaki rodzaj informacji zapisujemy. `idTurysta` to numer osoby, `nick` to jej nazwa, a `punkty` to zdobyta liczba punktów.

Kolumny mają określony **typ danych**. `INT` przechowuje liczbę całkowitą, na przykład `23`. `VARCHAR` przechowuje tekst o ograniczonej długości, na przykład `Ewa`.

## Gdzie będziemy pracować?

**XAMPP** uruchamia potrzebne usługi na Twoim komputerze. Apache obsługuje stronę phpMyAdmin. Usługa oznaczona w panelu jako **MySQL** uruchamia serwer bazy MariaDB. W standardowej konfiguracji kursu obie usługi muszą działać, aby korzystać z phpMyAdmin.

Jeśli nie masz jeszcze bazy `Islandia`, wykonaj [instrukcję importu bazy Islandia]({{ '/00-organizacja/01-baza-islandia.html' | relative_url }}). Potem wróć tutaj.

1. Uruchom panel XAMPP.
2. Uruchom **Apache**.
3. Uruchom **MySQL**.
4. Otwórz w przeglądarce `http://localhost/phpmyadmin`.
5. Wybierz bazę **Islandia**.
6. Otwórz tabelę `turysci`.
7. Przejdź do zakładki **SQL**.

Wpiszesz tam pierwsze **zapytanie**, czyli pytanie do bazy zapisane językiem SQL. Uruchomisz je przyciskiem **Wykonaj**.

Nie musisz zapamiętywać definicji słowo w słowo. Spróbuj własnymi słowami powiedzieć, czym różni się tabela od jednego rekordu.

## Jak przechodzić przez tematy?

Najpierw wybierzesz kolumny i wiersze, potem zapiszesz warunki oraz rozpoznasz wzorce tekstowe.
Na końcu uporządkujesz wyniki i usuniesz ich powtórzenia.
Korzystaj ze wspólnego menu oraz przycisków pod lekcją; pokazują aktualną kolejność ścieżki.
Nie musisz szukać literowych kodów lekcji.
