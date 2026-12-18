---
title: Sesja PHP i pamięć między żądaniami
mermaid: true
---

# Sesja PHP i pamięć między żądaniami

Odświeżasz stronę i zwykła zmienna znów zaczyna od zera.
A co, jeśli chcesz zapamiętać liczbę odwiedzin między dwoma otwarciami strony?
Zanim wrócimy do bazy, sprawdźmy taki mały licznik.
Znasz już zmienne, tablice oraz osobne żądania `GET` i `POST`.

<a id="ćwiczenie-1-czy-liczniki-będą-wspólne"></a>
<a id="ćwiczenie-2-druga-strona-tylko-odczytuje"></a>
<a id="zadanie-wyzeruj-tylko-licznik"></a>

## Dwa żądania, dwie różne pamięci

Zapisz `sesja.php` w `C:\xampp\htdocs\zs5-php`.
Włącz Apache; MariaDB nie jest potrzebna.
Otwórz `http://localhost/zs5-php/sesja.php` w nowej sesji przeglądarki i odśwież raz.
Jeśli próbujesz ponownie, usuń ciasteczko sesji dla localhost albo zamknij wszystkie okna prywatne i otwórz nowe prywatne okno.

**Plik `sesja.php` (pełny kod):**

```php
<?php
session_start();
header("Content-Type: text/plain; charset=UTF-8");
$lokalnie = 0;
$lokalnie++;
$_SESSION["odczyty"] = ($_SESSION["odczyty"] ?? 0) + 1;
echo "Zmienna: " . $lokalnie . PHP_EOL;
echo "Sesja: " . $_SESSION["odczyty"] . PHP_EOL;
```

Pierwsze otwarcie pokazuje `Zmienna: 1` i `Sesja: 1`.
Po jednym odświeżeniu zobaczysz `Zmienna: 1` i `Sesja: 2`.
PHP uruchamia skrypt od początku przy każdym żądaniu, więc `$lokalnie` znów otrzymuje `0`.
`$_SESSION` odtwarza wartości zapamiętane dla danej sesji.
Operator `??` daje tu początkowe `0`, jeśli licznika jeszcze nie było.

<figure class="lesson-diagram">
<pre class="mermaid-source" hidden>
flowchart LR
    A["Pierwsze żądanie: zmienna 1, sesja 1"] --> B["Serwer zapamiętuje odczyty = 1"]
    B --> C["Drugie żądanie z tym samym ID sesji"]
    C --> D["Zmienna znów 1, sesja teraz 2"]
</pre>
<p class="diagram-fallback">Pierwsze żądanie daje licznik sesji 1. Drugie z tym samym identyfikatorem odtwarza ten stan i zwiększa go do 2. Zwykła zmienna za każdym razem zaczyna od nowa.</p>
<figcaption>Przeglądarka pozwala serwerowi rozpoznać tę samą sesję w następnym żądaniu.</figcaption>
</figure>

`session_start()` rozpoczyna nową sesję lub odtwarza istniejącą.
Ciasteczko przeglądarki zwykle zawiera **identyfikator sesji**, a nie całą tablicę `$_SESSION`.
Wartości są przechowywane po stronie serwera.
Zwykłe karty tej samej przeglądarki zwykle dzielą ciasteczka.
Prywatne okna są oddzielone od zwykłych, ale kilka prywatnych okien może dzielić jedną sesję prywatną.
Sesja nie oznacza jeszcze logowania ani prawa do zmiany danych.

## Najpierw sesja, potem treść

Umieść `session_start()` przed HTML, `echo` i odstępami wypisanymi poza PHP.
Serwer może potrzebować wysłać nagłówek z ciasteczkiem, a nagłówki powinny poprzedzać treść odpowiedzi.
**Celowo błędny przykład:** zapisz `blad-sesji.php` obok plików i uruchom w terminalu `C:\xampp\php\php.exe -d output_buffering=0 blad-sesji.php`.

**Plik `blad-sesji.php` (pełny kod):**

```php
<?php
echo "Treść przed sesją." . PHP_EOL;
session_start();
```

Najpierw zobaczysz `Treść przed sesją.`, potem ostrzeżenie o niemożności rozpoczęcia sesji po wysłaniu nagłówków.
Buforowanie na niektórych serwerach może ukryć ten błąd, dlatego w doświadczeniu je wyłączamy.
Poprawka: przesuń `session_start()` przed `echo`.
Nie traktuj braku ostrzeżenia na jednym stanowisku jako dowodu poprawnej kolejności.

## Po co pamięć w formularzu?

Dopiero teraz wróć do formularzy zmieniających bazę.
W następnej lekcji serwer zapamięta losowy token i umieści kopię w formularzu.
Przy wysłaniu porówna je, żeby odrzucić żądanie bez pasującego tokenu tej sesji.
To ochrona przed wysłaniem obcego formularza w tej sesji, nazywana ochroną CSRF.
Nie sprawdza, czy użytkownik ma uprawnienia do sali.
Na razie ćwiczymy samą pamięć, bez tokenu, bazy i logowania.


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Pierwsza próba - karta a osobna sesja

Przewidzisz, które żądania współdzielą pamięć, żeby nie uznawać nowej karty za nowego użytkownika.
Zacznij od `rozszerzenia/sesja.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/rozszerzenia/sesja.php`.
Zacznij z pustą sesją zwykłą i nowym kontekstem prywatnym.
Zapisz przewidywania dla zwykłej karty, odświeżenia, drugiej zwykłej karty i pierwszej prywatnej.
Pary zmienna/sesja to 1/1, 1/2, 1/3 i 1/1.
Wyjaśnij różnicę między drugą kartą zwykłą a prywatną.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Porównaj ciasteczka kontekstów, nie same tytuły kart.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/sesja.php`:

```php
<?php
session_start();
header("Content-Type: text/plain; charset=UTF-8");
$lokalnie = 0;
$lokalnie++;
$_SESSION["odczyty"] = ($_SESSION["odczyty"] ?? 0) + 1;
echo "Zmienna: " . $lokalnie . PHP_EOL;
echo "Sesja: " . $_SESSION["odczyty"] . PHP_EOL;
```

Zwykłe karty korzystają z tego samego ID sesji.
Prywatny kontekst zaczyna osobno; lokalna zmienna jest odtwarzana od początku.

</details>

## Zastosowanie - odczyt nie powinien zwiększać stanu

Oddzielisz odtworzenie sesji od jej zmiany, przydatne na stronach podglądu.
Zacznij od `rozszerzenia/e5.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/rozszerzenia/e5.php`.
W świeżej sesji odwiedź sesja.php dwa razy.
Napraw podgląd tak, żeby odczytywał licznik, ale go nie zmieniał.
Dwa otwarcia podglądu pokazują 2 i 2.
Nowy prywatny kontekst pokazuje 0, bez błędu nieistniejącego klucza.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Samo session_start nie wykonuje zwiększenia; znajdź instrukcję zmiany.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/e5.php`:

```php
<?php
session_start();
header("Content-Type: text/plain; charset=UTF-8");
echo "Zapamiętane odczyty: " . ($_SESSION["odczyty"] ?? 0);
```

Podgląd tylko czyta klucz z domyślnym zerem.
Zwiększanie należy do pierwszej strony.

</details>

## Zastosowanie - reset jednej informacji

Zmienisz jeden element sesji bez kasowania pozostałych, potrzebne przy resetowaniu wybranej części formularza.
Zacznij od `rozszerzenia/reset-sesji.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/rozszerzenia/reset-sesji.php`.
Formularz resetu jest gotowy.
Spraw, żeby POST zerował wyłącznie odczyty i wracał na własny GET; kolor ma zostać zielony.
Po dwóch odczytach sesja.php wyzeruj licznik: 0 i zielony.
Następne wejście sesja.php daje 1; ponowne otwarcie resetu bez POST nie zeruje samo.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Zajrzyj, czy usuwany jest klucz, czy cała tablica sesji.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/reset-sesji.php`:

```php
<?php
session_start();
header("Content-Type: text/html; charset=UTF-8");
if (!isset($_SESSION["kolor"])) {
    $_SESSION["kolor"] = "zielony";
}
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $_SESSION["odczyty"] = 0;
    header("Location: reset-sesji.php", true, 303);
    exit;
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Reset licznika</title></head>
<body>
<p>Odczyty: <?= $_SESSION['odczyty'] ?? 0 ?></p>
<p>Kolor: <?= htmlspecialchars($_SESSION['kolor'], ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<form action="reset-sesji.php" method="post">
    <button type="submit">Wyzeruj odczyty</button>
</form>
</body>
</html>
```

Zmiana klucza odczyty pozostawia kolor.
Przekierowanie oddziela zmianę od późniejszego podglądu.

</details>
