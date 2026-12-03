---
title: "ALTER TABLE: jak dodać relację do istniejącej tabeli?"
mermaid: true
---

# ALTER TABLE: jak dodać relację do istniejącej tabeli?

## Uczeń wskazuje klasę, której nie ma

Ktoś utworzył tabelę uczniów i zapisał numery klas jako zwykłe liczby. Bez relacji baza przyjmie również wskazanie, które nie prowadzi do żadnej klasy. Jak dołożyć kontrolę do istniejącej tabeli?

`ALTER TABLE` zmienia **strukturę tabeli**. Nie zmienia sali ani nazwiska w jednym wierszu. Do zmiany wartości służy `UPDATE`, które poznasz w następnej lekcji.

Pracujesz na fikcyjnym planie zajęć ZS5 przy ul. Ogrodowej w Wałbrzychu. Korzystasz z danych z [lekcji INSERT]({{ '/10-projekt-bazy/02-uczniowie-zs5-insert.html' | relative_url }}): 3 klasy, 3 sale, 4 przedmioty, 8 uczniów i 6 spotkań. Nie dodawaj tego zestawu drugi raz.

Wszystkie zmiany z tej lekcji wykonuj w **`uczniowie_ZS5_lab`**, przygotowanej [według instrukcji laboratorium]({{ '/10-projekt-bazy/03-ograniczenia.html#przygotuj-osobne-laboratorium' | relative_url }}). Baza wzorcowa `uczniowie_ZS5` pozostaje bez zmian. W phpMyAdmin wybierz bazę laboratoryjną i zakładkę **SQL**. Wykonuj bloki osobno, w podanej kolejności. Rozwiązanie uruchamiaj tylko wtedy, gdy nie wykonałeś już danego kroku.
W bazie wzorcowej relacja `uczniowie => klasy` już istnieje. Nie dodawaj jej drugi raz. Tutaj użyjesz osobnych tabel ćwiczeniowych. Jeśli któraś już istnieje po poprzednim przejściu, sprawdź `SHOW CREATE TABLE` i dane; nie uruchamiaj ponownie jej tworzenia ani wstawiania tych samych osób.

## Jedna relacja, dwa momenty jej dodania

Po lewej stronie wskazania jest kolumna ucznia `id_klasy`. Po prawej klucz główny `klasy.id_klasy`. Obie wartości oznaczają ten sam identyfikator klasy.

<figure class="lesson-diagram">
<pre class="mermaid-source" hidden>
flowchart LR
    U["cw_uczniowie_alter.id_klasy"] -->|wskazuje| K["klasy.id_klasy - klucz główny"]
</pre>
<p class="diagram-fallback">cw_uczniowie_alter.id_klasy => klasy.id_klasy. Wskazanie prowadzi od ucznia do istniejącej klasy. Wielu uczniów może wskazywać tę samą klasę.</p>
<figcaption>Strzałka pokazuje kierunek wskazania. Uczeń przechowuje identyfikator klasy, a nie jej oznaczenie.</figcaption>
</figure>

### Reguła od razu przy CREATE TABLE

Utwórz małą tabelę porównawczą, od razu z relacją:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
CREATE TABLE cw_uczniowie_create (
    id INT AUTO_INCREMENT PRIMARY KEY,
    imie VARCHAR(50) NOT NULL,
    id_klasy INT NOT NULL,
    CONSTRAINT fk_cw_create_klasy
        FOREIGN KEY (id_klasy) REFERENCES klasy(id_klasy)
) ENGINE=InnoDB;
```
Po powodzeniu tabela istnieje, jest pusta i od początku pilnuje klasy. Nazwa po `CONSTRAINT` nazywa ograniczenie. `FOREIGN KEY` wybiera kolumnę ucznia, a `REFERENCES` wskazuje tabelę i jej klucz.

### Ta sama reguła później przez ALTER TABLE

Krótka składnia to `ALTER TABLE tabela ADD CONSTRAINT nazwa FOREIGN KEY (kolumna) REFERENCES tabela_docelowa(klucz);`. Poniżej wykonasz ją dopiero po sprawdzeniu danych.

## 1. Przygotuj tabelę, która jeszcze nie pilnuje wskazania

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
CREATE TABLE cw_uczniowie_alter (
    id INT AUTO_INCREMENT PRIMARY KEY,
    imie VARCHAR(50) NOT NULL,
    id_klasy INT NOT NULL
) ENGINE=InnoDB;
```
Oczekujesz nowej, pustej tabeli. Celowo nie ma tu `FOREIGN KEY`. Samo nazwanie kolumny `id_klasy` nie tworzy relacji.

## 2. Sprawdź oba końce relacji

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
SHOW TABLE STATUS WHERE Name IN ('klasy', 'cw_uczniowie_alter');
SHOW CREATE TABLE klasy;
SHOW CREATE TABLE cw_uczniowie_alter;
```
Oczekujesz dwóch istniejących tabel z `Engine = InnoDB`. W definicjach oba `id_klasy` mają typ `INT`, bez `UNSIGNED`. `klasy.id_klasy` jest `PRIMARY KEY`. Wyświetlone `int(11)` nadal oznacza nasz `INT`. `cw_uczniowie_alter` nie ma jeszcze klucza obcego.

Jeśli brakuje tabeli, wybrana jest inna baza albo różnią się typy, zatrzymaj się i porównaj przygotowanie z przykładem. Zgodne liczby w danych nie naprawią niezgodnej struktury.

## 3. Zapisz poprawne i błędne wskazanie

Sprawdź, że `3TI` istnieje dokładnie raz:

```sql
SELECT id_klasy, oznaczenie FROM uczniowie_ZS5_lab.klasy WHERE oznaczenie = '3TI';
```
Wykonaj cały blok razem. `@poprawna` i `@brak` przechowują wyniki odczytów w tym połączeniu, bez zgadywania identyfikatorów:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
SET @poprawna = (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI');
SET @brak = (SELECT MAX(id_klasy) + 1 FROM klasy);
INSERT INTO cw_uczniowie_alter (imie, id_klasy) VALUES
    ('Ada', @poprawna),
    ('Olek', @brak);
```
Oba wiersze zostaną przyjęte, bo nie ma jeszcze relacji. Znajdź wskazanie bez odpowiadającej klasy:

```sql
USE uczniowie_ZS5_lab;
SELECT u.id, u.imie, u.id_klasy
FROM cw_uczniowie_alter AS u
LEFT JOIN klasy AS k ON u.id_klasy = k.id_klasy
WHERE k.id_klasy IS NULL;
```
Zobaczysz jeden wiersz: **Olek** i jego nieistniejące wskazanie. `LEFT JOIN` zachowuje ucznia nawet bez pasującej klasy. W takim wierszu kolumny strony `k` są `NULL`. Warunek `IS NULL` zostawia właśnie brakujące dopasowania. Ada nie trafi do tego wyniku.

## 4. Najpierw zobacz odmowę, potem osobny poprawny wariant

Przewidź wynik próby dodania ograniczenia do niespójnej tabeli:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
ALTER TABLE cw_uczniowie_alter
ADD CONSTRAINT fk_cw_alter_klasy
FOREIGN KEY (id_klasy) REFERENCES klasy(id_klasy);
```
Baza odrzuci zmianę: istniejący wiersz Olka nie spełnia nowej reguły. Komunikat może wskazać błąd klucza obcego i tymczasową nazwę tabeli. Sprawdź dane zapytaniem `LEFT JOIN`, a strukturę przez `SHOW CREATE TABLE`. Po nieudanej próbie oba wiersze pozostają, a klucza obcego nadal nie ma.

Nie usuwaj Olka i nie wymyślaj mu klasy bez wiedzy, do której należy. W rzeczywistej pracy najpierw ustalasz poprawne dane. Do udanej demonstracji przygotuj **osobny wariant** `cw_uczniowie_alter_ok`. Błędna tabela zostaje do porównania:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
CREATE TABLE cw_uczniowie_alter_ok (
    id INT AUTO_INCREMENT PRIMARY KEY,
    imie VARCHAR(50) NOT NULL,
    id_klasy INT NOT NULL
) ENGINE=InnoDB;
SET @poprawna = (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI');
INSERT INTO cw_uczniowie_alter_ok (imie, id_klasy) VALUES ('Ada', @poprawna);
```
Sprawdź dopasowania w nowej tabeli:

```sql
USE uczniowie_ZS5_lab;
SELECT u.id, u.imie, u.id_klasy
FROM cw_uczniowie_alter_ok AS u
LEFT JOIN klasy AS k ON u.id_klasy = k.id_klasy
WHERE k.id_klasy IS NULL;
```
Wynik ma być pusty. W tabeli jest jedna Ada, wskazująca istniejącą klasę. Teraz dodaj relację:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
ALTER TABLE cw_uczniowie_alter_ok
ADD CONSTRAINT fk_cw_alter_ok_klasy
FOREIGN KEY (id_klasy) REFERENCES klasy(id_klasy);
```
Oczekujesz komunikatu o powodzeniu. Nie dodawaj tego samego ograniczenia ponownie.

## 5. Sprawdź strukturę i nowy błędny zapis

```sql
SHOW CREATE TABLE uczniowie_ZS5_lab.cw_uczniowie_alter_ok;
```
Znajdź `CONSTRAINT fk_cw_alter_ok_klasy`, `FOREIGN KEY (id_klasy)` i `REFERENCES klasy (id_klasy)`. Samo powodzenie polecenia nie zastępuje tej kontroli.

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
SET @brak = (SELECT MAX(id_klasy) + 1 FROM klasy);
INSERT INTO cw_uczniowie_alter_ok (imie, id_klasy) VALUES ('Iga', @brak);
```
Nowy błędny zapis zostanie odrzucony. W `cw_uczniowie_alter_ok` nadal jest tylko Ada. W pierwszej tabeli nadal są Ada i Olek. Różnicą jest działająca reguła, a nie nazwa kolumny.

## Gdy coś się nie zgadza

- Błąd tworzenia relacji => sprawdź brakujące dopasowania, istnienie tabel, `InnoDB`, typy i klucz docelowy. Nie wyłączaj kontroli.
- Ograniczenie już istnieje albo jego nazwa jest zajęta => odczytaj definicję. W MariaDB 10.4 nazwy kluczy obcych muszą być różne w bazie; przykłady mają osobne nazwy.
- Próba usunięcia klasy jest blokowana => klasa jest wskazywana przez uczniów lub zajęcia. Bez kaskady baza chroni ich wskazania przed pozostawieniem bez celu. Nie usuwaj klasy z zestawu.


<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - rozszerzenie o CASCADE</summary>

`ON DELETE CASCADE` mogłoby spowodować automatyczne usunięcie wierszy zależnych po usunięciu wskazywanej klasy. To może oznaczać utratę wielu uczniów lub spotkań. Nie jest sposobem naprawy błędnego wskazania i nie zmieniamy tak relacji w tym ćwiczeniu ani w bazie wzorcowej.

</details>

## Ćwiczenie 1 - znajdź dowód niespójności

W tabeli `cw_uczniowie_alter` wskaż wiersz, który blokuje dodanie relacji. Przygotuj zapytanie pokazujące imię i błędne wskazanie. Wyjaśnij, dlaczego samo `INNER JOIN` nie pokaże problemu.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 1</summary>

Potrzebujesz zachować uczniów bez dopasowania. Sprawdzaj `IS NULL` po stronie klucza klasy, który sam nie może być `NULL`.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 1</summary>

```sql
USE uczniowie_ZS5_lab;
SELECT u.id, u.imie, u.id_klasy
FROM cw_uczniowie_alter AS u
LEFT JOIN klasy AS k ON u.id_klasy = k.id_klasy
WHERE k.id_klasy IS NULL;
```
Wynik zawiera Olka. `INNER JOIN` zostawiłoby tylko dopasowania, więc ukryłoby błędny wiersz. To dowód przyczyny odmowy `ALTER TABLE`, a nie polecenie zmiany danych.

</details>
## Ćwiczenie 2 - sprawdź regułę poprawnym zapisem

Dodaj do `cw_uczniowie_alter_ok` fikcyjną Ewę należącą do `4TI`. Najpierw odczytaj klasę. Nie zmieniaj struktury i nie dodawaj ponownie ograniczenia. Sprawdź wynik z oznaczeniem klasy.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 2</summary>

Klucz obcy nie blokuje wszystkich nowych uczniów. Sprawdza, czy ich wskazanie jest prawdziwe.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 2</summary>

```sql
SELECT id_klasy FROM uczniowie_ZS5_lab.klasy WHERE oznaczenie = '4TI';
```
Gdy wynik zawiera jeden wiersz, wykonaj:

```sql
USE uczniowie_ZS5_lab;
SELECT DATABASE() AS baza;
SET @klasa = (SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI');
INSERT INTO cw_uczniowie_alter_ok (imie, id_klasy) VALUES ('Ewa', @klasa);
```

```sql
SELECT u.imie, k.oznaczenie
FROM uczniowie_ZS5_lab.cw_uczniowie_alter_ok AS u
INNER JOIN uczniowie_ZS5_lab.klasy AS k ON u.id_klasy = k.id_klasy
ORDER BY u.id;
```
Oczekujesz Ady w `3TI` i Ewy w `4TI`. Dodawanie danych spełniających regułę nadal działa.

</details>
## Zadanie samodzielne - czy można już dołożyć relację?

Oceń trzy sytuacje: A - są zgodne typy i `InnoDB`, ale jeden uczeń wskazuje brakującą klasę; B - wszystkie wskazania pasują, ale uczeń ma `INT UNSIGNED`, a klasa `INT`; C - zgodna struktura i brak osieroconych wskazań. Dla każdej zapisz najbliższy krok oraz sposób sprawdzenia. Nie zmieniaj danych tylko po to, żeby polecenie przeszło.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie samodzielne</summary>

Oddziel kontrolę struktury od kontroli danych. Jedna nie zastępuje drugiej.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie samodzielne</summary>

A => znajdź wiersz przez `LEFT JOIN ... IS NULL` i ustal jego rzeczywistą klasę przed poprawą. B => porównaj `SHOW CREATE TABLE` obu tabel i uzgodnij zgodne typy; brak osieroconych wierszy nie wystarczy. C => można dodać `ALTER TABLE ... ADD CONSTRAINT ... FOREIGN KEY ... REFERENCES ...`, potem potwierdzić definicję i odrzucenie błędnego wskazania. Przykład C wykonaliśmy w `cw_uczniowie_alter_ok`; nie dodawaj tam drugi raz tej samej reguły.

</details>
## Własny wniosek

Zapisz, czym różnią się dowody „nie ma błędnych wskazań” i „tabela ma klucz obcy”. Wskaż po jednym zapytaniu dla każdego z nich.

Dalej: [dodanie spotkania a zmiana planu]({{ '/10-projekt-bazy/05-insert-czy-update.html' | relative_url }}).

Źródło: [ALTER TABLE w dokumentacji MariaDB](https://mariadb.com/docs/server/reference/sql-statements/data-definition/alter/alter-table).
