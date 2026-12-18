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

## Ćwiczenie 1. Dwa różne identyfikatory

Ktoś proponuje pola `id_sali` i `numer_sali`, oba wpisywane przez użytkownika.
Celem jest zdecydowanie, kto nadaje każdą wartość.
Dane: nowa sala ma oznaczenie `LAB-B`, a tabela ma klucz główny z `AUTO_INCREMENT`.
Zapisz listę potrzebnych pól formularza, SQL dodawania i sposób odczytania ID po sukcesie.
Zaliczenie: użytkownik nie zgaduje ID, a link do karty pochodzi z wyniku bieżącego zapisu.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Oddziel oznaczenie widoczne na drzwiach od technicznego klucza wiersza.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Pola to `numer_sali` oraz techniczne ukryte `token`; użytkownik wpisuje tylko oznaczenie.
SQL: `INSERT INTO sale (numer_sali) VALUES (?)`.
Po `execute` odczytujemy `$id = mysqli_insert_id($db);` i używamy go w adresie karty.
Nie wysyłamy własnego ID do bazy.

</details>

## Ćwiczenie 2. Czy odświeżenie dopisało wiersz?

Wybierz wolne `LAB-B` i upewnij się w phpMyAdmin, że licznik dla niego wynosi `0`.
Dodaj je przez `dodaj.php`, zapisz ID i adres po przekierowaniu, a potem odśwież tę kartę dwa razy.
Celem jest sprawdzenie danych, nie tylko obserwowanie komunikatu.
Zaliczenie: notatka ma liczby przed dodaniem, po dodaniu i po odświeżeniach oraz wskazuje, który plik wykonał SQL dodawania.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Sprawdź metodę ostatniego żądania w narzędziach przeglądarki. Karta wykonuje odczyt.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

Liczby to `0`, `1`, `1`.
`dodaj.php` wykonał `INSERT` podczas `POST`.
Adres kończy się na `sala.php?id=...`; kolejne odświeżenia wysyłają `GET` do karty i nie dopisują wierszy.
Odczyt tego samego ID nadal pokazuje `LAB-B`.

</details>

## Zadanie. Duplikat ma dać możliwość poprawki

W kopii ćwiczeniowej istnieje już sala `32`.
Zaprojektuj zachowanie formularza po próbie jej ponownego dodania: krótki komunikat, zachowana wartość i możliwość poprawienia jej bez zaczynania od początku.
Sprawdź w `dodaj.php`, czy działa tak, jak zaplanowano; w razie potrzeby popraw obsługę błędu i pole `value`.
Następnie zmień `32` na wolne `LAB-C` i wyślij ponownie.
Zaliczenie: pierwsza próba pozostawia dokładnie jeden wiersz `32`, nie przekierowuje na nową kartę, a druga tworzy dokładnie jeden `LAB-C` i otwiera jego kartę.
Zapisz oba wyniki SQL i własną propozycję komunikatu.

<details markdown="1" class="lesson-hint">
<summary>Pokaż podpowiedź</summary>

Poprawny format nie gwarantuje wolnego oznaczenia. O unikalności rozstrzyga baza; komunikat należy do formularza.

</details>

<details markdown="1" class="lesson-solution">
<summary>Pokaż rozwiązanie</summary>

W pełnym `dodaj.php` obsługa jest już przygotowana.
Ten fragment zastępuje wnętrze `catch`, jeśli przygotowujesz własny komunikat:

```php
if ($blad->getCode() === 1062) {
    $komunikat = "Taka sala już istnieje. Zmień oznaczenie i wyślij ponownie.";
} else {
    $komunikat = "Nie udało się dodać sali.";
}
```

`1062` to błąd zduplikowanej wartości unikalnej.
Nie czyścimy `$numer`, więc istniejące `value` odtwarza `32` przez `htmlspecialchars()`.
Przekierowanie jest tylko po udanym `execute`, nigdy w obsłudze błędu.
Po pierwszej próbie `COUNT(*)` dla `32` nadal wynosi `1`, a liczba wszystkich sal nie rośnie.
Po poprawce `COUNT(*)` dla `LAB-C` wynosi `1`; karta ma ID nadane temu nowemu wierszowi.
Dokładna treść własnego komunikatu może być inna, ale musi mówić, co poprawić.

</details>

Zapisz, dlaczego dane mogą mieć poprawny format, a mimo to nie zostać dodane.
