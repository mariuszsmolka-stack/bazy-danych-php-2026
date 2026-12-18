---
title: Sesja PHP i pamięć między żądaniami
mermaid: true
---

# Sesja PHP i pamięć między żądaniami

Odświeżasz stronę i zwykła zmienna znów zaczyna od zera.
A co, jeśli chcesz zapamiętać liczbę odwiedzin między dwoma otwarciami strony?
Zanim wrócimy do bazy, sprawdźmy taki mały licznik.
Znasz już zmienne, tablice oraz osobne żądania `GET` i `POST`.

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

## Ćwiczenie 1. Czy liczniki będą wspólne?

Celem jest przewidzenie stanu w dwóch sesjach.
Zacznij z pustą sesją zwykłą i nową prywatną, bez innych otwartych prywatnych okien.
W zwykłej karcie A otwórz `sesja.php`, odśwież raz, a następnie otwórz ten sam adres w zwykłej karcie B.
Na koniec otwórz go raz w nowym oknie prywatnym.
Przed próbą zapisz parę „zmienna, sesja” dla każdego z czterech żądań.
Zaliczenie: cztery przewidywania porównane z ekranem i wyjaśnienie, skąd różnica między B a oknem prywatnym.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Karta B nie oznacza nowego zestawu ciasteczek. Nowy prywatny kontekst zaczyna oddzielnie.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Kolejne pary to `(1, 1)`, `(1, 2)`, `(1, 3)` i `(1, 1)`.
Karty A i B korzystają z tej samej sesji zwykłej.
Nowa sesja prywatna nie odtwarza jej licznika.

</details>

## Ćwiczenie 2. Druga strona tylko odczytuje

Utwórz `stan-sesji.php` obok `sesja.php`.
Ma pokazywać `Zapamiętane odczyty: N`, ale nie zwiększać licznika.
W tej samej przeglądarce otwórz `sesja.php` dwa razy, potem dwa razy `http://localhost/zs5-php/stan-sesji.php`.
Zaliczenie: obie wizyty na drugiej stronie pokazują tę samą zapamiętaną liczbę; nowa pusta sesja na tej stronie pokazuje `0`.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Odtwórz sesję, ale nie kopiuj instrukcji zwiększającej licznik.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

**Plik `stan-sesji.php` (pełny kod):**

```php
<?php
session_start();
header("Content-Type: text/plain; charset=UTF-8");
echo "Zapamiętane odczyty: " . ($_SESSION["odczyty"] ?? 0);
```

Przy starcie od pustej sesji oba odczyty pokazują `2`.
Samo `session_start()` nie zwiększa licznika; robił to kod w pierwszym pliku.

</details>

## Zadanie. Wyzeruj tylko licznik

W sesji są dwie informacje: `odczyty` i `kolor` o początkowej wartości `zielony`.
Utwórz w tym samym folderze `reset-sesji.php` z przyciskiem wysyłanym przez `POST`.
Pierwsze otwarcie ma utworzyć kolor, jeśli jeszcze go nie ma.
Przycisk ma ustawić tylko `odczyty` na `0`, przekierować na własny `GET` i zakończyć obsługę `POST`.
Użyj `header("Location: reset-sesji.php", true, 303);` oraz `exit;` przed HTML.
Kod `303` poleca przeglądarce otworzyć podany adres przez `GET`.
Otwórz stronę, potem `sesja.php`, wróć i wyzeruj licznik.
Zaliczenie: ekran pokazuje `0` i nadal `zielony`, a ponowne wejście na `sesja.php` zwiększa licznik do `1`.
Nie usuwaj całej sesji.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Zmieniaj jeden klucz tablicy. Kolor ustawiaj tylko wtedy, gdy jeszcze go nie zapisano.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

**Plik `reset-sesji.php` (pełny kod):**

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

`isset()` sprawdza, czy wskazany element jest ustawiony i różny od `null`.
Zerowanie nie dotyka klucza `kolor`.
Odświeżenie strony po przekierowaniu jest zwykłym odczytem i nie powtarza wysłania formularza.

</details>

Zapisz jeden przykład wartości, którą warto pamiętać między żądaniami, oraz jedną, która wystarczy jako zmienna lokalna.
