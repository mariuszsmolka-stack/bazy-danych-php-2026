---
title: "Konta MariaDB: kto może czytać, a kto zmieniać?"
---

# Konta MariaDB: kto może czytać, a kto zmieniać?

## Uczeń w tabeli i konto do logowania

Łukasz Lis jest wierszem w tabeli `uczniowie`. Nie oznacza to, że może zalogować się do MariaDB. **Wiersz opisuje ucznia, a konto MariaDB służy do logowania i otrzymuje uprawnienia.** Utworzenie konta nie dodaje osoby do tabeli.

Czytelnik planu ma go zobaczyć. Osoba aktualizująca plan ma zmieniać istniejące spotkania. Czy oboje potrzebują tych samych praw?

Pracujesz na fikcyjnym planie zajęć ZS5 przy ul. Ogrodowej w Wałbrzychu. Korzystasz z danych z [lekcji INSERT]({{ '/10-projekt-bazy/02-uczniowie-zs5-insert.html' | relative_url }}): 3 klasy, 3 sale, 4 przedmioty, 8 uczniów i 6 spotkań. Nie dodawaj tego zestawu drugi raz.

Wszystkie zmiany z tej lekcji wykonuj w **`uczniowie_ZS5_lab`**, przygotowanej [według instrukcji laboratorium]({{ '/10-projekt-bazy/03-ograniczenia.html#przygotuj-osobne-laboratorium' | relative_url }}). Baza wzorcowa `uczniowie_ZS5` pozostaje bez zmian. W phpMyAdmin wybierz bazę laboratoryjną i zakładkę **SQL**. Wykonuj bloki osobno, w podanej kolejności. Rozwiązanie uruchamiaj tylko wtedy, gdy nie wykonałeś już danego kroku.
W tej lekcji używasz lokalnej instancji MariaDB i dwóch nowych kont ćwiczeniowych. Potrzebne jest konto administratora mogące tworzyć konta, nadawać wskazane prawa i je odbierać. Jeśli bieżące konto tego nie potrafi, poproś o przygotowanie ćwiczenia. Nie obchodź ograniczenia.

## Zanim zaczniesz: sesje i hasła

Zapis `'zs5_czytelnik_lab'@'localhost'` zawiera nazwę **i host**. Wskazuje konto do połączeń lokalnych. Konto z innym hostem jest innym kontem.

Symbole `WPISZ_WLASNE_HASLO_CZYTELNIKA` i `WPISZ_WLASNE_HASLO_EDYTORA` w poniższych poleceniach zastąp lokalnie dwoma własnymi hasłami. To nie są gotowe hasła do użycia. Nie zapisuj swoich haseł w rozwiązaniu oddawanym do sprawdzenia ani w repozytorium.

Utrzymuj osobną sesję administratora. Próby wykonuj w **nowym połączeniu odpowiedniego konta**, nie w drugiej zakładce SQL nadal zalogowanej jako administrator.

W phpMyAdmin nowe logowanie jest możliwe, jeśli lokalna konfiguracja pokazuje formularz logowania. Użyj osobnego okna prywatnego i wpisz konto ćwiczeniowe. Gdy XAMPP automatycznie loguje administratora, nie zmieniaj konfiguracji na potrzeby ćwiczenia: użyj klienta z XAMPP w osobnym terminalu:

```text
C:\xampp\mysql\bin\mysql.exe --host=localhost --user=zs5_czytelnik_lab --password --default-character-set=utf8mb4
```

Hasło wpisz dopiero na żądanie klienta. Dla drugiego konta zmień nazwę na `zs5_planista_lab`. Polecenia SQL wklejaj do klienta; kończ sesję przez `exit`. Jeśli serwer działa na niestandardowym porcie, dodaj jego rzeczywisty `--port`.

## Plan uprawnień

| Konto ćwiczeniowe | Odczyt | Zmiana istniejącego planu | Dodawanie wierszy |
| --- | --- | --- | --- |
| Czytelnik | Wszystkie tabele laboratorium | Nie | Nie |
| Planista | Klasy, sale, przedmioty i zajęcia | `UPDATE` wyłącznie tabeli `zajecia` | Nie |

`baza.*` obejmuje wszystkie tabele tej bazy, a `baza.tabela` jedną konkretną tabelę. Planista nie potrzebuje odczytu danych uczniów do przeniesienia zajęć.

W prawach na poziomie bazy znak `_` może działać jak symbol dowolnego znaku. Dlatego w poleceniu dla czytelnika zapisujemy nazwę jako **`uczniowie\_ZS5\_lab`** w znakach backtick. Ukośniki chronią podkreślenia; właściwa nazwa bazy nadal brzmi `uczniowie_ZS5_lab`. Przy prawach do konkretnej tabeli używamy jej zwykłej nazwy.

## 1. Administrator: utwórz konta

Najpierw w sesji administratora sprawdź własne konto i laboratorium:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza, CURRENT_USER() AS konto;
```
Nazwy ćwiczeniowe mają być wolne. `CREATE USER` nie nadpisze istniejącego konta. Jeśli konto o tej nazwie już istnieje, zatrzymaj się i ustal, czy pochodzi z twojej wcześniejszej próby. Nie usuwaj cudzego konta i nie używaj `CREATE OR REPLACE`.

Po zastąpieniu symboli hasłami wykonaj:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
CREATE USER 'zs5_czytelnik_lab'@'localhost' IDENTIFIED BY 'WPISZ_WLASNE_HASLO_CZYTELNIKA';
CREATE USER 'zs5_planista_lab'@'localhost' IDENTIFIED BY 'WPISZ_WLASNE_HASLO_EDYTORA';
```
Powstaną dwa konta, jeszcze bez praw do danych. `USE` wybiera kontekst pracy, ale samo nie ogranicza administracyjnego `CREATE USER`. O zakresie dostępu rozstrzygają kolejne polecenia `GRANT`.

## 2. Administrator: nadaj tylko potrzebne prawa

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
GRANT SELECT ON `uczniowie\_ZS5\_lab`.* TO 'zs5_czytelnik_lab'@'localhost';
GRANT SELECT ON uczniowie_ZS5_lab.klasy TO 'zs5_planista_lab'@'localhost';
GRANT SELECT ON uczniowie_ZS5_lab.sale TO 'zs5_planista_lab'@'localhost';
GRANT SELECT ON uczniowie_ZS5_lab.przedmioty TO 'zs5_planista_lab'@'localhost';
GRANT SELECT, UPDATE ON uczniowie_ZS5_lab.zajecia TO 'zs5_planista_lab'@'localhost';
```
`GRANT prawo ON zakres TO konto` nadaje wskazane prawo w danym zakresie. Nie nadajemy `UPDATE` na całej bazie. `INSERT` jest osobnym uprawnieniem: planista go nie otrzymał, bo ma zmieniać już zapisane spotkania.

```sql
SHOW GRANTS FOR 'zs5_czytelnik_lab'@'localhost';
SHOW GRANTS FOR 'zs5_planista_lab'@'localhost';
```
Sprawdź zakresy i listy praw według tabeli. Serwer może pokazać dodatkowy techniczny wpis o samym koncie i uwierzytelnianiu. Nie oznacza on przyznania odczytu wszystkich baz. Nie publikuj całego wyniku, jeśli zawiera dane uwierzytelniania. Po tych poleceniach nie potrzeba ręcznego odświeżania tabel systemowych.

## 3. Czytelnik: nowe połączenie, odczyt i odmowa zapisu

Zaloguj się jako czytelnik zgodnie z instrukcją sesji. Zawsze najpierw sprawdź:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza, CURRENT_USER() AS konto;
SELECT numer_sali FROM sale ORDER BY numer_sali;
```
Konto ma być `zs5_czytelnik_lab@localhost`, baza `uczniowie_ZS5_lab`. Widzisz sale `205`, `32`, `32A` i ewentualne sale ćwiczeniowe z poprzednich lekcji. Jeśli widzisz administratora, nie testujesz praw czytelnika.

Teraz spróbuj zapisu, który niczego nie zmieni nawet po przypadkowym nadaniu prawa:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
UPDATE zajecia SET id_sali = id_sali WHERE id_zajec = 0;
```
Oczekujesz odmowy uprawnienia `UPDATE`, zwykle błędu `1142`. Warunek bez pasującego wiersza nie zastępuje prawa do wykonania polecenia. Brak odmowy oznacza, że trzeba sprawdzić konto i jego przyznane prawa. Nie przechodź dalej z niezgodnym wynikiem.

## 4. Planista: odczyt i zmiana jednego spotkania

Zamknij połączenie czytelnika. Otwórz nowe jako `zs5_planista_lab`. Sprawdź konto oraz dokładnie to samo wtorkowe spotkanie co w poprzedniej lekcji:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza, CURRENT_USER() AS konto;
SELECT z.id_zajec, k.oznaczenie, p.nazwa,
       z.data_zajec, z.godzina_rozpoczecia, s.numer_sali
FROM zajecia AS z
INNER JOIN klasy AS k ON z.id_klasy = k.id_klasy
INNER JOIN przedmioty AS p ON z.id_przedmiotu = p.id_przedmiotu
INNER JOIN sale AS s ON z.id_sali = s.id_sali
WHERE k.oznaczenie = '3TI' AND p.nazwa = 'Bazy danych'
  AND z.data_zajec = '2026-12-01'
  AND z.godzina_rozpoczecia = '08:00:00';
```
Oczekujesz konta `zs5_planista_lab@localhost` i jednego spotkania. Po lekcji `UPDATE` jego sala to już `32`; po samym imporcie to `205`. Oba stany są rozpoznawalne. Sprawdź też, że sala docelowa `32` istnieje dokładnie raz:

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = '32';
```
Jeżeli podgląd znalazł jeden właściwy wiersz i jedną salę, wykonaj cały blok, ponownie pobierający identyfikatory:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
SET @spotkanie = (
    SELECT z.id_zajec FROM zajecia AS z
    INNER JOIN klasy AS k ON z.id_klasy = k.id_klasy
    INNER JOIN przedmioty AS p ON z.id_przedmiotu = p.id_przedmiotu
    WHERE k.oznaczenie = '3TI' AND p.nazwa = 'Bazy danych'
      AND z.data_zajec = '2026-12-01'
      AND z.godzina_rozpoczecia = '08:00:00'
);
SET @nowa_sala = (SELECT id_sali FROM sale WHERE numer_sali = '32');
SELECT id_zajec, id_sali FROM zajecia WHERE id_zajec = @spotkanie;
UPDATE zajecia SET id_sali = @nowa_sala WHERE id_zajec = @spotkanie;
SELECT ROW_COUNT() AS zmienione_wiersze;
```
Polecenie jest dozwolone. Zmieni jeden wiersz, jeśli był w `205`, albo zero, jeśli był już w `32`. W obu przypadkach powtórz odczyt spotkania: sala ma wynosić `32`, a termin i liczba zajęć pozostają te same. Brak faktycznej zmiany wartości nie jest odmową uprawnienia.

Planista nie otrzymał `INSERT`. Sprawdź to osobno na poleceniu, które nie doda wierszy nawet przy błędnej konfiguracji:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
INSERT INTO zajecia (id_klasy, id_sali, id_przedmiotu, data_zajec, godzina_rozpoczecia)
SELECT id_klasy, id_sali, id_przedmiotu, data_zajec, godzina_rozpoczecia
FROM zajecia WHERE 1 = 0;
```
Oczekujesz odmowy `INSERT` do `zajecia`. Ten wariant `INSERT ... SELECT` pobiera wartości z odczytu zamiast z `VALUES`. Warunek `1 = 0` jest zawsze fałszywy, więc nie dostarcza żadnych wierszy. Mimo to polecenie wymaga prawa `INSERT`. Dzięki temu test nie dopisze spotkań, nawet gdy omyłkowo przyznano zbyt szerokie prawa.

## 5. Administrator: cofnij UPDATE i sprawdź nową sesję

Zamknij sesję planisty. W zachowanej sesji administratora wykonaj:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
REVOKE UPDATE ON uczniowie_ZS5_lab.zajecia FROM 'zs5_planista_lab'@'localhost';
```

```sql
SHOW GRANTS FOR 'zs5_planista_lab'@'localhost';
```
W zakresie `zajecia` pozostaje `SELECT`, a znika `UPDATE`. `REVOKE` odbiera wskazane prawo; nie usuwa konta i nie cofa wcześniejszej zmiany planu.

Zaloguj się **ponownie** jako planista. Nowe połączenie eliminuje wątpliwości dotyczące praw zachowanych w starej sesji:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza, CURRENT_USER() AS konto;
SELECT COUNT(*) AS spotkania FROM zajecia;
```

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
UPDATE zajecia SET id_sali = id_sali WHERE id_zajec = 0;
```
Odczyt nadal działa, zapis zostaje odrzucony. To sprawdzenie wykonujesz jako planista, nie jako administrator.

## Ćwiczenie 1 - sprawdź granicę prawa do tabeli

Przed usunięciem kont otwórz nowe połączenie planisty. Spróbuj odczytać imiona z `uczniowie`. Wyjaśnij wynik i porównaj go z dozwolonym odczytem sal. Czy uprawnienie do jednej tabeli obejmuje sąsiednie tabele?

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 1</summary>

Wróć do listy czterech tabel dostępnych planiście. Dane uczniów nie są potrzebne do zmiany sali całej klasy.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 1</summary>

```sql
USE uczniowie_ZS5_lab;
SELECT CURRENT_USER() AS konto;
SELECT imie FROM uczniowie;
```

```sql
SELECT numer_sali FROM uczniowie_ZS5_lab.sale ORDER BY numer_sali;
```
Pierwsza próba kończy się odmową `SELECT` do `uczniowie`, druga pokazuje sale. Prawo do `zajecia` nie rozszerza się automatycznie na całą bazę. Nie naprawiaj odmowy przez nadanie praw, których rola nie potrzebuje.

</details>
## Ćwiczenie 2 - sprawdź różnicę między odczytem i zmianą

Po cofnięciu `UPDATE` połącz się jeszcze raz jako planista. Wykonaj odczyt jednego istniejącego spotkania, a potem próbę przypisania tej samej sali do niego. Najpierw znajdź jego identyfikator. Czy brak zmiany wartości zwalnia z potrzeby posiadania prawa `UPDATE`?

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 2</summary>

Uprawnienie dotyczy polecenia, a nie tego, czy nowa wartość różni się od starej.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 2</summary>

```sql
USE uczniowie_ZS5_lab;
SELECT CURRENT_USER() AS konto;
SELECT z.id_zajec, k.oznaczenie, p.nazwa,
       z.data_zajec, z.godzina_rozpoczecia, s.numer_sali
FROM zajecia AS z
INNER JOIN klasy AS k ON z.id_klasy = k.id_klasy
INNER JOIN przedmioty AS p ON z.id_przedmiotu = p.id_przedmiotu
INNER JOIN sale AS s ON z.id_sali = s.id_sali
WHERE k.oznaczenie = '3TI' AND p.nazwa = 'Bazy danych'
  AND z.data_zajec = '2026-12-01'
  AND z.godzina_rozpoczecia = '08:00:00';
```
Po potwierdzeniu jednego wiersza wykonaj cały blok na tym samym koncie:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
SET @spotkanie = (
    SELECT z.id_zajec FROM zajecia AS z
    INNER JOIN klasy AS k ON z.id_klasy = k.id_klasy
    INNER JOIN przedmioty AS p ON z.id_przedmiotu = p.id_przedmiotu
    WHERE k.oznaczenie = '3TI' AND p.nazwa = 'Bazy danych'
      AND z.data_zajec = '2026-12-01'
      AND z.godzina_rozpoczecia = '08:00:00'
);
SET @nowa_sala = (SELECT id_sali FROM sale WHERE numer_sali = '32');
UPDATE zajecia SET id_sali = id_sali WHERE id_zajec = @spotkanie;
```
Baza odmówi wykonania `UPDATE`. To inna sytuacja niż „0 zmienionych wierszy” przy dozwolonym poleceniu z poprzedniego etapu. Odczyt nadal pokazuje istniejące spotkanie.

</details>
## Zadanie samodzielne - dobierz zakres zamiast mnożyć prawa

Masz przygotować rolę, która tylko zmienia istniejący plan. Oceń trzy propozycje: A - `UPDATE` wszystkich tabel laboratorium; B - odczyt czterech potrzebnych tabel i `UPDATE` tylko `zajecia`; C - sam `INSERT` na `zajecia`. Wybierz właściwą i wskaż dwa testy na osobnym koncie, które potwierdzą zakres. Nie nadawaj dodatkowych praw podczas odpowiedzi.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie samodzielne</summary>

Oddziel dodawanie wiersza od zmiany istniejącego. Rozważ też, czy trzeba pozwolić zmieniać słowniki i dane uczniów.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie samodzielne</summary>

Właściwa jest B, zgodnie z początkowym zestawem `GRANT` dla planisty. A pozwalałaby zmieniać zbyt wiele tabel. C pozwalałaby dodawać, lecz nie zmieniać zapisanych zajęć. W nowej sesji sprawdź `CURRENT_USER()`, dozwolony odczyt sal oraz odrzucony `INSERT`. Przed cofnięciem prawa sprawdziliśmy też dozwolony `UPDATE`; po `REVOKE` nowa sesja ma już odrzucać ten zapis. Nie nadajemy prawa ponownie tylko po to, żeby powtarzać test.

</details>
## 6. Administrator: usuń wyłącznie konta z ćwiczenia

Zamknij wszystkie sesje ćwiczeniowe. W sesji administratora sprawdź, że to nadal twoje dwa konta utworzone na początku lekcji, potem usuń je:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
DROP USER 'zs5_czytelnik_lab'@'localhost';
DROP USER 'zs5_planista_lab'@'localhost';
```
Po powodzeniu otwórz nowy klient i spróbuj zalogować się każdą z tych nazw z wcześniej wybranym hasłem. Oczekujesz odmowy logowania, np. `1045`. Sprawdzaj **nowe połączenie**: usunięcie konta nie jest niezawodnym sposobem zakończenia sesji, która już była otwarta.

Administrator może nadal odczytać plan:

```sql
SELECT COUNT(*) AS spotkania FROM uczniowie_ZS5_lab.zajecia;
```
Liczba spotkań jest taka sama jak przed ćwiczeniem kont. `DROP USER` usunął konta, nie wiersze planu i nie uczniów.

## Gdy wynik jest inny niż oczekiwany

- Odmowa `CREATE USER` lub `GRANT` => bieżące konto nie ma potrzebnych praw administracyjnych. Ustal przygotowanie laboratorium, zamiast obchodzić ograniczenia.
- Konto już istnieje => zatrzymaj się i ustal jego pochodzenie. Nie usuwaj go automatycznie.
- Logowanie nie działa przed ćwiczeniem => sprawdź nazwę, host, port i hasło. Błąd połączenia z nieuruchomionym serwerem nie dowodzi usunięcia konta.
- Zapis działa mimo oczekiwanej odmowy => sprawdź `CURRENT_USER()` i `SHOW GRANTS` tego konta. Test wykonany jako administrator niczego nie mówi o prawach czytelnika.
- Zapis po `REVOKE` nadal działa => zamknij stare połączenie, połącz się ponownie i sprawdź, czy konto nie otrzymało dodatkowych praw z innego źródła.

## Własny wniosek

Zapisz własny przykład różnicy między kontem a uczniem oraz między `REVOKE` a `DROP USER`. Dołącz nazwy kont i wyniki dozwolonej oraz odrzuconej próby, bez haseł.

Źródła: [GRANT](https://mariadb.com/docs/server/reference/sql-statements/account-management-sql-statements/grant), [REVOKE](https://mariadb.com/docs/server/reference/sql-statements/account-management-sql-statements/revoke), [DROP USER](https://mariadb.com/docs/server/reference/sql-statements/account-management-sql-statements/drop-user) w dokumentacji MariaDB.
