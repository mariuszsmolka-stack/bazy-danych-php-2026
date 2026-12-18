---
title: "Wybór, obliczenie i dwa formularze"
mermaid: true
---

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

## Ćwiczenie. Pierwsze otwarcie i dwa wysłania

Wejście: GET, POST z 3 osobami i ulgowym wariantem, potem osobny POST z imieniem Ola.
Najpierw przewidź zawartość obu miejsc.
Zaliczenie: początkowo pusto, potem 36 tylko przy obliczeniu, następnie Witaj, Ola! tylko w aside.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Każde żądanie zaczyna zmienne od nowa.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

GET nie wchodzi do obsługi POST.
Pierwszy POST daje `Koszt: 36 zł`, pusty aside.
Drugi daje puste obliczenie i `Witaj, Ola!`.
PHP nie pamięta poprzedniego wyniku między żądaniami.

</details>

## Ćwiczenie. Lista pokazuje napis, wysyła wartość

Wejście: 2 osoby i wariant ulgowy.
Ktoś zmienił test na `$wariant === "Ulgowy"`.
Napraw wybór stawki.
Zaliczenie: 24 zł, nie 40.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Porównaj value w gotowym select z odczytaną wartością.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Przywróć `$wariant === "ulgowy"`.
Podpis dla użytkownika nie jest wysyłaną wartością opcji.
Dwie osoby po 12 zł dają 24 zł.

</details>

## Ćwiczenie. Znajdź miejsce utraty danych

Wejście: w formularzu obliczeń `method` zostało zmienione na get.
W karcie Sieć sprawdź metodę, adres i przesłane pola.
Napraw jeden atrybut.
Zaliczenie: wraca POST, a 2 osoby zwykłe dają 40 zł w sekcji wynik-obliczen.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

PHP czyta POST; zobacz, co rzeczywiście wysyła przeglądarka.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Przywróć `method="post"` w formularzu obliczeń.
Przy GET wartości trafiłyby do adresu i program nie wszedłby do obsługi POST.
Nie przenoś wyniku w inne miejsce i nie zmieniaj wzoru.

</details>

## Ćwiczenie. Nie ufaj opcji z przeglądarki

Wejście: POST z osobami 2 i podmienionym wariantem `darmowy`; następnie osoby 0 i wariant zwykły.
Zaliczenie: oba żądania pokazują błąd, nie cenę 0.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Lista dozwolonych wartości i zakres liczby to dwie kontrole.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Zachowaj sprawdzenie `in_array` oraz zakres 1-10.
Oba wejścia dają `Popraw liczbę osób lub wariant.`.
Domyślna stawka nie ma naprawiać nieznanej wartości.

</details>
