---
title: "Wybór, obliczenie i dwa formularze"
mermaid: true
---

<a id="ćwiczenie-pierwsze-otwarcie-i-dwa-wysłania"></a>

# Wybór, obliczenie i dwa formularze

[Pobierz gotowy szkielet]({{ '/12-php-inf03/pliki/formularze.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\formularze`.
Nie zmieniaj przygotowanego wyglądu.
Otwieraj `http://localhost/formularze/formularze.php`.

Potrafisz odebrać POST i sprawdzić pole.
Na gotowej stronie są dwa niezależne formularze.
Pierwszy oblicza koszt grupy, drugi tylko wita osobę.
Przy pierwszym wejściu metodą GET oba miejsca na wynik pozostają puste.
`select` wysyła wartość wybranej opcji pod nazwą `wariant`, np. `ulgowy`, nie widoczny podpis Ulgowy.
Przyjmij stawki 20 zł i 12 zł oraz 1-10 osób.
Nie potrzeba bazy.

<a id="ćwiczenie-znajdź-miejsce-utraty-danych"></a>

## Rozpoznaj żądanie, potem licz

Ukryte pole `akcja` ma inną wartość w każdym formularzu.
To prosty sposób rozdzielenia ich obsługi.
Nie jest zabezpieczeniem: dowolne pole POST można podrobić.
W każdej gałęzi sprawdzamy więc jej własne wartości.
Funkcja `koszt` wraca do poznanego oddzielenia obliczenia od prezentacji.

```php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
function koszt($osoby, $stawka) { return $osoby * $stawka; }
$obliczenie = "";
$powitanie = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $akcja = $_POST["akcja"] ?? "";
    if ($akcja === "oblicz") {
        $osoby = filter_input(INPUT_POST, "osoby", FILTER_VALIDATE_INT,
            ["options" => ["min_range" => 1, "max_range" => 10]]);
        $wariant = $_POST["wariant"] ?? "";
        if ($osoby === false || $osoby === null || !is_string($wariant) || !in_array($wariant, ["zwykly","ulgowy"], true)) {
            $obliczenie = "Popraw liczbę osób lub wariant.";
        } else {
            if ($wariant === "ulgowy") { $stawka = 12; } else { $stawka = 20; }
            $obliczenie = "Koszt: " . koszt($osoby, $stawka) . " zł";
        }
    } elseif ($akcja === "powitanie") {
        $imie = $_POST["imie"] ?? "";
        if (!is_string($imie) || trim($imie) === "") { $powitanie = "Wpisz imię."; }
        else { $powitanie = "Witaj, " . trim($imie) . "!"; }
    } else { $obliczenie = "Nieznana operacja."; }
}
```

<details markdown="1" class="lesson-solution">
<summary>Kompletny formularze.php</summary>

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
function koszt($osoby, $stawka) { return $osoby * $stawka; }
$obliczenie = "";
$powitanie = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $akcja = $_POST["akcja"] ?? "";
    if ($akcja === "oblicz") {
        $osoby = filter_input(INPUT_POST, "osoby", FILTER_VALIDATE_INT,
            ["options" => ["min_range" => 1, "max_range" => 10]]);
        $wariant = $_POST["wariant"] ?? "";
        if ($osoby === false || $osoby === null || !is_string($wariant) || !in_array($wariant, ["zwykly","ulgowy"], true)) {
            $obliczenie = "Popraw liczbę osób lub wariant.";
        } else {
            if ($wariant === "ulgowy") { $stawka = 12; } else { $stawka = 20; }
            $obliczenie = "Koszt: " . koszt($osoby, $stawka) . " zł";
        }
    } elseif ($akcja === "powitanie") {
        $imie = $_POST["imie"] ?? "";
        if (!is_string($imie) || trim($imie) === "") { $powitanie = "Wpisz imię."; }
        else { $powitanie = "Witaj, " . trim($imie) . "!"; }
    } else { $obliczenie = "Nieznana operacja."; }
}
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<form action="formularze.php" method="post">
<input type="hidden" name="akcja" value="oblicz">
<label>Liczba osób <input name="osoby" type="number" min="1" max="10" required></label>
<label>Wariant <select name="wariant"><option value="zwykly">Zwykły</option><option value="ulgowy">Ulgowy</option></select></label>
<button>Oblicz</button></form>
<section id="wynik-obliczen"><?= h($obliczenie) ?></section>
<form action="formularze.php" method="post"><input type="hidden" name="akcja" value="powitanie"><label>Imię <input name="imie" required></label><button>Przywitaj</button></form>
<aside id="powitanie"><?= h($powitanie) ?></aside>
</body></html>
```

</details>

Wynik obliczenia trafia wyłącznie do `wynik-obliczen`, a powitanie do `powitanie`.
Po wysłaniu jednego formularza drugi nie wykonuje obliczeń i nie zgłasza brakujących pól.
**Typowy błąd:** dwa osobne `if (POST)` uruchamiają obie czynności.

<figure class="lesson-diagram">
<pre class="mermaid-source" hidden>
flowchart TD
  A[Żądanie] --> B{POST?}
  B -->|nie| C[Pokaż puste miejsca wyników]
  B -->|tak| D{Wartość akcja}
  D -->|oblicz| E[Sprawdź osoby i wariant, oblicz koszt]
  D -->|powitanie| F[Sprawdź imię, pokaż powitanie]
  D -->|inna| G[Odrzuć operację]
</pre>
<p class="diagram-fallback">Przy GET strona pokazuje puste miejsca na wyniki. Przy POST wartość akcja wybiera obliczenie albo powitanie. Każda gałąź sprawdza własne pola; nieznana akcja jest odrzucana.</p>
<figcaption>Jedno żądanie uruchamia tylko właściwą obsługę formularza.</figcaption>
</figure>


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Pierwsza próba - które żądanie uruchamia którą gałąź?

Przewidzisz stan niezależnych formularzy, aby pierwsze wejście nie zgłaszało brakujących pól.
Zacznij od `p1.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/p1.php`.
Przed wykonaniem zapisz stan obu miejsc wyników dla GET, wysłania obliczenia oraz wysłania powitania.
Wyjaśnij, dlaczego wynik poprzedniego żądania nie zostaje w zwykłej zmiennej.
GET: oba miejsca puste.
3 osoby ulgowe: 36 zł tylko w wynik-obliczen.
Powitanie Oli: Witaj, Ola! tylko w aside powitanie.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Śledź metodę, akcję i początkowe wartości osobno dla każdego żądania.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `p1.php`:

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
function koszt($osoby, $stawka) { return $osoby * $stawka; }
$obliczenie = "";
$powitanie = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $akcja = $_POST["akcja"] ?? "";
    if ($akcja === "oblicz") {
        $osoby = filter_input(INPUT_POST, "osoby", FILTER_VALIDATE_INT,
            ["options" => ["min_range" => 1, "max_range" => 10]]);
        $wariant = $_POST["wariant"] ?? "";
        if ($osoby === false || $osoby === null || !is_string($wariant) || !in_array($wariant, ["zwykly","ulgowy"], true)) {
            $obliczenie = "Popraw liczbę osób lub wariant.";
        } else {
            if ($wariant === "ulgowy") { $stawka = 12; } else { $stawka = 20; }
            $obliczenie = "Koszt: " . koszt($osoby, $stawka) . " zł";
        }
    } elseif ($akcja === "powitanie") {
        $imie = $_POST["imie"] ?? "";
        if (!is_string($imie) || trim($imie) === "") { $powitanie = "Wpisz imię."; }
        else { $powitanie = "Witaj, " . trim($imie) . "!"; }
    } else { $obliczenie = "Nieznana operacja."; }
}
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<form action="p1.php" method="post">
<input type="hidden" name="akcja" value="oblicz">
<label>Liczba osób <input name="osoby" type="number" min="1" max="10" required></label>
<label>Wariant <select name="wariant"><option value="zwykly">Zwykły</option><option value="ulgowy">Ulgowy</option></select></label>
<button>Oblicz</button></form>
<section id="wynik-obliczen"><?= h($obliczenie) ?></section>
<form action="p1.php" method="post"><input type="hidden" name="akcja" value="powitanie"><label>Imię <input name="imie" required></label><button>Przywitaj</button></form>
<aside id="powitanie"><?= h($powitanie) ?></aside>
</body></html>
```

Każde żądanie uruchamia program od początku.
Pole akcja wybiera jedną gałąź, więc wysłanie drugiego formularza nie wymaga pól pierwszego.

</details>

<a id="ćwiczenie-lista-pokazuje-napis-wysyła-wartość"></a>

## Wybór na liście a wartość wysłana

Odróżnisz podpis opcji od jej wartości, aby wybór ulgowy rzeczywiście zmieniał obliczenie.
Zacznij od `p2.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/p2.php`.
Formularz i select są gotowe.
Napraw PHP wybierające stawkę, bez zmieniania podpisów i value w formularzu.
Dwie osoby ulgowe kosztują 24 zł, zwykłe 40 zł.
Trzy ulgowe kosztują 36 zł; nie można wpisać jednej stałej ceny jako poprawki.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Zobacz wartość pola wariant w żądaniu, nie sam napis na ekranie.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `p2.php`:

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
function koszt($osoby, $stawka) { return $osoby * $stawka; }
$obliczenie = "";
$powitanie = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $akcja = $_POST["akcja"] ?? "";
    if ($akcja === "oblicz") {
        $osoby = filter_input(INPUT_POST, "osoby", FILTER_VALIDATE_INT,
            ["options" => ["min_range" => 1, "max_range" => 10]]);
        $wariant = $_POST["wariant"] ?? "";
        if ($osoby === false || $osoby === null || !is_string($wariant) || !in_array($wariant, ["zwykly","ulgowy"], true)) {
            $obliczenie = "Popraw liczbę osób lub wariant.";
        } else {
            if ($wariant === "ulgowy") { $stawka = 12; } else { $stawka = 20; }
            $obliczenie = "Koszt: " . koszt($osoby, $stawka) . " zł";
        }
    } elseif ($akcja === "powitanie") {
        $imie = $_POST["imie"] ?? "";
        if (!is_string($imie) || trim($imie) === "") { $powitanie = "Wpisz imię."; }
        else { $powitanie = "Witaj, " . trim($imie) . "!"; }
    } else { $obliczenie = "Nieznana operacja."; }
}
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<form action="p2.php" method="post">
<input type="hidden" name="akcja" value="oblicz">
<label>Liczba osób <input name="osoby" type="number" min="1" max="10" required></label>
<label>Wariant <select name="wariant"><option value="zwykly">Zwykły</option><option value="ulgowy">Ulgowy</option></select></label>
<button>Oblicz</button></form>
<section id="wynik-obliczen"><?= h($obliczenie) ?></section>
<form action="p2.php" method="post"><input type="hidden" name="akcja" value="powitanie"><label>Imię <input name="imie" required></label><button>Przywitaj</button></form>
<aside id="powitanie"><?= h($powitanie) ?></aside>
</body></html>
```

Przeglądarka wysyła ulgowy, a nie Ulgowy.
Dopasowanie wartości wybiera stawkę, a funkcja mnoży ją przez liczbę osób.

</details>

## Zastosowanie - dane są, odczyt szuka ich gdzie indziej

Ustalisz, czy dane znikają w przeglądarce, czy dopiero w odczycie PHP.
Zacznij od `p3.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/p3.php`.
Gotowy formularz nie zmienia metody POST.
Znajdź w PHP powód, dla którego odebrane osoby są uznawane za brakujące; nie zmieniaj HTML ani wzoru ceny.
W Sieci potwierdź POST z akcja, osoby i wariant.
Po naprawie 2 osoby zwykłe dają 40, a 1 ulgowa 12 w sekcji wynik-obliczen.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Porównaj metodę żądania z miejscem, z którego czyta ją filter_input.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `p3.php`:

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
function koszt($osoby, $stawka) { return $osoby * $stawka; }
$obliczenie = "";
$powitanie = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $akcja = $_POST["akcja"] ?? "";
    if ($akcja === "oblicz") {
        $osoby = filter_input(INPUT_POST, "osoby", FILTER_VALIDATE_INT,
            ["options" => ["min_range" => 1, "max_range" => 10]]);
        $wariant = $_POST["wariant"] ?? "";
        if ($osoby === false || $osoby === null || !is_string($wariant) || !in_array($wariant, ["zwykly","ulgowy"], true)) {
            $obliczenie = "Popraw liczbę osób lub wariant.";
        } else {
            if ($wariant === "ulgowy") { $stawka = 12; } else { $stawka = 20; }
            $obliczenie = "Koszt: " . koszt($osoby, $stawka) . " zł";
        }
    } elseif ($akcja === "powitanie") {
        $imie = $_POST["imie"] ?? "";
        if (!is_string($imie) || trim($imie) === "") { $powitanie = "Wpisz imię."; }
        else { $powitanie = "Witaj, " . trim($imie) . "!"; }
    } else { $obliczenie = "Nieznana operacja."; }
}
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<form action="p3.php" method="post">
<input type="hidden" name="akcja" value="oblicz">
<label>Liczba osób <input name="osoby" type="number" min="1" max="10" required></label>
<label>Wariant <select name="wariant"><option value="zwykly">Zwykły</option><option value="ulgowy">Ulgowy</option></select></label>
<button>Oblicz</button></form>
<section id="wynik-obliczen"><?= h($obliczenie) ?></section>
<form action="p3.php" method="post"><input type="hidden" name="akcja" value="powitanie"><label>Imię <input name="imie" required></label><button>Przywitaj</button></form>
<aside id="powitanie"><?= h($powitanie) ?></aside>
</body></html>
```

INPUT_POST odczytuje treść wysłanego formularza.
INPUT_GET szukał w adresie, gdzie tych danych nie było.

</details>

<a id="ćwiczenie-nie-ufaj-opcji-z-przeglądarki"></a>

## Zastosowanie - podmieniona opcja nie jest nową taryfą

Sprawdzisz regułę po stronie PHP, żeby formularz nie przyjmował nieznanej taryfy jako domyślnej ceny.
Zacznij od `p4.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/p4.php`.
Oprócz p4.php masz gotowy p4-proba.html, pozwalający wysłać dowolną wartość wariantu.
Bez zmieniania formularza napraw logikę: obliczaj tylko dla dozwolonego wariantu i 1-10 osób.
darmowy dla 2 osób i zwykly dla 0 osób mają dać błąd, nie cenę 0.
Ulgowy dla 2 osób nadal daje 24; nie odrzucaj wszystkich żądań.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Rozpoznanie akcji, zakres liczby i dozwolone opcje to odrębne kontrole.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `p4.php`:

```php
<?php
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
function koszt($osoby, $stawka) { return $osoby * $stawka; }
$obliczenie = "";
$powitanie = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $akcja = $_POST["akcja"] ?? "";
    if ($akcja === "oblicz") {
        $osoby = filter_input(INPUT_POST, "osoby", FILTER_VALIDATE_INT,
            ["options" => ["min_range" => 1, "max_range" => 10]]);
        $wariant = $_POST["wariant"] ?? "";
        if ($osoby === false || $osoby === null || !is_string($wariant) || !in_array($wariant, ["zwykly","ulgowy"], true)) {
            $obliczenie = "Popraw liczbę osób lub wariant.";
        } else {
            if ($wariant === "ulgowy") { $stawka = 12; } else { $stawka = 20; }
            $obliczenie = "Koszt: " . koszt($osoby, $stawka) . " zł";
        }
    } elseif ($akcja === "powitanie") {
        $imie = $_POST["imie"] ?? "";
        if (!is_string($imie) || trim($imie) === "") { $powitanie = "Wpisz imię."; }
        else { $powitanie = "Witaj, " . trim($imie) . "!"; }
    } else { $obliczenie = "Nieznana operacja."; }
}
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Warsztat PHP</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Warsztat PHP</h1>
<form action="p4.php" method="post">
<input type="hidden" name="akcja" value="oblicz">
<label>Liczba osób <input name="osoby" type="number" min="1" max="10" required></label>
<label>Wariant <select name="wariant"><option value="zwykly">Zwykły</option><option value="ulgowy">Ulgowy</option></select></label>
<button>Oblicz</button></form>
<section id="wynik-obliczen"><?= h($obliczenie) ?></section>
<form action="p4.php" method="post"><input type="hidden" name="akcja" value="powitanie"><label>Imię <input name="imie" required></label><button>Przywitaj</button></form>
<aside id="powitanie"><?= h($powitanie) ?></aside>
</body></html>
```

Sprawdzenie in_array nie dopuszcza dopisanej taryfy, a filtr liczby odrzuca 0.
Domyślna gałąź ceny nie może naprawiać nieznanej wartości.

</details>
