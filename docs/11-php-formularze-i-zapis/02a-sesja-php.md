---
title: Sesja PHP i pamięć między żądaniami
---

# Sesja PHP i pamięć między żądaniami

Masz narzędzie do sprawdzania dostępności sal. Chcesz, żeby strona pamiętała wybrane piętro, gdy przejdziesz do innej podstrony. Zwykła zmienna `$pietro` tego nie zrobi. Przy następnym żądaniu serwer uruchomi skrypt od początku. Możesz jednak zapisać wybór w **sesji**.

PHP zwykle przechowuje dane sesji na serwerze. Przeglądarka dostaje małe ciasteczko z identyfikatorem sesji. Przy następnym żądaniu odsyła identyfikator, a PHP wie, które dane odczytać. Ciasteczko z identyfikatorem nie zawiera całej tablicy `$_SESSION`.

## 1. Sprawdź, co przetrwa odświeżenie

Zapisz `sesja.php` obok plików z wcześniejszych lekcji. Otwórz `http://localhost/zs5-php/sesja.php` przy włączonym Apache. MariaDB nie jest potrzebna.

```php
<?php
session_start();
header("Content-Type: text/html; charset=UTF-8");

$lokalnie = 0;
$lokalnie++;

$_SESSION["odczyty"] = ($_SESSION["odczyty"] ?? 0) + 1;

echo "<p>Zwykła zmienna: $lokalnie</p>";
echo "<p>Liczba otwarć w tej sesji: " . $_SESSION["odczyty"] . "</p>";
```

Przy pierwszym otwarciu widzisz `1` i `1`. Po odświeżeniu widzisz `1` i `2`. `$lokalnie` za każdym razem dostaje `0`, po czym rośnie o jeden. `$_SESSION["odczyty"]` zaczyna od zera tylko wtedy, gdy klucza jeszcze nie ma. Zapis `?? 0` właśnie to oznacza.

## 2. Trzy zasady na następne lekcje

1. Wywołaj `session_start()` przed pierwszym HTML i `echo`. PHP może wtedy wysłać nagłówek z ciasteczkiem i odczytać zapisane dane sesji.
2. Jeśli dwa pliki mają korzystać z tych samych danych, w obu zacznij sesję. Użyj też tego samego klucza w `$_SESSION`.
3. Sesja rozpoznaje ciąg żądań tej samej przeglądarki. Sama nie sprawdza, kim jest osoba przy komputerze. Nie jest logowaniem ani zastępstwem dla bazy danych.

Później formularz dostanie losowy napis z sesji i odeśle go razem z danymi. PHP porówna go z wersją zapamiętaną na serwerze. Jeśli napisy się nie zgadzają, aplikacja nie wykona zapisu. Na razie skup się na tym, **skąd serwer bierze zapamiętaną wartość**.

## Ćwiczenie 1. Dwie karty, jeden licznik?

Otwórz `sesja.php`, a następnie otwórz ten sam adres w drugiej karcie tej samej przeglądarki. Na koniec otwórz go w nowym oknie prywatnym. Przewidź, które żądania zwiększą ten sam licznik.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Zastanów się, które karty korzystają z tego samego zestawu ciasteczek.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Dwie zwykłe karty tej samej przeglądarki i tego samego profilu używają tego samego ciasteczka dla `localhost`. Nowe okno prywatne, bez wcześniejszej sesji dla tego adresu, zaczyna od `1`. Wartość nie zależy od liczby otwartych kart, tylko od żądań przypisanych do sesji.

</details>

## Ćwiczenie 2. Licznik w drugim pliku

Napisz `stan-sesji.php`. Ma wyświetlać wartość licznika, ale jej nie zwiększać. Sprawdź, że odświeżanie tej strony nie zmienia wyniku. Potem otwórz `sesja.php` i ponownie odczytaj stan.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Potrzebujesz tego samego klucza `odczyty`, ale bez przypisania.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

```php
<?php
session_start();
header("Content-Type: text/html; charset=UTF-8");

$liczba = $_SESSION["odczyty"] ?? 0;
echo "<p>Stan licznika: $liczba</p>";
```

Jeśli licznik jeszcze nie istnieje, strona pokaże `0`, ale go nie utworzy. Po otwarciu `sesja.php` odczyta już zapisaną wartość.

</details>

## Zadanie. Wyzeruj tylko własny licznik

Dodaj do `stan-sesji.php` przycisk „Wyzeruj”. Ma usuwać tylko klucz `odczyty` po wysłaniu `POST`. Otwarcie strony zwykłym linkiem nie może zerować licznika. Nie kasuj innych danych z `$_SESSION`. To ćwiczenie dotyczy lokalnego licznika; w formularzu zmieniającym bazę dojdzie sprawdzenie tokenu.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Użyj `unset()` na jednym kluczu. Zrób to przed odczytaniem stanu i tylko wewnątrz `if` sprawdzającego metodę żądania.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

```php
<?php
session_start();
header("Content-Type: text/html; charset=UTF-8");

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    unset($_SESSION["odczyty"]);
    header("Location: stan-sesji.php", true, 303);
    exit;
}

$liczba = $_SESSION["odczyty"] ?? 0;
echo "<p>Stan licznika: $liczba</p>";
?>
<form action="stan-sesji.php" method="post">
    <button type="submit">Wyzeruj</button>
</form>
```

Po kliknięciu przeglądarka dostaje przekierowanie i wraca do odczytu. Stan wynosi `0`. Następne otwarcie `sesja.php` da `1`. Inne klucze sesji pozostają na miejscu.

</details>
