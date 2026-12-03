---
title: "Łączymy ucznia z klasą w phpMyAdmin"
mermaid: true
---

# Łączymy ucznia z klasą w phpMyAdmin

## Ada należy do 3TI

Ada jest uczennicą `3TI`, a Olek uczniem `4TI`.

W tabeli uczniów zapiszemy identyfikator klasy, a nie jej oznaczenie.

Spójrz na przykład z umownymi identyfikatorami:


<figure class="lesson-diagram">
<pre class="mermaid-source" hidden>
flowchart TB
    A["Ada: id_klasy = 7"] --> K["Klasa 7: 3TI"]
    O["Olek: id_klasy = 8"] --> L["Klasa 8: 4TI"]
    classDef uczen fill:#eaf1ff,stroke:#446aab,color:#152b51
    classDef klasa fill:#e7f6ec,stroke:#27844a,color:#163d24
    class A,O uczen
    class K,L klasa
</pre>
<p class="diagram-fallback">Ada wskazuje klasę 7, czyli 3TI.<br>
Olek wskazuje klasę 8, czyli 4TI.</p>
<figcaption>Strzałka prowadzi od ucznia do wiersza jego klasy.</figcaption>
</figure>

## Gdzie pracujesz?

W lewym panelu phpMyAdmin kliknij **`uczniowie_ZS5_lab`**.

Sprawdź, czy ta sama nazwa jest widoczna nad otwartą tabelą.

Korzystasz z [laboratorium przygotowanego w poprzedniej lekcji]({{ '/10-projekt-bazy/03-ograniczenia.html#przygotuj-osobne-laboratorium' | relative_url }}).

Zestaw pochodzi z [lekcji INSERT]({{ '/10-projekt-bazy/02-uczniowie-zs5-insert.html' | relative_url }}).

Nie importuj go drugi raz i nie wykonuj tych prób w bazie wzorcowej `uczniowie_ZS5`.

Każdy blok wykonuj osobno w zakładce **SQL** wybranej bazy.

## 1. Odczytaj klasy

```sql
SELECT id_klasy, oznaczenie FROM klasy;
```
Zanotuj identyfikatory `3TI` i `4TI` ze swojej bazy.

W przykładzie przyjmujemy `3TI => 7` i `4TI => 8`.

W dalszych poleceniach zastąp te dwie liczby własnymi wynikami.

## 2. Utwórz małą tabelę ćwiczeniową

Zapis przypomina tworzenie tabel z pierwszej lekcji projektu.

Tabela ma na razie zwykłą kolumnę `id_klasy`, bez relacji.

**Baza wybrana w panelu: `uczniowie_ZS5_lab`.**

```sql
CREATE TABLE cw_uczniowie (
    id_ucznia INT AUTO_INCREMENT PRIMARY KEY,
    imie VARCHAR(50) NOT NULL,
    id_klasy INT NOT NULL
) ENGINE=InnoDB;
```
Na liście tabel ma pojawić się pusta `cw_uczniowie`.

Jeśli już istnieje z poprzedniej próby, sprawdź jej zawartość zamiast tworzyć ją ponownie.

Przed wpisaniem celowo błędnej klasy sprawdź tę liczbę:

```sql
SELECT id_klasy FROM klasy WHERE id_klasy = 999999;
```
Oczekujesz pustego wyniku.

Jeśli taka klasa istnieje, wybierz inną nieistniejącą liczbę i sprawdź ją tak samo.

Dodaj Adę z poprawnym wskazaniem oraz Olka z celowo błędnym wskazaniem:

**Baza wybrana w panelu: `uczniowie_ZS5_lab`.**

```sql
INSERT INTO cw_uczniowie (imie, id_klasy) VALUES
    ('Ada', 7),
    ('Olek', 999999);
```
Oba wiersze zostaną przyjęte, ponieważ sama nazwa `id_klasy` jeszcze nie tworzy relacji.

Otwórz **cw_uczniowie => Przeglądaj** i porównaj te wskazania z odczytaną listą klas.

## 3. Spróbuj dodać relację w formularzu

Otwórz **cw_uczniowie => Struktura => Widok relacji**.

Jeżeli karta jest schowana, poszukaj jej w menu **Więcej**.

Wybierz część dotyczącą **kluczy obcych**, a nie relacji wewnętrznych phpMyAdmin.

Wypełnij połączenie według tabelki:

| Pole w formularzu | Co wybierasz? |
| --- | --- |
| Kolumna ucznia | `id_klasy` |
| Baza docelowa | `uczniowie_ZS5_lab` |
| Tabela docelowa | `klasy` |
| Kolumna docelowa | `id_klasy` |
| Nazwa relacji, jeśli jest wymagana | `fk_cw_uczniowie_klasy` |
| Działanie przy usuwaniu i zmianie | `RESTRICT` |

Przed kliknięciem **Zapisz** sprawdź nazwę bazy i tabeli.

Baza odmówi dodania relacji, ponieważ wskazanie Olka nie prowadzi do istniejącej klasy.

Nie trzeba odczytywać kodu błędu, żeby zrozumieć problem: na liście klas nie ma `999999`.

## 4. Popraw Olka i zapisz relację

Z opisu sytuacji wiesz, że Olek należy do `4TI`.

Otwórz **cw_uczniowie => Przeglądaj => Edytuj** przy Olku.

Wpisz w `id_klasy` rzeczywisty identyfikator `4TI` i zapisz zmianę w bazie laboratoryjnej.

Nie zmieniaj Ady ani identyfikatora samego ucznia.

Wróć do **Struktura => Widok relacji** i ponownie zapisz opisane połączenie.

Tym razem obaj uczniowie wskazują istniejące klasy, więc relacja zostanie przyjęta.

Po zapisie ponownie otwórz **Widok relacji** i sprawdź, czy połączenie nadal jest na liście.

Ta zmiana struktury jest operacją **`ALTER TABLE`**, którą phpMyAdmin przygotowuje za ciebie.

Nie musisz jeszcze samodzielnie pisać długiego polecenia dodającego ograniczenie.

## 5. Zobacz, czego pilnuje gotowa relacja

W **cw_uczniowie => Wstaw** spróbuj dodać Igę z `id_klasy = 999999`.

Pole `id_ucznia` zostaw do automatycznego nadania przez bazę.

Jeżeli formularz pokazuje listę klas zamiast pola na liczbę, użyj poniższej próby w **SQL**:

**Baza wybrana w panelu: `uczniowie_ZS5_lab`.**

```sql
INSERT INTO cw_uczniowie (imie, id_klasy) VALUES ('Iga', 999999);
```
Baza odrzuci zapis, bo taka klasa nie istnieje.

W **Przeglądaj** nadal zobaczysz tylko Adę i Olka.

Gdyby ktoś próbował usunąć klasę wskazywaną przez uczniów, `RESTRICT` może zablokować usunięcie.

W tej lekcji nie usuwaj klas z zestawu.

## Ćwiczenie 1 - dodaj uczennicę istniejącej klasy

Fikcyjna Ewa należy do `4TI`.

Odczytaj identyfikator klasy i dodaj Ewę przez **cw_uczniowie => Wstaw**.

Przewidź, czy gotowa relacja przyjmie taki zapis.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 1</summary>

Relacja nie blokuje wszystkich nowych uczniów, lecz błędne wskazania.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 1</summary>

```sql
SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI';
```
W formularzu wpisz `Ewa` oraz identyfikator z odczytu.

Zapisz w `uczniowie_ZS5_lab`, a potem otwórz **cw_uczniowie => Przeglądaj**.

Ewa ma pojawić się obok Ady i Olka, ponieważ wskazuje istniejącą klasę.

</details>

## Ćwiczenie 2 - znajdź błąd w połączeniu

Ktoś chce połączyć `cw_uczniowie.id_ucznia` z `klasy.id_klasy`.

Czy to poprawnie opisuje przynależność do klasy?

Wskaż właściwą kolumnę po stronie ucznia.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - ćwiczenie 2</summary>

Identyfikator ucznia odpowiada na inne pytanie niż identyfikator jego klasy.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - ćwiczenie 2</summary>

Poprawne wskazanie to `cw_uczniowie.id_klasy => klasy.id_klasy`.

`id_ucznia` odróżnia Adę od Olka i nie mówi, do której klasy należą.

Nie zapisuj błędnego połączenia w formularzu.

</details>

## Zadanie samodzielne - ta sama klasa, różni uczniowie

Do `3TI` dochodzi druga fikcyjna osoba.

Narysuj jej połączenie z klasą obok połączenia Ady.

Zapisz, które wskazanie będzie wspólne, a które identyfikatory muszą być różne.

<details markdown="1" class="lesson-hint">
<summary>Podpowiedź - zadanie samodzielne</summary>

Dwie strzałki mogą kończyć się w tym samym wierszu klasy.

</details>

<details markdown="1" class="lesson-solution">
<summary>Rozwiązanie - zadanie samodzielne</summary>

Ada i nowa osoba mają wspólne `id_klasy` wskazujące `3TI`.

Każda z nich ma własne `id_ucznia`.

Relacja pozwala wielu uczniom należeć do jednej klasy.

</details>

## Gdy nie możesz zapisać połączenia

Porównaj wskazania uczniów z listą klas.

W **Struktura** sprawdź też, czy oba `id_klasy` mają typ `INT`, a identyfikator w `klasy` jest kluczem głównym.

Na liście tabel sprawdź silnik `InnoDB`.

Jeśli brakuje widoku kluczy obcych lub potrzebnych uprawnień, zatrzymaj się i pokaż formularz osobie prowadzącej.

Dalej: [zmień salę jednych zajęć]({{ '/10-projekt-bazy/05-insert-czy-update.html' | relative_url }}).
