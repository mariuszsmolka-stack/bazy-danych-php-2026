---
title: Dodawanie rekordu z formularza
mermaid: true
---

# Dodawanie rekordu z formularza

Dyżurny przygotowuje dodatkową salę ćwiczeniową `LAB-A`.
Znasz już walidację, parametry SQL i sesję.
Teraz po poprawnym formularzu powstanie jeden wiersz, a przeglądarka przejdzie na jego kartę.
Korzystaj wyłącznie z kopii `uczniowie_ZS5_php` i działającego `sala.php` z lekcji o parametrach.
Jeśli `LAB-A` już istnieje po Twoich próbach, wybierz wolne oznaczenie `LAB-` z 1-6 literami, cyframi lub łącznikami po prefiksie.

<a id="ćwiczenie-1-dwa-różne-identyfikatory"></a>
<a id="ćwiczenie-2-czy-odświeżenie-dopisało-wiersz"></a>
<a id="zadanie-duplikat-ma-dać-możliwość-poprawki"></a>

## Co wpisujesz, a co nadaje baza?

Formularz przekazuje oznaczenie `LAB-A`.
Identyfikator `id_sali` nadaje baza dzięki `AUTO_INCREMENT`.
Administrator lokalnej kopii dodaje kontu aplikacji tylko prawo potrzebne teraz:

```sql
GRANT INSERT ON uczniowie_ZS5_php.sale TO 'zs5_php'@'localhost';
```

Najważniejszy fragment zapisu wygląda tak; jest częścią pełnego pliku poniżej:

```php
$stmt = mysqli_prepare($db, "INSERT INTO sale (numer_sali) VALUES (?)");
mysqli_stmt_bind_param($stmt, "s", $numer);
mysqli_stmt_execute($stmt);
$id = mysqli_insert_id($db);
```

Nie podajemy kolumny `id_sali` w `INSERT`.
`mysqli_insert_id()` zwraca ID właśnie utworzonego wiersza w tym połączeniu.
Nie obliczaj go przez dodanie jedynki do największego ID.
Nie zakładaj też, że kolejne ID nigdy nie mają przerw.

## Sesja pamięta token, formularz niesie jego kopię

Serwer tworzy losową wartość raz w danej sesji:

```php
if (!isset($_SESSION["token_formularza"])) {
    $_SESSION["token_formularza"] = bin2hex(random_bytes(32));
}
```

`random_bytes(32)` daje losowe bajty, a `bin2hex()` zamienia je na napis możliwy do umieszczenia w polu formularza.
Przy `POST` porównujemy ten napis z kopią przesłaną w ukrytym polu:

```php
$token = $_POST["token"] ?? "";
if (!is_string($token) || !hash_equals($_SESSION["token_formularza"], $token)) {
    http_response_code(403);
    exit("Otwórz formularz ponownie i spróbuj jeszcze raz.");
}
```

`hash_equals()` porównuje tokeny; nie szyfruje formularza.
Błędny token zatrzymuje żądanie przed SQL.
Token CSRF, walidacja oznaczenia i parametr SQL rozwiązują trzy różne problemy.
Token nie jest kontem użytkownika ani zezwoleniem na dowolną zmianę bazy.
To lokalna aplikacja ćwiczeniowa, bez logowania.

## Pełny formularz dodawania

Zapisz `dodaj.php` w `C:\xampp\htdocs\zs5-php`.
Ustaw własne lokalne hasło i port w połączeniu tak samo jak w `sala.php`.
Otwórz `http://localhost/zs5-php/dodaj.php` i dodaj wolną salę testową `LAB-A`.

**Plik `dodaj.php` (pełny kod):**

```php
<?php
session_start();
header("Content-Type: text/html; charset=UTF-8");
if (!isset($_SESSION["token_formularza"])) {
    $_SESSION["token_formularza"] = bin2hex(random_bytes(32));
}
$numer = "";
$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $token = $_POST["token"] ?? "";
    if (!is_string($token) || !hash_equals($_SESSION["token_formularza"], $token)) {
        http_response_code(403);
        exit("Otwórz formularz ponownie i spróbuj jeszcze raz.");
    }
    $pole = $_POST["numer_sali"] ?? "";
    $numer = is_string($pole) ? trim($pole) : "";
    if (preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) !== 1) {
        $komunikat = "Podaj poprawne oznaczenie sali.";
    } else {
        try {
            mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
            $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
            mysqli_set_charset($db, "utf8mb4");
            $stmt = mysqli_prepare($db, "INSERT INTO sale (numer_sali) VALUES (?)");
            mysqli_stmt_bind_param($stmt, "s", $numer);
            mysqli_stmt_execute($stmt);
            $id = mysqli_insert_id($db);
            header("Location: sala.php?id=" . $id, true, 303);
            exit;
        } catch (mysqli_sql_exception $blad) {
            if ($blad->getCode() === 1062) {
                $komunikat = "Taka sala już istnieje. Zmień oznaczenie i wyślij ponownie.";
            } else {
                $komunikat = "Nie udało się dodać sali.";
            }
        }
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Dodaj salę</title></head>
<body>
<h1>Dodaj salę</h1>
<?php if ($komunikat !== ""): ?>
    <p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<?php endif; ?>
<form action="dodaj.php" method="post">
    <input type="hidden" name="token" value="<?= $_SESSION['token_formularza'] ?>">
    <label for="numer_sali">Numer sali</label>
    <input id="numer_sali" name="numer_sali" maxlength="10" required
           value="<?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <button type="submit">Dodaj</button>
</form>
</body>
</html>
```

Zapis `warunek ? wartość1 : wartość2` wybiera jedną z dwóch wartości.
Tutaj dla napisu bierze `trim($pole)`, a dla innego typu pusty napis, który walidacja odrzuci.
Po zapisie `header(..., true, 303)` kieruje na `sala.php` z otrzymanym ID.
`exit` kończy bieżący skrypt, więc formularz nie jest już wypisywany w odpowiedzi `POST`.
Przeglądarka pobiera kartę przez `GET`.

<figure class="lesson-diagram">
<pre class="mermaid-source" hidden>
flowchart TD
    A["POST: token i numer sali"] --> B{"Token i format poprawne?"}
    B -->|Nie| C["Odmowa lub formularz z komunikatem"]
    B -->|Tak| D["INSERT z parametrem"]
    D -->|Duplikat| C
    D -->|Nowy wiersz| E["303: przejdź na kartę"]
    E --> F["GET karty; odświeżenie tylko odczytuje"]
</pre>
<p class="diagram-fallback">Niepoprawny token lub numer zatrzymuje zapis. Poprawne dane trafiają do INSERT. Duplikat wraca do formularza z komunikatem; nowy wiersz prowadzi przez przekierowanie 303 na kartę pobieraną GET.</p>
<figcaption>Odświeżasz kartę rekordu, a nie odpowiedź na formularz zapisu.</figcaption>
</figure>

Przed dodaniem i po nim wykonaj w phpMyAdmin:

```sql
SELECT COUNT(*) AS ile FROM sale WHERE numer_sali = 'LAB-A';
```

Dla wolnego oznaczenia liczba zmienia się z `0` na `1`.
Odśwież kartę dwa razy: nadal ma być `1`.
Przekierowanie ogranicza przypadkowe ponawianie `POST` przy odświeżeniu; unikalność oznaczenia dodatkowo blokuje duplikat.
Nie jest to ogólny mechanizm blokowania każdego podwójnego kliknięcia.

**Typowy błąd:** pokazanie HTML przed `header("Location: ...")`.
Gdy treść już wyszła, przekierowanie może się nie udać.
Dlatego cała obsługa `POST` jest przed `<!doctype html>`.
Nie pomijaj też `exit` po przekierowaniu.


## Pliki do samodzielnej pracy

[Pobierz warsztat ćwiczeń PHP]({{ '/12-php-inf03/pliki/cwiczenia-php.zip' | relative_url }}).
Rozpakuj go do `C:\xampp\htdocs\warsztat-php`, zachowując podfoldery.
To osobne pliki zadań; działający pokaz z początku lekcji pozostaw bez zmian.
W plikach wymagających bazy ustaw swoje lokalne połączenie jak w pokazie i użyj wskazanej kopii danych.
Wszystkie potrzebne sekcje, formularze i polecenia SQL są dostarczone.
Zmieniasz PHP, nie układ strony.

## Pierwsza próba - karta nowo dodanego wiersza

Wybierzesz ID bieżącego zapisu, aby po dodaniu nie otwierać karty innej sali.
Zacznij od `rozszerzenia/e7.php` z paczki warsztatu, na kopii `uczniowie_ZS5_php`.
Otwórz `http://localhost/warsztat-php/rozszerzenia/e7.php`.
Gotowy formularz nie pyta użytkownika o id_sali; ma tylko oznaczenie i token.
Napraw wybór ID do przekierowania, bez zmieniania dostarczonego INSERT.
Dodaj dwa wolne oznaczenia LAB-B i LAB-C.
Każde otwiera swoją kartę, a ID zgadza się z nowym wierszem w Przeglądaj; nie zakładaj kolejnych liczb.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Sprawdź źródło ID po udanym execute, nie napis w formularzu.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/e7.php`:

```php
<?php
session_start();
header("Content-Type: text/html; charset=UTF-8");
if (!isset($_SESSION["token_formularza"])) {
    $_SESSION["token_formularza"] = bin2hex(random_bytes(32));
}
$numer = "";
$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $token = $_POST["token"] ?? "";
    if (!is_string($token) || !hash_equals($_SESSION["token_formularza"], $token)) {
        http_response_code(403);
        exit("Otwórz formularz ponownie i spróbuj jeszcze raz.");
    }
    $pole = $_POST["numer_sali"] ?? "";
    $numer = is_string($pole) ? trim($pole) : "";
    if (preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) !== 1) {
        $komunikat = "Podaj poprawne oznaczenie sali.";
    } else {
        try {
            mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
            $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
            mysqli_set_charset($db, "utf8mb4");
            $stmt = mysqli_prepare($db, "INSERT INTO sale (numer_sali) VALUES (?)");
            mysqli_stmt_bind_param($stmt, "s", $numer);
            mysqli_stmt_execute($stmt);
            $id = mysqli_insert_id($db);
            header("Location: sala.php?id=" . $id, true, 303);
            exit;
        } catch (mysqli_sql_exception $blad) {
            if ($blad->getCode() === 1062) {
                $komunikat = "Taka sala już istnieje. Zmień oznaczenie i wyślij ponownie.";
            } else {
                $komunikat = "Nie udało się dodać sali.";
            }
        }
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Dodaj salę</title></head>
<body>
<h1>Dodaj salę</h1>
<?php if ($komunikat !== ""): ?>
    <p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<?php endif; ?>
<form action="e7.php" method="post">
    <input type="hidden" name="token" value="<?= $_SESSION['token_formularza'] ?>">
    <label for="numer_sali">Numer sali</label>
    <input id="numer_sali" name="numer_sali" maxlength="10" required
           value="<?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <button type="submit">Dodaj</button>
</form>
</body>
</html>
```

mysqli_insert_id odczytuje identyfikator zapisu z tego połączenia.
Stałe ID nie mogłoby poprawnie obsłużyć obu nowych wierszy.

</details>

## Zastosowanie - token z innej sesji

Rozróżnisz poprawne dane od poprawnego kontekstu formularza, potrzebne przy ochronie operacji zapisu.
Zacznij od `rozszerzenia/proba-token.php` z paczki warsztatu, na kopii `uczniowie_ZS5_php`.
Otwórz `http://localhost/warsztat-php/rozszerzenia/proba-token.php`.
W dwóch oddzielnych kontekstach przeglądarki otwórz gotowy podgląd tokenu.
Przed próbą przewidź efekt wysłania w drugim kontekście tokenu skopiowanego z pierwszego; potem wyślij jego własny token.
Obcy token daje 403 i zero nowych wierszy.
Własny token i wolne LAB-T tworzą jeden wiersz; ten sam poprawny format numeru nie wystarczał do pierwszej próby.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Porównaj wartość w żądaniu z tą zapamiętaną przez sesję odbiorcy.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/dodaj.php`:

```php
<?php
session_start();
header("Content-Type: text/html; charset=UTF-8");
if (!isset($_SESSION["token_formularza"])) {
    $_SESSION["token_formularza"] = bin2hex(random_bytes(32));
}
$numer = "";
$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $token = $_POST["token"] ?? "";
    if (!is_string($token) || !hash_equals($_SESSION["token_formularza"], $token)) {
        http_response_code(403);
        exit("Otwórz formularz ponownie i spróbuj jeszcze raz.");
    }
    $pole = $_POST["numer_sali"] ?? "";
    $numer = is_string($pole) ? trim($pole) : "";
    if (preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) !== 1) {
        $komunikat = "Podaj poprawne oznaczenie sali.";
    } else {
        try {
            mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
            $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
            mysqli_set_charset($db, "utf8mb4");
            $stmt = mysqli_prepare($db, "INSERT INTO sale (numer_sali) VALUES (?)");
            mysqli_stmt_bind_param($stmt, "s", $numer);
            mysqli_stmt_execute($stmt);
            $id = mysqli_insert_id($db);
            header("Location: sala.php?id=" . $id, true, 303);
            exit;
        } catch (mysqli_sql_exception $blad) {
            if ($blad->getCode() === 1062) {
                $komunikat = "Taka sala już istnieje. Zmień oznaczenie i wyślij ponownie.";
            } else {
                $komunikat = "Nie udało się dodać sali.";
            }
        }
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Dodaj salę</title></head>
<body>
<h1>Dodaj salę</h1>
<?php if ($komunikat !== ""): ?>
    <p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<?php endif; ?>
<form action="dodaj.php" method="post">
    <input type="hidden" name="token" value="<?= $_SESSION['token_formularza'] ?>">
    <label for="numer_sali">Numer sali</label>
    <input id="numer_sali" name="numer_sali" maxlength="10" required
           value="<?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <button type="submit">Dodaj</button>
</form>
</body>
</html>
```

Serwer porównuje token z własną sesją.
Token innej sesji nie pasuje, mimo że wygląda jak poprawny długi napis.

</details>

## Zastosowanie - konflikt nie usuwa wpisanej wartości

Obsłużysz błąd zapisu tak, aby użytkownik mógł poprawić dane bez zaczynania formularza od nowa.
Zacznij od `rozszerzenia/dodaj.php` z paczki warsztatu, na kopii `uczniowie_ZS5_php`.
Otwórz `http://localhost/warsztat-php/rozszerzenia/dodaj.php`.
W kopii szkolnej istnieje już sala 32.
Przewidź zachowanie po jej ponownym dodaniu, potem po poprawieniu oznaczenia na wolne LAB-D; dopracuj komunikat, jeśli nie wskazuje następnego kroku.
Po 32: nadal jeden wiersz 32, brak przekierowania, wpis pozostaje w polu.
Po LAB-D: jeden nowy wiersz i karta z jego ID.
Zapisz oba stany, nie tylko dwa komunikaty.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź</summary>

Poprawny format i unikalność są rozstrzygane w różnych miejscach.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie</summary>

Pełny kod `rozszerzenia/dodaj.php`:

```php
<?php
session_start();
header("Content-Type: text/html; charset=UTF-8");
if (!isset($_SESSION["token_formularza"])) {
    $_SESSION["token_formularza"] = bin2hex(random_bytes(32));
}
$numer = "";
$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $token = $_POST["token"] ?? "";
    if (!is_string($token) || !hash_equals($_SESSION["token_formularza"], $token)) {
        http_response_code(403);
        exit("Otwórz formularz ponownie i spróbuj jeszcze raz.");
    }
    $pole = $_POST["numer_sali"] ?? "";
    $numer = is_string($pole) ? trim($pole) : "";
    if (preg_match('/\A[A-Za-z0-9-]{1,10}\z/', $numer) !== 1) {
        $komunikat = "Podaj poprawne oznaczenie sali.";
    } else {
        try {
            mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
            $db = mysqli_connect("localhost", "zs5_php", "ZASTAP_WLASNYM_HASLEM", "uczniowie_ZS5_php", 3306);
            mysqli_set_charset($db, "utf8mb4");
            $stmt = mysqli_prepare($db, "INSERT INTO sale (numer_sali) VALUES (?)");
            mysqli_stmt_bind_param($stmt, "s", $numer);
            mysqli_stmt_execute($stmt);
            $id = mysqli_insert_id($db);
            header("Location: sala.php?id=" . $id, true, 303);
            exit;
        } catch (mysqli_sql_exception $blad) {
            if ($blad->getCode() === 1062) {
                $komunikat = "Taka sala już istnieje. Zmień oznaczenie i wyślij ponownie.";
            } else {
                $komunikat = "Nie udało się dodać sali.";
            }
        }
    }
}
?>
<!doctype html>
<html lang="pl">
<head><meta charset="UTF-8"><title>Dodaj salę</title></head>
<body>
<h1>Dodaj salę</h1>
<?php if ($komunikat !== ""): ?>
    <p><?= htmlspecialchars($komunikat, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?></p>
<?php endif; ?>
<form action="dodaj.php" method="post">
    <input type="hidden" name="token" value="<?= $_SESSION['token_formularza'] ?>">
    <label for="numer_sali">Numer sali</label>
    <input id="numer_sali" name="numer_sali" maxlength="10" required
           value="<?= htmlspecialchars($numer, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
    <button type="submit">Dodaj</button>
</form>
</body>
</html>
```

Błąd 1062 wraca do formularza bez czyszczenia numeru.
Dopiero udane wykonanie prowadzi na nową kartę.

</details>
