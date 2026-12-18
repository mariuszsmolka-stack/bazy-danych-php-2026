---
title: "Dostęp do danych - rozwinięcie w SQL dla XAMPP"
mermaid: true
---

<a id="dostęp-do-danych---użytkownicy-i-uprawnienia-w-xampp"></a>

# Dostęp do danych - rozwinięcie w SQL dla XAMPP

## Kto potrzebuje klucza do których drzwi?

W fikcyjnej szkole przy ul. Ogrodowej w Wałbrzychu jedna osoba drukuje listę uczniów, druga dopisuje sale, a trzecia poprawia plan.
Czy każda z nich powinna móc usunąć tabelę z uczniami?
Zapisz swoją odpowiedź przed rozpoczęciem prób.

**Wiersz w tabeli `uczniowie` opisuje osobę, a konto MariaDB służy do logowania.**
Dopisanie ucznia nie tworzy konta serwera.
Konto można porównać do podpisanego klucza, a uprawnienia do drzwi, które ten klucz otwiera.

<figure class="lesson-diagram">
<pre class="mermaid-source" hidden>
flowchart LR
    K["Konto"] --> P["Przyznane prawa"]
    P --> O["Odczyt listy uczniów"]
    P --> Z["Zmiana planu"]
    P -.-> N["Brak prawa do usunięcia tabeli"]
</pre>
<p class="diagram-fallback">Konto => przyznane prawa => dozwolone działania, np. odczyt listy lub zmiana planu.<br>
Brak prawa do usunięcia tabeli => serwer odrzuca tę próbę.</p>
<figcaption>To samo konto może mieć różne prawa do różnych tabel.</figcaption>
</figure>

## Przygotuj miejsce pracy

To rozwinięcie [lekcji o kontach i formularzach phpMyAdmin]({{ '/10-projekt-bazy/06-konta-mariadb.html' | relative_url }}).
W XAMPP uruchom **Apache** i **MySQL**, a następnie otwórz phpMyAdmin przyciskiem **Admin** przy MySQL.
W typowej instalacji XAMPP przycisk MySQL uruchamia MariaDB.

Pracujesz wyłącznie w **`uczniowie_ZS5_lab`**.
Jeżeli kopii jeszcze nie ma, przygotuj ją według [instrukcji laboratorium]({{ '/10-projekt-bazy/03-ograniczenia.html#przygotuj-osobne-laboratorium' | relative_url }}).
Gotowej kopii nie importuj ponownie.
Pozostaw `utf8mb4` i `utf8mb4_polish_ci`.
Wzorcowej bazy `uczniowie_ZS5` nie zmieniamy.

W laboratorium są znane tabele: `klasy`, `uczniowie`, `sale`, `przedmioty` i `zajecia`.
Dodatkowe tabele z nazwą `robocza08` posłużą wyłącznie do prób tworzenia, zmiany i usuwania struktury.
Nie dodajemy do pięciu szkolnych tabel żadnych kolumn.

### Dwie sesje, dwa zadania

- **Administrator** tworzy konta i nadaje prawa w zakładce **SQL** phpMyAdmin.
- **Konto ćwiczeniowe** wykonuje próbę w osobnym połączeniu.

Ograniczeń nie sprawdzaj jako administrator.
Każdy blok wykonuj osobno.
Jeśli nazwa konta lub tabeli roboczej już istnieje, zatrzymaj się i sprawdź wcześniejszą próbę.
Nie nadpisuj jej przez `OR REPLACE` ani nie usuwaj istniejących danych, aby zacząć od nowa.

W przykładach używamy hasła **`Lab08!2026` wyłącznie do lokalnych ćwiczeń**.
Nie jest to hasło do szkolnych usług.

Jeśli phpMyAdmin pokazuje formularz logowania, użyj go w osobnym oknie prywatnym.
Gdy automatycznie loguje administratora, w panelu XAMPP wybierz **Shell** i po utworzeniu konta wpisz:

```text
mysql --host=localhost --user=czyta08_lab --password --default-character-set=utf8mb4
```

- `mysql` uruchamia klienta dostarczonego z XAMPP.
- `--host=localhost` wskazuje lokalny serwer.
- `--user=czyta08_lab` wybiera konto.
- `--password` powoduje pytanie o hasło, które wpisujesz dopiero wtedy.
- `--default-character-set=utf8mb4` ustawia zapis znaków w połączeniu.

Jeżeli XAMPP używa innego portu niż domyślny `3306`, dopisz `--port=NUMER`, zastępując `NUMER` portem z panelu XAMPP.
Przy kolejnych kontach zmieniaj wartość po `--user=`.
Polecenie `exit` zamyka klienta i pozwala uruchomić nowe połączenie.

W obu sposobach logowania konto możesz sprawdzić krótkim zapytaniem:

```sql
SELECT CURRENT_USER();
```

`CURRENT_USER()` pokazuje konto wybrane przez serwer do sprawdzania uprawnień.
Przed próbą porównaj wynik z podpisem nad kodem.
Nie wpisuj nazwy konta do tego zapytania.

Stosujemy pełne nazwy, np. `uczniowie_ZS5_lab.sale`, więc nie potrzebujesz polecenia przełączającego bazę.

## 1. CREATE USER - najpierw konto

Osoba przygotowująca wydruk potrzebuje własnego logowania.
Samo utworzenie konta nie daje jej jeszcze dostępu do danych.

**Administrator => SQL:**

```sql
CREATE USER 'czyta08_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```


| Fragment | Znaczenie |
| --- | --- |
| `CREATE USER` | Tworzy konto serwera. |
| `'czyta08_lab'` | Nazwa użytkownika. |
| `@'localhost'` | To konto służy do połączeń lokalnych. |
| `IDENTIFIED BY` | Ustawia hasło podane w apostrofach. |

Administrator widzi powodzenie polecenia, a konto może rozpocząć połączenie lokalne z podanym hasłem.
Typowy błąd to uznanie, że konto automatycznie otrzymało prawa do tabel.

### Co oznacza host po znaku @?

Host opisuje **komputer klienta, z którego przychodzi połączenie**.
Nie jest adresem witryny ani nazwą bazy.

| Zapis konta | Skąd dopuszcza połączenie? |
| --- | --- |
| `'czyta08_lab'@'localhost'` | Z lokalnego komputera. |
| `'czyta08_lab'@'%'` | Z dowolnego hosta pasującego do tego konta, jeśli samo połączenie sieciowe jest możliwe. |
| `'czyta08_lab'@'%.szkola.example'` | Z hosta, którego rozpoznana nazwa pasuje do tego wzorca domeny. |

`%` zastępuje dowolny ciąg znaków.
Do `%.szkola.example` pasują np. `pc01.szkola.example` i `sekretariat.szkola.example`.
Nie pasują `szkola.example` ani `pc01.inna.example`.
Kropka przed `szkola` jest częścią wzorca.

Poniższe dwa konta są **przykładami do analizy składni**, a nie dodatkowymi krokami lokalnego laboratorium:

```sql
CREATE USER 'czyta08_lab'@'%' IDENTIFIED BY 'Lab08!2026';
CREATE USER 'czyta08_lab'@'%.szkola.example' IDENTIFIED BY 'Lab08!2026';
```

To trzy różne konta mimo wspólnej nazwy przed `@`.
Nie zakładaj, że logowanie połączy wszystkie ich uprawnienia.
Serwer dopasowuje konto do klienta, dlatego sprawdzamy `CURRENT_USER()`.

Wzorzec domeny wymaga poprawnego rozpoznawania nazw hostów przez serwer.
Ta lekcja nie wymaga konfiguracji DNS ani dostępu z Internetu.
Wszystkie wykonywane próby korzystają z `localhost`.

**Twoja notatka:** zapisz, dlaczego samo poprawne hasło może nie wystarczyć do dopasowania konta.

## 2. USAGE - konto jest, praw do danych jeszcze nie ma

Przed przyznaniem praw sprawdź, co ma nowe konto `czyta08_lab`.

**Administrator => SQL:**

```sql
SHOW GRANTS FOR 'czyta08_lab'@'localhost';
```


`SHOW GRANTS FOR` pokazuje nadane prawa wskazanego konta.
W wyniku znajdź `GRANT USAGE ON *.*`.
W zależności od wersji serwera wynik może zawierać także informacje o uwierzytelnianiu.
Nie przepisuj ich do publicznych notatek.

**`USAGE` nie przyznaje prawa do odczytu ani zmiany danych.**
Nie jest poleceniem wyboru bazy i nie odbiera wcześniejszych praw.
Typowy błąd to odczytanie słowa „usage” jako zgody na korzystanie ze wszystkich tabel.

Zaloguj się jako `czyta08_lab`, sprawdź `CURRENT_USER()` i spróbuj:

**Konto `czyta08_lab@localhost` => SQL:**

```sql
SELECT imie FROM uczniowie_ZS5_lab.uczniowie;
```


Oczekujesz odmowy dostępu, a nie listy imion.
Udane logowanie i odmowa odczytu mogą wystąpić jednocześnie.

## 3. GRANT - wskaż prawo, obiekt i konto

Chcemy udostępnić listę uczniów, bez możliwości jej poprawiania.

```text
GRANT jakie_prawa ON jaki_obiekt TO jakie_konto;
```

**Administrator => SQL:**

```sql
GRANT SELECT ON uczniowie_ZS5_lab.uczniowie TO 'czyta08_lab'@'localhost';
```


- `SELECT` to prawo odczytu.
- `ON uczniowie_ZS5_lab.uczniowie` wskazuje jedną tabelę jednej bazy.
- `TO 'czyta08_lab'@'localhost'` wskazuje pełną nazwę istniejącego konta.

| Zakres po `ON` | Co obejmuje? |
| --- | --- |
| `*.*` | Poziom całego serwera. |
| `nazwa_bazy.*` | Poziom wskazanej bazy. |
| `nazwa_bazy.nazwa_tabeli` | Jedną tabelę. |
| Konkretna tabela oraz lista po nazwie prawa | Wybrane kolumny tej tabeli. |

Nazwy w tej tabelce objaśniają składnię, nie są poleceniami do wklejenia.
W praktycznych próbach wybieramy dokładnie nazwane tabele.
Konto obsługujące jedną tabelę nie potrzebuje praw do całego serwera.

Można nadać kilka praw jednocześnie, oddzielając je przecinkiem.
Przykład poznasz przy dopisywaniu sal.
Nie dodajemy wszystkich praw ani możliwości przekazywania ich innym kontom.
Administrator nadający prawa musi sam mieć odpowiednie prawa i możliwość ich nadawania.

Sprawdź efekt wcześniejszym `SHOW GRANTS FOR 'czyta08_lab'@'localhost';`.
Teraz wynik ma zawierać również `SELECT` do tabeli `uczniowie`.
Typowy błąd to pomylenie kropki w `baza.tabela` ze znakiem `@` w nazwie konta.

## 4. SELECT - odczyt listy

Osoba przygotowująca wydruk ma odczytać imiona i nazwiska.
Prawo zostało nadane w poprzednim kroku.
Po zmianie praw rozpocznij nowe połączenie konta ćwiczeniowego.

**Konto `czyta08_lab@localhost` => SQL:**

```sql
SELECT imie, nazwisko FROM uczniowie_ZS5_lab.uczniowie;
```


`SELECT imie, nazwisko` wybiera dwie kolumny, a `FROM` wskazuje tabelę.
Oczekujesz listy fikcyjnych osób, np. Łukasza Lisa.
Liczba wierszy zależy od stanu twojej kopii po wcześniejszych ćwiczeniach.

Czy odczyt uczniów pozwala też odczytać plan?
Najpierw przewidź wynik:

**Konto `czyta08_lab@localhost` => SQL:**

```sql
SELECT id_zajec FROM uczniowie_ZS5_lab.zajecia;
```


Oczekujesz odmowy, bo prawa dotyczą innej tabeli.
Typowy błąd to uznanie `GRANT SELECT` na jednej tabeli za dostęp do całej bazy.

## 5. INSERT - dopisanie sali

Szkoła uruchamia fikcyjną salę `A08`.
Konto do dopisywania ma ją dodać i sprawdzić zapis.

**Administrator => SQL:**

```sql
CREATE USER 'wpis08_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```

**Administrator => SQL:**

```sql
GRANT SELECT, INSERT ON uczniowie_ZS5_lab.sale TO 'wpis08_lab'@'localhost';
```


`SELECT, INSERT` to dwa prawa do tej samej tabeli.
`INSERT` pozwala dopisać wiersz, a `SELECT` pozwoli zobaczyć wynik.

**Konto `wpis08_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = 'A08';
```


Jeśli wynik jest pusty, dodaj salę:

**Konto `wpis08_lab@localhost` => SQL:**

```sql
INSERT INTO uczniowie_ZS5_lab.sale (numer_sali) VALUES ('A08');
```


`INSERT INTO` wskazuje tabelę, nawias podaje kolumnę, a `VALUES` jej nową wartość.
Ponów wcześniejszy odczyt.
Zobaczysz jedną `A08`, której `id_sali` nadała baza.

Typowy błąd to powtórzenie udanego `INSERT`.
Odmowa powtórzenia numeru sali wynika z reguły danych, nie z utraty prawa `INSERT`.

## 6. UPDATE - poprawienie istniejącego planu

Planista ma poprawić godzinę jednego spotkania, bez dopisywania następnego.

**Administrator => SQL:**

```sql
CREATE USER 'plan08_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```

**Administrator => SQL:**

```sql
GRANT SELECT, UPDATE ON uczniowie_ZS5_lab.zajecia TO 'plan08_lab'@'localhost';
```

**Konto `plan08_lab@localhost` => SQL:**

```sql
SELECT id_zajec, data_zajec, godzina_rozpoczecia FROM uczniowie_ZS5_lab.zajecia;
```


Wybierz jeden istniejący wiersz i zapisz jego identyfikator oraz dotychczasową godzinę.
**W kolejnych przykładach `40` oznacza wyłącznie przykładowy identyfikator.**
**Zastępuj `40` wynikiem z własnej bazy we wszystkich próbach na zajęciach, także w zadaniu 25.**
Jeżeli odczyt jest pusty, sprawdź przygotowanie laboratorium, zamiast zgadywać identyfikator.

**Konto `plan08_lab@localhost` => SQL:**

```sql
UPDATE uczniowie_ZS5_lab.zajecia SET godzina_rozpoczecia = '08:15:00' WHERE id_zajec = 40;
```


`SET` wskazuje nową wartość, a `WHERE` ogranicza zmianę do wybranego wiersza.
Prawo `UPDATE` nie dopisuje wiersza i nie zastępuje `INSERT`.

**Konto `plan08_lab@localhost` => SQL:**

```sql
SELECT id_zajec, godzina_rozpoczecia FROM uczniowie_ZS5_lab.zajecia WHERE id_zajec = 40;
```


Oczekujesz wybranego spotkania z godziną `08:15:00`.
Jeżeli ta godzina była już zapisana, brak zmiany wartości nie oznacza odmowy prawa.
Typowy błąd to pominięcie `WHERE`, które zmieniłoby wszystkie spotkania.

## 7. DELETE - usunięcie roboczego wpisu sali

Próbna sala `A08` nie będzie używana.
Nie przypisuj do niej żadnych zajęć.
Usuwamy tylko ten wiersz, zachowując tabelę `sale`.

**Administrator => SQL:**

```sql
CREATE USER 'porzadek08_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```

**Administrator => SQL:**

```sql
GRANT SELECT, DELETE ON uczniowie_ZS5_lab.sale TO 'porzadek08_lab'@'localhost';
```

**Konto `porzadek08_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = 'A08';
```


Gdy odczyt pokazuje dokładnie próbną salę z tej lekcji, wykonaj:

**Konto `porzadek08_lab@localhost` => SQL:**

```sql
DELETE FROM uczniowie_ZS5_lab.sale WHERE numer_sali = 'A08';
```


`DELETE FROM` usuwa wiersze z tabeli, a `WHERE` wskazuje próbny wpis.
Ponowny odczyt `A08` ma być pusty, a inne sale mają pozostać.
Typowy błąd to pomylenie usunięcia wiersza z usunięciem całej tabeli.

## 8. CREATE - utworzenie pomocniczej tabeli

Do prób struktury potrzebujemy pustej tabeli na robocze oznaczenia sal.
Użyjemy wyłącznie `robocza08`, bez zmieniania szkolnych tabel.

**Administrator => SQL:**

```sql
CREATE USER 'struktura08_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```

**Administrator => SQL:**

```sql
GRANT CREATE ON uczniowie_ZS5_lab.robocza08 TO 'struktura08_lab'@'localhost';
```


Prawo `CREATE` nadajemy do tej konkretnej nazwy tabeli, zanim tabela powstanie.
Nie jest to prawo `CREATE USER` do zakładania kont.

**Konto `struktura08_lab@localhost` => SQL:**

```sql
CREATE TABLE uczniowie_ZS5_lab.robocza08 (numer_sali VARCHAR(10));
```


`CREATE TABLE` tworzy obiekt, a nawias zawiera jego prostą definicję.
W phpMyAdmin jako administrator odśwież strukturę laboratorium.
Zobaczysz nową pustą tabelę z jedną kolumną `numer_sali`.
Typowy błąd to myślenie, że samo utworzenie konta zezwala na tworzenie tabel.

## 9. ALTER - zmiana struktury pomocniczej tabeli

W roboczym zestawieniu chcemy dopisać liczbowy identyfikator sali.
Tabela `robocza08` musi już istnieć po poprzednim kroku.

**Administrator => SQL:**

```sql
GRANT ALTER ON uczniowie_ZS5_lab.robocza08 TO 'struktura08_lab'@'localhost';
```

**Konto `struktura08_lab@localhost` => SQL:**

```sql
ALTER TABLE uczniowie_ZS5_lab.robocza08 ADD COLUMN id_sali INT;
```


`ALTER TABLE` wskazuje istniejącą tabelę, a `ADD COLUMN` dodaje kolumnę.
W **robocza08 => Struktura** administrator zobaczy teraz `numer_sali` oraz `id_sali`.
To zwykła kolumna robocza, nie nowy klucz obcy.
Typowy błąd to użycie `UPDATE` do dodania kolumny: `UPDATE` zmienia dane, a nie strukturę.

## 10. DROP - usunięcie pomocniczej tabeli

Robocze zestawienie nie jest już potrzebne.
Usuwamy wyłącznie `robocza08` utworzoną w tej lekcji.

**Administrator => SQL:**

```sql
GRANT DROP ON uczniowie_ZS5_lab.robocza08 TO 'struktura08_lab'@'localhost';
```

**Konto `struktura08_lab@localhost` => SQL:**

```sql
DROP TABLE uczniowie_ZS5_lab.robocza08;
```


`DROP TABLE` usuwa tabelę razem z jej ewentualnymi wierszami.
Po odświeżeniu struktury laboratorium tabela robocza ma zniknąć, a pięć szkolnych tabel pozostać.
Typowy błąd to użycie `DROP` tam, gdzie chcemy usunąć tylko jeden próbny wiersz przez `DELETE ... WHERE ...`.

| Potrzeba | Działanie |
| --- | --- |
| Dopisać wiersz | `INSERT` |
| Zmienić wartość w istniejącym wierszu | `UPDATE` |
| Usunąć wybrane wiersze | `DELETE` z warunkiem |
| Utworzyć tabelę | `CREATE TABLE` |
| Zmienić jej strukturę | `ALTER TABLE` |
| Usunąć tabelę | `DROP TABLE` |

**Twoja notatka:** zapisz własny przykład różnicy między `DELETE` a `DROP` oraz między `UPDATE` a `ALTER`.

## 11. SHOW DATABASES - zobaczyć nazwę to nie odczytać dane

Osoba sprawdzająca nazwy baz nie musi odczytywać uczniów.
Najpierw porównaj swoje przewidywanie z wynikiem nowego konta.

**Administrator => SQL:**

```sql
CREATE USER 'widzi08_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```

**Konto `widzi08_lab@localhost` => SQL:**

```sql
SHOW DATABASES;
```


Polecenie pokazuje listę baz widocznych dla tego konta.
Bez globalnego prawa `SHOW DATABASES` widoczność zależy od posiadanych praw; mogą też być widoczne bazy systemowe.
Nie porównuj całej listy z komputerem sąsiada.

**Administrator => SQL:**

```sql
GRANT SHOW DATABASES ON *.* TO 'widzi08_lab'@'localhost';
```


To uprawnienie jest globalne, dlatego używamy `*.*`.
Po jego nadaniu zamknij stare połączenie i zaloguj się ponownie jako `widzi08_lab`.
Ponów `SHOW DATABASES;` i znajdź nazwę `uczniowie_ZS5_lab`.
Na Windows nazwa może być wyświetlona małymi literami.

**Konto `widzi08_lab@localhost` => SQL:**

```sql
SELECT imie FROM uczniowie_ZS5_lab.uczniowie;
```


Odczyt uczniów ma zostać odrzucony mimo widoczności bazy.
Typowy błąd to uznanie listy nazw za dostęp do ich zawartości.

## 12. Prawo do kolumn - tylko to, co potrzebne

### Wydruk imion i nazwisk

Osoba drukująca listę potrzebuje dwóch kolumn, bez identyfikatorów i wskazania klasy.
Tworzymy świeże konto, bez szerszych praw do tabeli lub bazy.

**Administrator => SQL:**

```sql
CREATE USER 'wydruk08_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```

**Administrator => SQL:**

```sql
GRANT SELECT (imie, nazwisko) ON uczniowie_ZS5_lab.uczniowie TO 'wydruk08_lab'@'localhost';
```

**Konto `wydruk08_lab@localhost` => SQL:**

```sql
SELECT imie, nazwisko FROM uczniowie_ZS5_lab.uczniowie;
```


Lista po `SELECT` w poleceniu `GRANT` wyznacza dostępne kolumny wskazanej tabeli.
Sprawdź teraz:

**Konto `wydruk08_lab@localhost` => SQL:**

```sql
SELECT * FROM uczniowie_ZS5_lab.uczniowie;
```


Oczekujesz odmowy, bo gwiazdka obejmuje również kolumny bez prawa odczytu.
Nie można też użyć niedostępnej kolumny do filtrowania lub sortowania.

### Tylko godzina rozpoczęcia

Drugie konto ma odnaleźć spotkanie po identyfikatorze i poprawić tylko jego godzinę.

**Administrator => SQL:**

```sql
CREATE USER 'godzina08_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```

**Administrator => SQL:**

```sql
GRANT SELECT (id_zajec, godzina_rozpoczecia), UPDATE (godzina_rozpoczecia)
ON uczniowie_ZS5_lab.zajecia
TO 'godzina08_lab'@'localhost';
```

**Konto `godzina08_lab@localhost` => SQL:**

```sql
SELECT id_zajec, godzina_rozpoczecia FROM uczniowie_ZS5_lab.zajecia;
```


Zastąp przykładowe `40` rzeczywistym identyfikatorem wybranego spotkania.

**Konto `godzina08_lab@localhost` => SQL:**

```sql
UPDATE uczniowie_ZS5_lab.zajecia SET godzina_rozpoczecia = '08:20:00' WHERE id_zajec = 40;
```


Ponów odczyt i sprawdź `08:20:00` przy tym spotkaniu.
`UPDATE (godzina_rozpoczecia)` zezwala na zmianę godziny, a `SELECT (id_zajec, godzina_rozpoczecia)` na jej odczyt i użycie identyfikatora w warunku.

**Konto `godzina08_lab@localhost` => SQL:**

```sql
UPDATE uczniowie_ZS5_lab.zajecia SET data_zajec = '2026-12-10' WHERE id_zajec = 40;
```


Zmiana daty ma zostać odrzucona.
Konto nie dostało także prawa zmiany klasy ani sali.
Pozostałe wartości administrator może sprawdzić w **zajecia => Przeglądaj**.

Typowy błąd to wcześniejsze nadanie prawa do całej tabeli, a potem próba jego ograniczenia węższym `GRANT`.
**Węższy `GRANT` nie odbiera szerszego prawa.**
Dlatego korzystamy z nowego konta.
Nie stosujemy praw do kolumn dla `DELETE`, `ALTER` i `DROP`.

### Czy USAGE odbierze wcześniej nadany SELECT?

Wróć do konta `czyta08_lab`, które nadal ma prawo odczytu uczniów.
Przed próbą przewidź, czy kolejny zapis je zablokuje.

**Administrator => SQL:**

```sql
GRANT USAGE ON *.* TO 'czyta08_lab'@'localhost';
```

**Konto `czyta08_lab@localhost` => SQL:**

```sql
SELECT imie FROM uczniowie_ZS5_lab.uczniowie;
```


Odczyt nadal działa.
`USAGE` nie usuwa przyznanego wcześniej `SELECT`.
Porównaj ten stan z odmową na początku lekcji.

## Gdy próba nie daje oczekiwanego wyniku

<details markdown="1" class="lesson-hint">
<summary>Sprawdź konto, prawo i dane</summary>

- `Access denied` przy logowaniu => sprawdź nazwę, hasło, host i port.
- Odmowa polecenia lub kolumny => sprawdź `CURRENT_USER()` oraz prawa tego konta.
- Nieoczekiwana zgoda => sprawdź, czy konto nie otrzymało wcześniej szerszego prawa.
- Sukces bez zmiany wierszy => sprawdź, czy `WHERE` znajduje wiersz i czy nowa wartość różni się od starej.
- Powtórzenie sali albo brak wymaganej wartości => sprawdź dane i znane reguły tabeli.
- Brak tabeli => porównaj nazwę oraz kolejność kroków.

Administrator może odczytać prawa poleceniem `SHOW GRANTS FOR 'czyta08_lab'@'localhost';`, podstawiając sprawdzaną nazwę.
Po zmianie praw rozpocznij nowe połączenie konta ćwiczeniowego.
Oczekiwana odmowa jest wynikiem doświadczenia, a nie powodem do nadania wszystkich praw.

</details>


## Zestaw 26 zadań - podejmij decyzję, potem sprawdź

Każde zadanie ma własne konto i jest niezależne od pozostałych, o ile jego opis nie podaje inaczej.
Nazwy kont `z08_..._lab` są inne niż w omówionych przykładach.
Zacznij od świeżej nazwy podanej w zadaniu; jeśli już istnieje, sprawdź wcześniejsze wykonanie zamiast ją nadpisywać.
Konto z innego zadania nie zastępuje konta z bieżącego zadania.
Tabele i konta z przygotowania tworzy administrator.
Hasło ćwiczeniowe pozostaje `Lab08!2026`.
Gdy zadanie wymaga przygotowania, znajdziesz pełny kod w rozwiązaniu.
Wykonaj tylko kroki przygotowania jako administrator, a próby jako wskazane konto.
W zadaniach do przewidywania najpierw zapisz decyzję i jej powód.
Warianty hostów sieciowych analizuj bez prób połączenia z Internetu.

### Zadanie 1 - Nowe stanowisko do wydruków

Przybyło lokalne stanowisko do przygotowania szkolnej listy.
Na razie potrzebne jest tylko logowanie, bez dostępu do danych.

**Co zrobić:** Utwórz `z08_01_lab@localhost` z hasłem ćwiczeniowym.
Sprawdź, czy nowe połączenie pokazuje to konto i czy odczyt uczniów zostaje odrzucony.

**Stan początkowy i miejsce pracy:** Administrator tworzy nowe konto.
Próba odczytu odbywa się w nowej sesji tego konta, na tabeli `uczniowie` laboratorium.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 1</summary>

Oddziel utworzenie konta od przyznania mu praw.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 1</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_01_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Konto `z08_01_lab@localhost` => SQL:**

```sql
SELECT CURRENT_USER();
```
**Konto `z08_01_lab@localhost` => SQL:**

```sql
SELECT imie FROM uczniowie_ZS5_lab.uczniowie;
```
Poprawne logowanie ma się udać.
Odczyt ma zostać odrzucony, ponieważ nie wykonano żadnego nadania praw do danych.

</details>


### Zadanie 2 - Ten sam login w kilku pracowniach

Rozważamy konto używane z różnych komputerów szkoły.
Na kartce porównujesz jego zapis z kontem przeznaczonym tylko do lokalnej pracy.

**Co zrobić:** Zapisz utworzenie `z08_02_lab` z hostem `%`.
Czy utworzenie `z08_02_lab@localhost` oznaczałoby to samo konto?
Uzasadnij odpowiedź i podaj, czego sam taki zapis nie gwarantuje.

**Stan początkowy i miejsce pracy:** To analiza składni wykonywanej przez administratora.
Nie uruchamiaj połączenia zdalnego ani nie zmieniaj ustawień sieci.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 2</summary>

Sprawdź obie części pełnej nazwy konta.
Host nie nadaje jeszcze praw do tabel.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 2</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_02_lab'@'%' IDENTIFIED BY 'Lab08!2026';
```
`%` dopuszcza dopasowanie różnych hostów.
`z08_02_lab@localhost` byłoby innym kontem.
Ten zapis nie zapewnia dostępności serwera w sieci ani prawa do tabel.
Nie trzeba tworzyć drugiego konta, aby uzasadnić tę różnicę.

</details>


### Zadanie 3 - Z którego komputera przychodzi połączenie?

Nowe konto ma pasować do komputerów, których rozpoznane nazwy kończą się na `.szkola.example`.

**Co zrobić:** Zapisz `CREATE USER` dla `z08_03_lab` z takim wzorcem hosta.
Oceń nazwy `pc12.szkola.example`, `szkola.example` oraz `pc12.szkola.example.inna.example`.

**Stan początkowy i miejsce pracy:** Przykładowa domena służy wyłącznie do analizy.
Załóż poprawne rozpoznanie wymienionych nazw przez serwer.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 3</summary>

Wzorzec musi pasować do całej nazwy.
Zwróć uwagę na kropkę przed `szkola` oraz koniec napisu.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 3</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_03_lab'@'%.szkola.example' IDENTIFIED BY 'Lab08!2026';
```
Pasuje tylko `pc12.szkola.example`.
W `szkola.example` brakuje wymaganej części zakończonej kropką przed `szkola`.
Trzecia nazwa ma inne zakończenie, więc nie pasuje.
Nie jest to adres witryny ani wybór bazy danych.

</details>


### Zadanie 4 - Dopisz salę i zobacz wynik

Konto ma obsługiwać wyłącznie dopisywanie sal.
Po dopisaniu musi również sprawdzić, co znajduje się w tabeli.

**Co zrobić:** Utwórz `z08_04_lab@localhost`.
Nadaj jednym `GRANT` dwa potrzebne prawa do `sale`, bez prawa zmiany lub usuwania.
Sprawdź nadanie i odczyt sal.

**Stan początkowy i miejsce pracy:** Konto jest nowe, a tabela `sale` już istnieje w laboratorium.
Administrator nadaje prawa, konto ćwiczeniowe wykonuje odczyt.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 4</summary>

Dopisanie i zobaczenie wyniku to dwa różne działania.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 4</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_04_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT, INSERT ON uczniowie_ZS5_lab.sale TO 'z08_04_lab'@'localhost';
```
**Administrator => SQL:**

```sql
SHOW GRANTS FOR 'z08_04_lab'@'localhost';
```
**Konto `z08_04_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale;
```
Potrzebne są `INSERT` i `SELECT`.
Wynik `SHOW GRANTS` ma wskazywać tylko te prawa do `sale`, a odczyt ma się udać.
`UPDATE` i `DELETE` nie są potrzebne do opisanej pracy.

</details>


### Zadanie 5 - Brakujący dostęp do listy

Osoba zna już listę sal, ale ma przygotować także wydruk uczniów.
Wynik sprawdzenia pokazuje tylko `SELECT` do `sale`.

**Co zrobić:** Dla nowego `z08_05_lab@localhost` odtwórz opisany stan, a następnie dopisz brakujące prawo do `uczniowie`.
Nie przyznawaj praw do całej bazy.
Sprawdź odczyt imion i nazwisk.

**Stan początkowy i miejsce pracy:** Administrator tworzy konto z `SELECT` do `sale`.
Dane uczniów są w tabeli `uczniowie` tej samej kopii laboratoryjnej.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 5</summary>

Dostęp do jednej tabeli nie otwiera drugiej.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 5</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_05_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT ON uczniowie_ZS5_lab.sale TO 'z08_05_lab'@'localhost';
```
Brakujący krok administratora:

**Administrator => SQL:**

```sql
GRANT SELECT ON uczniowie_ZS5_lab.uczniowie TO 'z08_05_lab'@'localhost';
```
**Konto `z08_05_lab@localhost` => SQL:**

```sql
SELECT imie, nazwisko FROM uczniowie_ZS5_lab.uczniowie;
```
Wydruk wymaga odczytu uczniów, a nie zmiany ich danych.
Wystarczy dodatkowe prawo `SELECT` do wskazanej tabeli.

</details>


### Zadanie 6 - Lista nazw przedmiotów

Osoba przygotowująca plan chce sprawdzić, jak dokładnie zapisano nazwy przedmiotów.
Nie będzie ich poprawiać.

**Co zrobić:** Przygotuj `z08_06_lab@localhost` z prawem odczytu `przedmioty`.
Napisz zapytanie zwracające identyfikator i nazwę przedmiotu.
Sprawdź, czy na liście są Bazy danych.

**Stan początkowy i miejsce pracy:** Tabela `przedmioty` zawiera dane szkolne.
Administrator tworzy konto i nadaje prawo, a konto wykonuje zapytanie.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 6</summary>

Użyj istniejących kolumn `id_przedmiotu` i `nazwa`.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 6</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_06_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT ON uczniowie_ZS5_lab.przedmioty TO 'z08_06_lab'@'localhost';
```
**Konto `z08_06_lab@localhost` => SQL:**

```sql
SELECT id_przedmiotu, nazwa FROM uczniowie_ZS5_lab.przedmioty;
```
Odczyt ma się udać.
Nie nadajemy prawa zmiany nazw.

</details>


### Zadanie 7 - Jedna lista dostępna, druga zamknięta

Konto przeznaczone do przeglądania klas ma `SELECT` wyłącznie do `klasy`.
Ktoś próbuje odczytać z niego nazwiska uczniów.

**Co zrobić:** Przed wykonaniem przewidź wynik obu odczytów: `klasy.oznaczenie` oraz `uczniowie.nazwisko`.
Sprawdź odpowiedź jako `z08_07_lab@localhost` i wyjaśnij różnicę.
Nie dodawaj praw, aby oczekiwana odmowa zniknęła.

**Stan początkowy i miejsce pracy:** Administrator przygotowuje świeże konto z prawem tylko do `klasy`.
Obie szkolne tabele już istnieją.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 7</summary>

Liczy się tabela po `ON` w nadaniu prawa, a nie wspólna nazwa bazy.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 7</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_07_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT ON uczniowie_ZS5_lab.klasy TO 'z08_07_lab'@'localhost';
```
**Konto `z08_07_lab@localhost` => SQL:**

```sql
SELECT oznaczenie FROM uczniowie_ZS5_lab.klasy;
```
**Konto `z08_07_lab@localhost` => SQL:**

```sql
SELECT nazwisko FROM uczniowie_ZS5_lab.uczniowie;
```
Pierwszy odczyt działa, drugi zostaje odrzucony.
Prawa do klas nie obejmują automatycznie uczniów.

</details>


### Zadanie 8 - Fikcyjna sala do prób

Do lokalnego ćwiczenia potrzebujesz dodatkowej sali `Z08A`.
Nie przypisujesz jej do planu.

**Co zrobić:** Przygotuj `z08_08_lab@localhost` z prawami do dopisania i sprawdzenia sal.
Jeśli `Z08A` nie istnieje, dopisz ją bez podawania identyfikatora.
Sprawdź, czy pojawił się dokładnie jeden nowy wpis.

**Stan początkowy i miejsce pracy:** Administrator potwierdza w `sale`, że nie ma `Z08A`, i tworzy świeże konto.
Wpis oraz kontrolę wykonuje konto ćwiczeniowe.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 8</summary>

`id_sali` nadaje baza.
Jawnie wskaż kolumnę z etykietą sali.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 8</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_08_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT, INSERT ON uczniowie_ZS5_lab.sale TO 'z08_08_lab'@'localhost';
```
**Konto `z08_08_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = 'Z08A';
```
**Konto `z08_08_lab@localhost` => SQL:**

```sql
INSERT INTO uczniowie_ZS5_lab.sale (numer_sali) VALUES ('Z08A');
```
**Konto `z08_08_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = 'Z08A';
```
Nowy wiersz ma własne `id_sali`.
Przy powtórce pomiń `INSERT`, jeśli sala już istnieje.

</details>


### Zadanie 9 - Czy udany zapis daje odczyt?

Konto przyjmujące propozycje przedmiotów dostało tylko prawo dopisywania.
Po zapisaniu propozycji próbuje wyświetlić tabelę.

**Co zrobić:** Jako `z08_09_lab@localhost` dodaj fikcyjny przedmiot `Koło robotyki Z08`, a potem spróbuj odczytać `przedmioty`.
Przewidź, czy oba polecenia się udadzą.
Nie dodawaj dodatkowego prawa po próbie.

**Stan początkowy i miejsce pracy:** Administrator sprawdza brak tej nazwy i tworzy konto z samym `INSERT` do `przedmioty`.
Administrator potwierdza zapis w phpMyAdmin.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 9</summary>

Prawo zapisu i prawo odczytu nie są tym samym.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 9</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_09_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT INSERT ON uczniowie_ZS5_lab.przedmioty TO 'z08_09_lab'@'localhost';
```
**Konto `z08_09_lab@localhost` => SQL:**

```sql
INSERT INTO uczniowie_ZS5_lab.przedmioty (nazwa) VALUES ('Koło robotyki Z08');
```
**Konto `z08_09_lab@localhost` => SQL:**

```sql
SELECT nazwa FROM uczniowie_ZS5_lab.przedmioty;
```
Dopisanie działa, a odczyt jest odrzucony.
Administrator zobaczy nowy wiersz w **przedmioty => Przeglądaj**.
Odmowa odczytu nie cofa wcześniejszego udanego zapisu.

</details>


### Zadanie 10 - Popraw etykietę bez nowego wiersza

Próbną salę `Z10A` zapisano pod niewłaściwą etykietą.
Ma nazywać się `Z10B`, zachowując swój identyfikator.

**Co zrobić:** Przygotuj `z08_10_lab@localhost` do odczytu i poprawiania sal.
Zmień wyłącznie `Z10A` na `Z10B`.
Porównaj identyfikator przed zmianą i po niej.

**Stan początkowy i miejsce pracy:** Administrator tworzy tylko próbny wpis `Z10A`; `Z10B` ma nie istnieć.
Żadne zajęcia nie korzystają z tej sali.
Konto ćwiczeniowe wykonuje odczyty i poprawkę.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 10</summary>

To zmiana istniejącego wiersza.
Warunek ma wskazać unikalną etykietę sali.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 10</summary>

**Administrator => SQL:**

```sql
INSERT INTO uczniowie_ZS5_lab.sale (numer_sali) VALUES ('Z10A');
```
**Administrator => SQL:**

```sql
CREATE USER 'z08_10_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT, UPDATE ON uczniowie_ZS5_lab.sale TO 'z08_10_lab'@'localhost';
```
**Konto `z08_10_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = 'Z10A';
```
**Konto `z08_10_lab@localhost` => SQL:**

```sql
UPDATE uczniowie_ZS5_lab.sale SET numer_sali = 'Z10B' WHERE numer_sali = 'Z10A';
```
**Konto `z08_10_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = 'Z10B';
```
Identyfikator pozostaje ten sam.
Nie używamy `INSERT`, bo nie tworzymy kolejnej sali.

</details>


### Zadanie 11 - Sukces, ale nic się nie zmieniło

Konto ma `SELECT` i `UPDATE` do sal.
Próba poprawki nie zgłasza odmowy, lecz zmienia zero wierszy.
Istnieje próbna sala `Z11A`, a warunek szuka nieistniejącej `Z11X`.

**Co zrobić:** Wyjaśnij, czy wynik oznacza brak uprawnienia.
Jako `z08_11_lab@localhost` sprawdź stan i popraw etykietę `Z11A` na `Z11B` właściwym warunkiem.

**Stan początkowy i miejsce pracy:** Administrator przygotowuje `Z11A` i świeże konto z `SELECT, UPDATE` do `sale`.
Nie ma wpisów `Z11X` i `Z11B`.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 11</summary>

Oddziel zgodę na działanie od znalezienia wiersza przez `WHERE`.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 11</summary>

**Administrator => SQL:**

```sql
INSERT INTO uczniowie_ZS5_lab.sale (numer_sali) VALUES ('Z11A');
```
**Administrator => SQL:**

```sql
CREATE USER 'z08_11_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT, UPDATE ON uczniowie_ZS5_lab.sale TO 'z08_11_lab'@'localhost';
```
**Konto `z08_11_lab@localhost` => SQL:**

```sql
UPDATE uczniowie_ZS5_lab.sale SET numer_sali = 'Z11B' WHERE numer_sali = 'Z11X';
```
**Konto `z08_11_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = 'Z11A';
```
**Konto `z08_11_lab@localhost` => SQL:**

```sql
UPDATE uczniowie_ZS5_lab.sale SET numer_sali = 'Z11B' WHERE numer_sali = 'Z11A';
```
**Konto `z08_11_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = 'Z11B';
```
Pierwsze polecenie dostało zgodę, ale nie znalazło wiersza.
Nie trzeba nadawać kolejnych praw.
Trzeba poprawić warunek.

</details>


### Zadanie 12 - Usuń wyłącznie próbny wpis

Próbna sala `Z12` została dodana do ćwiczenia i nie będzie potrzebna.
Pozostałe sale mają zostać.

**Co zrobić:** Przygotuj `z08_12_lab@localhost` do odczytu i usunięcia wpisu.
Usuń tylko `Z12`, a następnie sprawdź brak tego wpisu i dalszą obecność innych sal.

**Stan początkowy i miejsce pracy:** Administrator dodaje nową `Z12`, do której nie są przypisane żadne zajęcia.
Tabela `sale` pozostaje szkolną tabelą laboratorium.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 12</summary>

Najpierw odczytaj ten sam warunek, którego użyjesz do usunięcia.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 12</summary>

**Administrator => SQL:**

```sql
INSERT INTO uczniowie_ZS5_lab.sale (numer_sali) VALUES ('Z12');
```
**Administrator => SQL:**

```sql
CREATE USER 'z08_12_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT, DELETE ON uczniowie_ZS5_lab.sale TO 'z08_12_lab'@'localhost';
```
**Konto `z08_12_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = 'Z12';
```
**Konto `z08_12_lab@localhost` => SQL:**

```sql
DELETE FROM uczniowie_ZS5_lab.sale WHERE numer_sali = 'Z12';
```
**Konto `z08_12_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = 'Z12';
```
**Konto `z08_12_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale;
```
Odczyt `Z12` jest pusty.
Inne sale nadal istnieją, podobnie jak sama tabela.

</details>


### Zadanie 13 - W planie sprzątania brakuje warunku

Po prezentacji trzeba usunąć dwa próbne wpisy: `Z13A` i `Z13B`.
W propozycji rozwiązania ktoś pominął `WHERE`, co usunęłoby wszystkie wiersze.

**Co zrobić:** Nie wykonuj propozycji bez warunku.
Napisz jedno bezpieczne usunięcie tylko dwóch wskazanych sal jako `z08_13_lab@localhost`.
Sprawdź, czy sala `205` pozostała.

**Stan początkowy i miejsce pracy:** Administrator tworzy oba nowe próbne wpisy, bez przypisywania do nich zajęć.
Konto ma tylko `SELECT, DELETE` do `sale`.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 13</summary>

Znane `IN` pozwala wymienić dwa dopuszczalne oznaczenia w warunku.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 13</summary>

**Administrator => SQL:**

```sql
INSERT INTO uczniowie_ZS5_lab.sale (numer_sali) VALUES ('Z13A'), ('Z13B');
```
**Administrator => SQL:**

```sql
CREATE USER 'z08_13_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT, DELETE ON uczniowie_ZS5_lab.sale TO 'z08_13_lab'@'localhost';
```
**Konto `z08_13_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali IN ('Z13A', 'Z13B');
```
**Konto `z08_13_lab@localhost` => SQL:**

```sql
DELETE FROM uczniowie_ZS5_lab.sale WHERE numer_sali IN ('Z13A', 'Z13B');
```
**Konto `z08_13_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali IN ('Z13A', 'Z13B');
```
**Konto `z08_13_lab@localhost` => SQL:**

```sql
SELECT id_sali, numer_sali FROM uczniowie_ZS5_lab.sale WHERE numer_sali = '205';
```
Pierwszy warunek znajduje dwa próbne wpisy.
Po usunięciu nie znajduje żadnego z nich, a `205` pozostaje.
Nie używamy `DROP`, bo tabela jest nadal potrzebna.

</details>


### Zadanie 14 - Pusta tabela do zestawienia

Do próby zestawienia sal potrzebna jest osobna pusta tabela.
Nie dodajemy nic do szkolnej tabeli `sale`.

**Co zrobić:** Utwórz `z08_14_lab@localhost` i nadaj prawo utworzenia wyłącznie `robocza08_z14`.
Jako to konto utwórz tabelę z `numer_sali VARCHAR(10)`.
Sprawdź jej obecność i kolumnę w phpMyAdmin.

**Stan początkowy i miejsce pracy:** Tabela `robocza08_z14` jeszcze nie istnieje w laboratorium.
Konto jest nowe, a sprawdzenie struktury wykonuje administrator.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 14</summary>

Konto i tabela to dwa różne obiekty.
Potrzebne prawo ma dotyczyć tworzonej tabeli.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 14</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_14_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT CREATE ON uczniowie_ZS5_lab.robocza08_z14 TO 'z08_14_lab'@'localhost';
```
**Konto `z08_14_lab@localhost` => SQL:**

```sql
CREATE TABLE uczniowie_ZS5_lab.robocza08_z14 (numer_sali VARCHAR(10));
```
W strukturze laboratorium pojawi się pusta `robocza08_z14` z jedną kolumną.
Nie nadajemy prawa do tworzenia dowolnych tabel.

</details>


### Zadanie 15 - Prawo dotyczy innej nazwy

Dostęp pozwala utworzyć tabelę `robocza08_z15a`.
Osoba przygotowująca drugi wariant próbuje jednak utworzyć `robocza08_z15b`.

**Co zrobić:** Przygotuj opisane prawa dla `z08_15_lab@localhost`.
Sprawdź odmowę utworzenia drugiej nazwy.
Dopisz najmniejsze brakujące prawo i ponów tylko tę próbę.

**Stan początkowy i miejsce pracy:** Obie nazwy tabel są wolne.
Administrator nadaje początkowo tylko `CREATE` do `robocza08_z15a`.
Próby wykonuje konto ćwiczeniowe.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 15</summary>

Porównaj nazwę po `ON` z nazwą po `CREATE TABLE`.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 15</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_15_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT CREATE ON uczniowie_ZS5_lab.robocza08_z15a TO 'z08_15_lab'@'localhost';
```
**Konto `z08_15_lab@localhost` => SQL:**

```sql
CREATE TABLE uczniowie_ZS5_lab.robocza08_z15b (numer_sali VARCHAR(10));
```
**Administrator => SQL:**

```sql
GRANT CREATE ON uczniowie_ZS5_lab.robocza08_z15b TO 'z08_15_lab'@'localhost';
```
**Konto `z08_15_lab@localhost` => SQL:**

```sql
CREATE TABLE uczniowie_ZS5_lab.robocza08_z15b (numer_sali VARCHAR(10));
```
Pierwsza próba jest odrzucona, a druga działa.
W phpMyAdmin zobaczysz `robocza08_z15b`.
Nie potrzeba praw do całej bazy ani prawa tworzenia kont.

</details>


### Zadanie 16 - Dopisz kolumnę do roboczego zestawienia

Robocza tabela ma już kolumnę `numer_sali`.
W doświadczeniu potrzebne jest także liczbowe wskazanie sali.

**Co zrobić:** Przygotuj `z08_16_lab@localhost` z prawem zmiany struktury `robocza08_z16`.
Dodaj `id_sali INT`.
Sprawdź w strukturze, czy poprzednia kolumna pozostała.

**Stan początkowy i miejsce pracy:** Administrator tworzy pustą pomocniczą tabelę `robocza08_z16` z `numer_sali VARCHAR(10)`.
Nie jest to szkolna tabela `sale`.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 16</summary>

Zmiana listy kolumn wymaga innego polecenia niż poprawienie wartości w wierszu.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 16</summary>

**Administrator => SQL:**

```sql
CREATE TABLE uczniowie_ZS5_lab.robocza08_z16 (numer_sali VARCHAR(10));
```
**Administrator => SQL:**

```sql
CREATE USER 'z08_16_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT ALTER ON uczniowie_ZS5_lab.robocza08_z16 TO 'z08_16_lab'@'localhost';
```
**Konto `z08_16_lab@localhost` => SQL:**

```sql
ALTER TABLE uczniowie_ZS5_lab.robocza08_z16 ADD COLUMN id_sali INT;
```
Administrator otwiera **robocza08_z16 => Struktura**.
Ma zobaczyć `numer_sali` i `id_sali`.
Nowa kolumna nie tworzy sama relacji.

</details>


### Zadanie 17 - Może poprawiać dane, ale nie strukturę

Konto otrzymało `UPDATE` do pustej tabeli roboczej.
Czy może dzięki temu dodać kolumnę?

**Co zrobić:** Jako `z08_17_lab@localhost` spróbuj dodać `id_sali INT` do `robocza08_z17`.
Po oczekiwanej odmowie wskaż brakujące prawo i sprawdź ponownie.

**Stan początkowy i miejsce pracy:** Administrator tworzy pustą `robocza08_z17` z `numer_sali VARCHAR(10)`.
Nowe konto ma początkowo tylko `UPDATE` do tej tabeli.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 17</summary>

Dopisanie kolumny nie jest zmianą wartości w istniejącym wierszu.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 17</summary>

**Administrator => SQL:**

```sql
CREATE TABLE uczniowie_ZS5_lab.robocza08_z17 (numer_sali VARCHAR(10));
```
**Administrator => SQL:**

```sql
CREATE USER 'z08_17_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT UPDATE ON uczniowie_ZS5_lab.robocza08_z17 TO 'z08_17_lab'@'localhost';
```
**Konto `z08_17_lab@localhost` => SQL:**

```sql
ALTER TABLE uczniowie_ZS5_lab.robocza08_z17 ADD COLUMN id_sali INT;
```
**Administrator => SQL:**

```sql
GRANT ALTER ON uczniowie_ZS5_lab.robocza08_z17 TO 'z08_17_lab'@'localhost';
```
**Konto `z08_17_lab@localhost` => SQL:**

```sql
ALTER TABLE uczniowie_ZS5_lab.robocza08_z17 ADD COLUMN id_sali INT;
```
Brakowało `ALTER`.
Po jego nadaniu administrator zobaczy nową kolumnę w strukturze.
Wcześniejsza odmowa nie dodała kolumny częściowo.

</details>


### Zadanie 18 - Zakończ próbę struktury

Pusta pomocnicza tabela po prezentacji nie będzie już potrzebna.
Chcemy usunąć samą tabelę, bez dotykania szkolnych danych.

**Co zrobić:** Przygotuj `z08_18_lab@localhost` z prawem usunięcia `robocza08_z18`.
Usuń ją i sprawdź, czy pięć podstawowych tabel pozostało.

**Stan początkowy i miejsce pracy:** Administrator tworzy wyłącznie pustą pomocniczą `robocza08_z18`.
Usunięcie wykonuje konto ćwiczeniowe.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 18</summary>

Po wykonaniu obiekt ma zniknąć z listy tabel, a nie tylko utracić wiersze.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 18</summary>

**Administrator => SQL:**

```sql
CREATE TABLE uczniowie_ZS5_lab.robocza08_z18 (numer_sali VARCHAR(10));
```
**Administrator => SQL:**

```sql
CREATE USER 'z08_18_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT DROP ON uczniowie_ZS5_lab.robocza08_z18 TO 'z08_18_lab'@'localhost';
```
**Konto `z08_18_lab@localhost` => SQL:**

```sql
DROP TABLE uczniowie_ZS5_lab.robocza08_z18;
```
Po odświeżeniu struktury laboratorium nie ma `robocza08_z18`.
`klasy`, `uczniowie`, `sale`, `przedmioty` i `zajecia` mają pozostać.
Nie wykonujemy usunięcia bazy.

</details>


### Zadanie 19 - Pusta tabela nadal istnieje

Po usunięciu próbnego wiersza pomocnicza tabela nadal jest widoczna.
Osoba kończąca doświadczenie chce usunąć również ten obiekt.

**Co zrobić:** Jako `z08_19_lab@localhost` usuń próbny wpis `Z19` z tabeli roboczej.
Następnie sprawdź, czy posiadane `DELETE` wystarczy do usunięcia tabeli.
Dodaj brakujące prawo i dokończ sprzątanie.

**Stan początkowy i miejsce pracy:** Administrator tworzy `robocza08_z19` z jednym wierszem `Z19`.
Konto ma początkowo `SELECT, DELETE` wyłącznie do tej tabeli.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 19</summary>

Usunięcie wiersza i usunięcie obiektu wymagają różnych praw.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 19</summary>

**Administrator => SQL:**

```sql
CREATE TABLE uczniowie_ZS5_lab.robocza08_z19 (numer_sali VARCHAR(10));
INSERT INTO uczniowie_ZS5_lab.robocza08_z19 (numer_sali) VALUES ('Z19');
```
**Administrator => SQL:**

```sql
CREATE USER 'z08_19_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT, DELETE ON uczniowie_ZS5_lab.robocza08_z19 TO 'z08_19_lab'@'localhost';
```
**Konto `z08_19_lab@localhost` => SQL:**

```sql
DELETE FROM uczniowie_ZS5_lab.robocza08_z19 WHERE numer_sali = 'Z19';
```
**Konto `z08_19_lab@localhost` => SQL:**

```sql
SELECT numer_sali FROM uczniowie_ZS5_lab.robocza08_z19;
```
**Konto `z08_19_lab@localhost` => SQL:**

```sql
DROP TABLE uczniowie_ZS5_lab.robocza08_z19;
```
**Administrator => SQL:**

```sql
GRANT DROP ON uczniowie_ZS5_lab.robocza08_z19 TO 'z08_19_lab'@'localhost';
```
**Konto `z08_19_lab@localhost` => SQL:**

```sql
DROP TABLE uczniowie_ZS5_lab.robocza08_z19;
```
Po `DELETE` odczyt jest pusty, ale tabela istnieje.
Pierwszy `DROP TABLE` jest odrzucony.
Po nadaniu `DROP` tabela znika, co administrator sprawdza na liście tabel.

</details>


### Zadanie 20 - Baza widoczna bez globalnej listy

Konto ma odczytywać sale jednej szkoły.
Nie potrzebuje listy wszystkich baz serwera.

**Co zrobić:** Dla `z08_20_lab@localhost` nadaj tylko `SELECT` do `sale`.
Wykonaj `SHOW DATABASES` i sprawdź, czy widzisz laboratorium.
Wyjaśnij, dlaczego nie trzeba od razu nadawać globalnego prawa o tej nazwie.

**Stan początkowy i miejsce pracy:** Nowe konto ma wyłącznie dostęp do wskazanej tabeli laboratorium.
Nie ma globalnego `SHOW DATABASES`.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 20</summary>

Widoczność bazy może wynikać z praw do jej tabel.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 20</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_20_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT ON uczniowie_ZS5_lab.sale TO 'z08_20_lab'@'localhost';
```
**Konto `z08_20_lab@localhost` => SQL:**

```sql
SHOW DATABASES;
```
Na liście znajdziesz laboratorium, ponieważ konto ma prawo do jego tabeli.
Mogą pojawić się też bazy systemowe.
Nie musi być widać wszystkich baz komputera.
Nie nadajemy dodatkowego prawa tylko po to, aby upodobnić listę do widoku administratora.

</details>


### Zadanie 21 - Nazwy są widoczne, zawartość nie

Konto kontrolujące nazwy baz ma globalne `SHOW DATABASES`.
Ktoś zakłada, że oznacza to również możliwość wydrukowania listy uczniów.

**Co zrobić:** Przygotuj `z08_21_lab@localhost` z samym globalnym prawem do listy baz.
W nowym połączeniu sprawdź listę, a potem spróbuj odczytać imiona.
Oceń założenie o dostępie do danych.

**Stan początkowy i miejsce pracy:** Administrator tworzy konto bez praw do szkolnych tabel.
Po nadaniu prawa globalnego potrzebne jest nowe połączenie.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 21</summary>

Porównaj odczyt nazw obiektów z odczytem wierszy tabeli.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 21</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_21_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SHOW DATABASES ON *.* TO 'z08_21_lab'@'localhost';
```
**Konto `z08_21_lab@localhost` => SQL:**

```sql
SHOW DATABASES;
```
**Konto `z08_21_lab@localhost` => SQL:**

```sql
SELECT imie FROM uczniowie_ZS5_lab.uczniowie;
```
Lista zawiera laboratorium, ale odczyt imion jest odrzucony.
Prawo do listy baz nie zawiera prawa `SELECT` do danych uczniów.

</details>


### Zadanie 22 - Co naprawdę dostało świeże konto?

Nowe konto może się zalogować.
Administrator odczytał jego prawa i widzi wpis z `USAGE ON *.*`.

**Co zrobić:** Sprawdź ten stan dla `z08_22_lab@localhost`.
Wyjaśnij znaczenie gwiazdek przy `USAGE` i przewidź odczyt `klasy`.
Potwierdź przewidywanie, bez dodawania praw.

**Stan początkowy i miejsce pracy:** Administrator tworzy nowe konto i nie nadaje mu dostępu do danych.
Odczyt tabeli wykonuje konto ćwiczeniowe.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 22</summary>

Najpierw odczytaj nazwę prawa, dopiero potem jego zakres.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 22</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_22_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
SHOW GRANTS FOR 'z08_22_lab'@'localhost';
```
**Konto `z08_22_lab@localhost` => SQL:**

```sql
SELECT oznaczenie FROM uczniowie_ZS5_lab.klasy;
```
`USAGE` nie nadaje rzeczywistych praw do danych, także przy `*.*`.
Odczyt klas jest odrzucony.
To nie jest zapis nadający wszystkie prawa.

</details>


### Zadanie 23 - Czy ten zapis zamknie dostęp?

Konto do listy przedmiotów ma `SELECT` do `przedmioty`.
Ktoś proponuje wykonać `GRANT USAGE`, aby zablokować wcześniejszy odczyt.

**Co zrobić:** Przygotuj opisany stan dla `z08_23_lab@localhost`.
Sprawdź odczyt przed takim nadaniem i po nim.
Wyjaśnij, czy propozycja osiągnęła cel.

**Stan początkowy i miejsce pracy:** Świeże konto otrzymuje `SELECT` tylko do `przedmioty`.
Obie próby odczytu wykonuje to samo konto, nie administrator.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 23</summary>

Nadanie prawa, które niczego nie dodaje, nie jest odebraniem wcześniejszego prawa.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 23</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_23_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT ON uczniowie_ZS5_lab.przedmioty TO 'z08_23_lab'@'localhost';
```
**Konto `z08_23_lab@localhost` => SQL:**

```sql
SELECT nazwa FROM uczniowie_ZS5_lab.przedmioty;
```
**Administrator => SQL:**

```sql
GRANT USAGE ON *.* TO 'z08_23_lab'@'localhost';
```
**Konto `z08_23_lab@localhost` => SQL:**

```sql
SELECT nazwa FROM uczniowie_ZS5_lab.przedmioty;
```
Odczyt działa przed próbą i po niej.
`USAGE` nie odbiera `SELECT`.
W tym zadaniu rozpoznajesz nieskuteczność propozycji, a nie wykonujesz blokowania konta.

</details>


### Zadanie 24 - Dwie kolumny do wydruku

Do wydruku są potrzebne tylko imiona i nazwiska.
Nie udostępniamy identyfikatorów ani wskazania klasy.

**Co zrobić:** Przygotuj `z08_24_lab@localhost` z dostępem tylko do tych dwóch kolumn `uczniowie`.
Sprawdź zwykły odczyt i `SELECT *`.
Wyjaśnij różne wyniki.

**Stan początkowy i miejsce pracy:** Konto jest świeże i nie ma żadnego prawa do całej tabeli ani bazy.
Administrator nadaje prawo kolumnowe.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 24</summary>

Listę dostępnych kolumn wpisz w nawiasie po nazwie prawa w `GRANT`.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 24</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_24_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT (imie, nazwisko) ON uczniowie_ZS5_lab.uczniowie TO 'z08_24_lab'@'localhost';
```
**Konto `z08_24_lab@localhost` => SQL:**

```sql
SELECT imie, nazwisko FROM uczniowie_ZS5_lab.uczniowie;
```
**Konto `z08_24_lab@localhost` => SQL:**

```sql
SELECT * FROM uczniowie_ZS5_lab.uczniowie;
```
Jawny odczyt dwóch przyznanych kolumn działa.
Gwiazdka sięga także po `id_ucznia` i `id_klasy`, więc taki odczyt jest odrzucony.

</details>


### Zadanie 25 - Jedna poprawka w planie

Osoba obsługująca plan ma poprawiać wyłącznie godzinę rozpoczęcia.
Nie może zmieniać daty, klasy ani sali.

**Co zrobić:** Utwórz świeże `z08_25_lab@localhost` z prawami do odczytu identyfikatora i godziny oraz zmiany tylko godziny.
Wybierz istniejące spotkanie, ustaw `08:25:00` i sprawdź wynik.
Następnie sprawdź odmowę zmiany daty.

**Stan początkowy i miejsce pracy:** Tabela `zajecia` zawiera szkolny plan.
W kodzie zastąp przykładowe `40` identyfikatorem wybranym z własnego odczytu.
Konto nie ma szerszych praw do tabeli.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 25</summary>

Kolumna użyta w warunku wymaga odczytu, mimo że jej nie zmieniasz.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 25</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_25_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT (id_zajec, godzina_rozpoczecia), UPDATE (godzina_rozpoczecia)
ON uczniowie_ZS5_lab.zajecia
TO 'z08_25_lab'@'localhost';
```
**Konto `z08_25_lab@localhost` => SQL:**

```sql
SELECT id_zajec, godzina_rozpoczecia FROM uczniowie_ZS5_lab.zajecia;
```
Dla wybranego własnego identyfikatora wykonaj:

**Konto `z08_25_lab@localhost` => SQL:**

```sql
UPDATE uczniowie_ZS5_lab.zajecia SET godzina_rozpoczecia = '08:25:00' WHERE id_zajec = 40;
```
**Konto `z08_25_lab@localhost` => SQL:**

```sql
SELECT id_zajec, godzina_rozpoczecia FROM uczniowie_ZS5_lab.zajecia WHERE id_zajec = 40;
```
**Konto `z08_25_lab@localhost` => SQL:**

```sql
UPDATE uczniowie_ZS5_lab.zajecia SET data_zajec = '2026-12-11' WHERE id_zajec = 40;
```
Zmiana godziny działa, zmiana daty jest odrzucona.
Administrator sprawdza niezmienioną datę w phpMyAdmin.
Nie potrzeba prawa odczytu ani zmiany całej tabeli.

</details>


### Zadanie 26 - Węższe nadanie nie zamknęło kolumn

Konto miało już `SELECT` do całej tabeli uczniów.
Po dopisaniu `GRANT SELECT (imie, nazwisko)` ktoś nadal może wykonać `SELECT *`.

**Co zrobić:** Dla `z08_26_lab@localhost` odtwórz ten stan i wyjaśnij przyczynę.
Przygotuj osobne świeże `z08_26b_lab@localhost` jako właściwe konto do wydruku.
Potwierdź na nim dostęp do dwóch kolumn i odmowę gwiazdki.

**Stan początkowy i miejsce pracy:** Pierwsze konto celowo ma szerokie prawo, a drugie zaczyna bez praw do danych.
Nie usuwaj istniejących kont ani nie zmieniaj innych zadań.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie 26</summary>

Przyznane wcześniej szersze prawo pozostaje.
Próba ograniczenia wymaga konta bez takiego nadania.

</details>


<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie 26</summary>

**Administrator => SQL:**

```sql
CREATE USER 'z08_26_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT ON uczniowie_ZS5_lab.uczniowie TO 'z08_26_lab'@'localhost';
```
**Administrator => SQL:**

```sql
GRANT SELECT (imie, nazwisko) ON uczniowie_ZS5_lab.uczniowie TO 'z08_26_lab'@'localhost';
```
**Konto `z08_26_lab@localhost` => SQL:**

```sql
SELECT * FROM uczniowie_ZS5_lab.uczniowie;
```
**Administrator => SQL:**

```sql
CREATE USER 'z08_26b_lab'@'localhost' IDENTIFIED BY 'Lab08!2026';
```
**Administrator => SQL:**

```sql
GRANT SELECT (imie, nazwisko) ON uczniowie_ZS5_lab.uczniowie TO 'z08_26b_lab'@'localhost';
```
**Konto `z08_26b_lab@localhost` => SQL:**

```sql
SELECT imie, nazwisko FROM uczniowie_ZS5_lab.uczniowie;
```
**Konto `z08_26b_lab@localhost` => SQL:**

```sql
SELECT * FROM uczniowie_ZS5_lab.uczniowie;
```
Pierwsze konto nadal ma prawo do całej tabeli.
Węższy `GRANT` go nie odebrał.
Drugie konto ma wyłącznie prawa kolumnowe.
Sprawdzenie wykonuj po zalogowaniu właśnie tym drugim kontem.

</details>


## Zapisz własne wnioski i zakończ laboratorium

Wybierz dwa zadania, w których serwer odmówił wykonania polecenia.
Zapisz własnymi słowami: **co próbuję zrobić => jakiego prawa brakuje => do którego obiektu**.
Napisz też, kiedy ograniczenie do jednej kolumny jest przydatniejsze niż prawo do całej tabeli.

Po sprawdzeniu pracy zamknij połączenia kont ćwiczeniowych.
W phpMyAdmin administrator może usunąć wyłącznie konta utworzone do tej lekcji, z końcówką `08_lab` oraz `z08_..._lab`, po porównaniu ich pełnych nazw z wykonanymi przykładami.
Nie zaznaczaj opcji usuwania baz danych.
Próbne wpisy i pozostałe tabele `robocza08_...` sprzątaj dopiero po zakończeniu sprawdzania zadań, według ich nazw i instrukcji z lekcji.
Nie usuwaj pięciu tabel modelu szkoły.

**Potrzeba w szkole => konto => najmniejszy potrzebny zakres praw => próba jako to konto => kontrola wyniku.**

Materiały odniesienia: [CREATE USER](https://mariadb.com/docs/server/reference/sql-statements/account-management-sql-statements/create-user), [GRANT](https://mariadb.com/docs/server/reference/sql-statements/account-management-sql-statements/grant), [SHOW DATABASES](https://mariadb.com/docs/server/reference/sql-statements/administrative-sql-statements/show/show-databases).
