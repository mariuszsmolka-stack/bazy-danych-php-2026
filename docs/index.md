---
title: Spis treści
---

# Bazy danych i PHP - aplikacje WWW w XAMPP

Kurs dla uczniów technikum obejmuje SQL, budowę bazy w MariaDB oraz tworzenie aplikacji PHP.
Pracujemy w XAMPP, phpMyAdmin i Visual Studio Code.
Materiały przygotowują do egzaminu INF.03.

Wybierz ścieżkę SQL, MariaDB lub PHP; rozszerzenia PHP są dostępne osobno.
Każda podaje punkt startu, potrzebne umiejętności i właściwą bazę.
Przyciski „Poprzednia lekcja” i „Następna lekcja” prowadzą wyłącznie w obrębie wybranej ścieżki.
Na jej końcu wróć do spisu i świadomie wybierz kolejny moduł.

{% assign php_track = site.data.navigation.sections | where: 'id', 'php' | first %}
{% assign php_start = php_track.lessons | first %}
{% assign php_href = php_start.url | replace: 'index.md', '' | replace: '.md', '.html' | relative_url %}

## PHP do INF.03

**[Zacznij ścieżkę PHP do INF.03]({{ php_href }})**.
Sześć etapów, gotowe szkielety stron i zapytania, trzy prawdziwe przypadki oraz dwa autorskie sprawdziany.
Uczysz się PHP po stronie serwera i testujesz aplikacje lokalnie w XAMPP.
Sesje i rozbudowa aplikacji są osobnymi rozszerzeniami.

{% include course-toc.html %}

## Jak pracować?

Czytaj wyjaśnienia, uruchamiaj przykłady i wykonuj ćwiczenia po kolei.
Pełne opracowania i ściągi otwieraj wtedy, gdy potrzebujesz rozwinięcia.
Zapowiedzi przyszłych tematów nie są jeszcze lekcjami ani elementami przejść poprzednia/następna.

GitHub Pages prezentuje materiały.
Kod PHP i zapytania do baz uruchamiasz lokalnie w XAMPP.

## Odniesienie do egzaminu

Materiałem odniesienia jest arkusz CKE **INF.03-01-26.06-SG**, egzamin praktyczny z czerwca 2026, dotyczący portalu turystycznego.
Stosujemy proceduralne funkcje `mysqli`.
Pełny arkusz PDF nie jest częścią publikacji.
