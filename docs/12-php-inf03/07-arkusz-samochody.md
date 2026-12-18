---
title: "Samochody - cena i dwa miejsca wyniku"
---

# Samochody - cena i dwa miejsca wyniku

To opracowanie części PHP, a nie odtworzenie całego arkusza wraz z grafiką i oceną wyglądu.
Układ i CSS są autorskimi pomocami; oryginalnych załączników nie publikujemy w kursie.

- [Arkusz i materiały źródłowe](https://arkusze.pl/egzamin-zawodowy-inf-03-2026-styczen/).
- [Oryginalny zestaw danych i obrazów](https://arkusze.pl/zawodowy/inf03-2026-styczen-egzamin-zawodowy-praktyczny-zalaczniki.zip).
- [Gotowy autorski szkielet]({{ '/12-php-inf03/pliki/arkusz-samochody.zip' | relative_url }}).

Włącz Apache i MySQL w XAMPP.
Rozpakuj własny szkielet do `C:\xampp\htdocs\arkusz-samochody`.
Z oryginalnego archiwum znajdź plik importu i obrazy, nawet jeśli są w zagnieżdżonych katalogach.
Archiwa udostępnione w archiwum arkusze.pl mogą być już rozpakowane; hasło do materiału stanowiskowego znajdziesz w arkuszu.
W phpMyAdmin utwórz nową pustą bazę `samochody` z kodowaniem obsługującym polskie znaki i zaimportuj oryginalny plik SQL.
Nie przerabiaj struktury ani zawartości importu.
Import to `baza.sql`.
Skopiuj `a1.jpg`, `a2.jpg`, `a3.png` obok `index.php`.
Uzupełnij dane własnego lokalnego konta w połączeniu PHP.
Wszystkie rozwiązania stosują proceduralne mysqli.
W arkuszu konto root bez hasła opisuje lokalne stanowisko egzaminacyjne; to nie wzór wdrażania aplikacji.
Jeżeli masz inny port MySQL, dopisz go jako piąty argument po nazwie bazy.
Otwórz `http://localhost/arkusz-samochody/index.php`.
Najpierw szkielet ma się wyświetlić z pustymi miejscami wyników.
Gotowe rozwiązanie możesz później wkleić do wskazanego pliku bez zmiany szkieletu i stylu.

Arkusz **INF.03-01-26.01-SG** wykorzystuje dwa niezależne wyniki.
Lista ma zmienną liczbę wierszy, a środek szablonu ma dwa stałe miejsca.
Nie dopasowujesz programu do liczb widocznych na przykładowym zrzucie.

| Część | Dane wejściowe | Co robi PHP | Co sprawdzić |
| --- | --- | --- | --- |
| Lewa tabela | Gotowe pola cena i doplata | Dla każdego auta oblicza ich sumę | 6 wierszy, cena zależna od koloru |
| Pierwsza konfiguracja | Pierwszy rekord losowania | Wstawia markę, model i cenę przy a1.jpg | Cena i nazwy z jednego rekordu |
| Druga konfiguracja | Drugi rekord tego samego losowania | Wstawia dane przy a2.jpg | Nie powtarza pierwszego przez błąd zmiennej |

<a id="przenieś-mechanizm"></a>

## Dwa gotowe polecenia

```sql
SELECT marka,model,cena,nazwa,doplata FROM pojazdy JOIN kolory ON pojazdy.kolor=kolory.id WHERE model='alfa'
```

```sql
SELECT marka,model,cena FROM pojazdy ORDER BY RAND() LIMIT 2
```

Pierwsze podaje cenę i dopłatę osobno.
Sumowanie wykonaj w PHP za pomocą poznanej funkcji `cenaCalkowita`.
Drugie zwraca dwa wylosowane wiersze z ceną podstawową, bez pola dopłaty.
Nie przenoś do niego wyniku poprzedniego obliczenia.

## Złóż trzy miejsca wyniku

1. Dodaj połączenie i pierwszy wynik. Pętlę wstaw do `tbody` tabeli `oferta`. Uruchom: 6 wierszy.
2. Dodaj funkcję ceny przed dokumentem, wywołuj wewnątrz pętli z polami bieżącego auta. Uruchom: zielony metalik ma 73000, czerwony metalik 72000, czarny metalik 71000.
3. Wykonaj losowanie raz. Pobierz dwa kolejne rekordy do `$pierwszy` i `$drugi`. Nie wykonuj osobnego losowania dla każdej komórki.
4. Wstaw pola pierwszego do trzeciego i czwartego wiersza przygotowanej tabeli `konfigurator`, drugiego do szóstego i siódmego. Cena ma gotową scaloną komórkę. Uruchom: oba miejsca wypełnione, obrazy pozostają przygotowanymi a1 i a2.
5. Odśwież pięć razy. Wyniki mogą się zmieniać lub powtórzyć. W każdym żądaniu sprawdź dwie kompletne konfiguracje z danych oraz niezmienną listę po lewej.

Pętla pasuje do pełnej listy.
W dwóch ustalonych miejscach czytelniej pobrać dwa rekordy i jawnie wskazać ich pola.
Cena po lewej powstaje w funkcji, dlatego można ją najpierw sprawdzić bez połączenia z bazą.

**Typowe błędy:** dodanie dopłaty tylko do jednego auta, sumowanie po zakończeniu pętli, korzystanie z `$auto` w środkowej tabeli oraz ponowne losowanie każdej wartości.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Najpierw uruchom lewą pętlę z funkcją ceny. Środkowa tabela ma osobny wynik.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

### index.php

```php
<?php
mysqli_report(MYSQLI_REPORT_OFF);
// Uzupełnij wyłącznie danymi swojego lokalnego stanowiska.
$polaczenie = mysqli_connect("localhost", "WPISZ_UZYTKOWNIKA", "WPISZ_HASLO", "samochody");
if (!$polaczenie) { exit("Błąd połączenia."); }
if (!mysqli_set_charset($polaczenie, "utf8mb4")) {
    mysqli_close($polaczenie);
    exit("Błąd kodowania.");
}
function h($tekst) {
    return htmlspecialchars((string)$tekst, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
function cenaCalkowita($cena, $doplata) {
    return $cena + $doplata;
}
$samochody = mysqli_query($polaczenie, "SELECT marka,model,cena,nazwa,doplata FROM pojazdy JOIN kolory ON pojazdy.kolor=kolory.id WHERE model='alfa'");
if ($samochody === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$losowanie = mysqli_query($polaczenie, "SELECT marka,model,cena FROM pojazdy ORDER BY RAND() LIMIT 2");
if ($losowanie === false) { mysqli_close($polaczenie); exit("Błąd zapytania."); }
$pierwszy = mysqli_fetch_array($losowanie, MYSQLI_ASSOC);
$drugi = mysqli_fetch_array($losowanie, MYSQLI_ASSOC);
if ($pierwszy === null || $drugi === null) { mysqli_close($polaczenie); exit("Za mało samochodów do dwóch miejsc."); }
?>
<!doctype html>
<html lang="pl"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Konfigurator samochodów</title><link rel="stylesheet" href="styl.css"></head>
<body><h1>Konfigurator samochodów</h1>
<main><section><h2>Samochody</h2><table id="oferta"><tbody><?php
while ($auto = mysqli_fetch_array($samochody, MYSQLI_ASSOC)) {
    $cena = cenaCalkowita((float)$auto["cena"], (float)$auto["doplata"]);
    echo "<tr><td>" . h($auto["marka"]) . "</td><td>" . h($auto["model"]) . "</td><td>" . h($auto["nazwa"]) . "</td><td>" . h($cena) . "</td></tr>";
}
?></tbody></table></section>
<section><h2>Konfigurator</h2><table id="konfigurator">
<tr><th colspan="2">Konfiguracja</th><th>Cena</th></tr>
<tr><td colspan="3"><img src="a1.jpg" alt="Konfiguracja 1"></td></tr>
<tr><td>Marka</td><td><?= h($pierwszy["marka"]) ?></td><td rowspan="2"><?= h($pierwszy["cena"]) ?></td></tr>
<tr><td>Model</td><td><?= h($pierwszy["model"]) ?></td></tr>
<tr><td colspan="3"><img src="a2.jpg" alt="Konfiguracja 2"></td></tr>
<tr><td>Marka</td><td><?= h($drugi["marka"]) ?></td><td rowspan="2"><?= h($drugi["cena"]) ?></td></tr>
<tr><td>Model</td><td><?= h($drugi["model"]) ?></td></tr>
</table></section><aside><h2>Kontakt</h2><p>111 222 444</p><img src="a3.png" alt="Kontakt"></aside></main>
<?php mysqli_close($polaczenie); ?>
</body></html>
```

</details>

## Kryteria i kontrola losowania

[R.5.4-R.5.7 dokumentu oceniania](https://arkusze.pl/zawodowy/inf03-2026-styczen-egzamin-zawodowy-praktyczny-zasady-oceniania.pdf) sprawdzają obliczenie w PHP, pętlę, lewą tabelę i dwa losowe rekordy we właściwych miejscach.
R.5.1-R.5.3 i R.5.8 dotyczą połączenia, zamknięcia, zapytań i nazw.
Nie sprawdzaj, czy otrzymałeś dokładnie 94000 i 77000 z ilustracji.
Sprawdź, czy każda trójka marka/model/cena istnieje w bazie oraz czy oba miejsca dostały kolejne rekordy jednego wyniku.
Różne wiersze bazy mogą mieć takie same wartości widocznych pól.
Dlatego identyczny tekst dwóch konfiguracji sam w sobie nie dowodzi błędu losowania.


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Autorskie zastosowanie po arkuszu

Sprawdzisz własności losowego wyniku zamiast zgadywać konkretne liczby, potrzebne przy odświeżaniu konfiguratora.
Zacznij od `test-losowania.php` z paczki warsztatu, bez bazy.
Otwórz `http://localhost/warsztat-php/test-losowania.php`.
To autorski test PHP, nie dodatkowy skrypt wymagany przez arkusz.
Masz demonstracyjną listę dozwolonych trójek i cztery próby.
Funkcja ma przyjąć dokładnie dwie trójki istniejące na liście; te same widoczne dane mogą należeć do różnych wierszy bazy.
Otrzymasz cztery OK, także dla dwóch jednakowych widocznych trójek.
Jedna trójka oraz trójka wymyślona mają zostać odrzucone.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdzaj liczbę i przynależność do danych, nie stałą cenę ze zrzutu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `test-losowania.php`:

```php
<?php
function poprawneLosowanie($wybrane,$dopuszczalne) {
    if (count($wybrane) !== 2) { return false; }
    foreach ($wybrane as $wiersz) {
        if (!in_array($wiersz,$dopuszczalne,true)) { return false; }
    }
    return true;
}
$a = ["marka"=>"BM","model"=>"alfa","cena"=>"70000"];
$b = ["marka"=>"AM","model"=>"meta","cena"=>"97000"];
$zly = ["marka"=>"X","model"=>"nieistniejący","cena"=>"1"];
foreach ([[[$a,$b],true],[[$a,$a],true],[[$a],false],[[$a,$zly],false]] as $proba) {
    echo poprawneLosowanie($proba[0],[$a,$b]) === $proba[1] ? "OK
" : "BŁĄD
";
}
```

Test nie zakłada konkretnego losowania ani różnicy widocznych wartości.
Odrzuca niepełny lub wymyślony wynik.

</details>
