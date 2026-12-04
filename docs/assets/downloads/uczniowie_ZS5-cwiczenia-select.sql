-- Zbiór zadań 4: struktura i dane do jednej pustej bazy wybranej w phpMyAdmin.
-- Nazwa bazy ćwiczeniowej: uczniowie_ZS5_cwiczenia.
-- Utwórz ją z utf8mb4 / utf8mb4_polish_ci i importuj ten jeden plik w UTF-8.
-- Plik UTF-8 bez BOM. Wszystkie osoby, klasy i terminy są fikcyjne.
-- Scenariusz: szkoła przy ulicy Ogrodowej w Wałbrzychu.
-- Okres A: 2026-12-01 do 2026-12-04 włącznie; B: 2026-12-07 do 2026-12-11 włącznie.
-- Nie importuj do bazy, w której istnieją już te tabele.

CREATE TABLE klasy (
    id_klasy INT AUTO_INCREMENT PRIMARY KEY,
    oznaczenie VARCHAR(10) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE uczniowie (
    id_ucznia INT AUTO_INCREMENT PRIMARY KEY,
    imie VARCHAR(50) NOT NULL,
    nazwisko VARCHAR(80) NOT NULL,
    id_klasy INT NOT NULL,
    CONSTRAINT fk_uczniowie_klasy
        FOREIGN KEY (id_klasy) REFERENCES klasy(id_klasy)
) ENGINE=InnoDB;

CREATE TABLE sale (
    id_sali INT AUTO_INCREMENT PRIMARY KEY,
    numer_sali VARCHAR(10) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE przedmioty (
    id_przedmiotu INT AUTO_INCREMENT PRIMARY KEY,
    nazwa VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE zajecia (
    id_zajec INT AUTO_INCREMENT PRIMARY KEY,
    id_klasy INT NOT NULL,
    id_sali INT NOT NULL,
    id_przedmiotu INT NOT NULL,
    data_zajec DATE NOT NULL,
    godzina_rozpoczecia TIME NOT NULL,
    CONSTRAINT fk_zajecia_klasy
        FOREIGN KEY (id_klasy) REFERENCES klasy(id_klasy),
    CONSTRAINT fk_zajecia_sale
        FOREIGN KEY (id_sali) REFERENCES sale(id_sali),
    CONSTRAINT fk_zajecia_przedmioty
        FOREIGN KEY (id_przedmiotu) REFERENCES przedmioty(id_przedmiotu)
) ENGINE=InnoDB;

INSERT INTO klasy (oznaczenie) VALUES
    ('3TI'),
    ('4TI'),
    ('3TP'),
    ('2TI'),
    ('2TP'),
    ('4TP');

INSERT INTO sale (numer_sali) VALUES
    ('205'),
    ('32'),
    ('32A'),
    ('101'),
    ('204'),
    ('105A');

INSERT INTO przedmioty (nazwa) VALUES
    ('Bazy danych'),
    ('Programowanie obiektowe'),
    ('Testowanie aplikacji'),
    ('Aplikacje mobilne'),
    ('Sieci komputerowe'),
    ('Projektowanie stron WWW');

INSERT INTO uczniowie (imie, nazwisko, id_klasy) VALUES
    ('Łukasz', 'Lis', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI')),
    ('Zofia', 'Łoś', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI')),
    ('Michał', 'Mak', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI')),
    ('Anna', 'Żuk', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI')),
    ('Jan', 'Dąb', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI')),
    ('Alicja', 'Ćma', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI')),
    ('Piotr', 'Świerk', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI')),
    ('Ewa', 'Zając', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI')),
    ('Anna', 'Żuk', (SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI')),
    ('Paweł', 'Ćwik', (SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI')),
    ('Stanisław', 'Żak', (SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI')),
    ('Olga', 'Śliwa', (SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI')),
    ('Tomasz', 'Łuk', (SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI')),
    ('Katarzyna', 'Lis', (SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI')),
    ('Marek', 'Bąk', (SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI')),
    ('Julia', 'Śliwa', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TP')),
    ('Łucja', 'Zając', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TP')),
    ('Adam', 'Góra', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TP')),
    ('Maria', 'Żak', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TP')),
    ('Robert', 'Ćwik', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TP')),
    ('Elżbieta', 'Łoś', (SELECT id_klasy FROM klasy WHERE oznaczenie = '3TP')),
    ('Maja', 'Dąb', (SELECT id_klasy FROM klasy WHERE oznaczenie = '2TI')),
    ('Igor', 'Żuk', (SELECT id_klasy FROM klasy WHERE oznaczenie = '2TI')),
    ('Hanna', 'Świerk', (SELECT id_klasy FROM klasy WHERE oznaczenie = '2TI')),
    ('Filip', 'Lis', (SELECT id_klasy FROM klasy WHERE oznaczenie = '2TI')),
    ('Nina', 'Ćma', (SELECT id_klasy FROM klasy WHERE oznaczenie = '2TI')),
    ('Oskar', 'Mak', (SELECT id_klasy FROM klasy WHERE oznaczenie = '2TP')),
    ('Iga', 'Bąk', (SELECT id_klasy FROM klasy WHERE oznaczenie = '2TP')),
    ('Leon', 'Łuk', (SELECT id_klasy FROM klasy WHERE oznaczenie = '2TP')),
    ('Agata', 'Góra', (SELECT id_klasy FROM klasy WHERE oznaczenie = '2TP'));

INSERT INTO zajecia (id_klasy, id_sali, id_przedmiotu, data_zajec, godzina_rozpoczecia) VALUES
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI'), (SELECT id_sali FROM sale WHERE numer_sali = '205'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych'), '2026-12-01', '08:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI'), (SELECT id_sali FROM sale WHERE numer_sali = '32'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Programowanie obiektowe'), '2026-12-01', '08:55:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI'), (SELECT id_sali FROM sale WHERE numer_sali = '101'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Sieci komputerowe'), '2026-12-01', '11:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI'), (SELECT id_sali FROM sale WHERE numer_sali = '205'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych'), '2026-12-01', '11:45:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI'), (SELECT id_sali FROM sale WHERE numer_sali = '32A'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Programowanie obiektowe'), '2026-12-02', '08:55:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI'), (SELECT id_sali FROM sale WHERE numer_sali = '205'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Testowanie aplikacji'), '2026-12-02', '10:45:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '2TI'), (SELECT id_sali FROM sale WHERE numer_sali = '101'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Sieci komputerowe'), '2026-12-02', '09:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI'), (SELECT id_sali FROM sale WHERE numer_sali = '32'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych'), '2026-12-02', '11:30:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '2TI'), (SELECT id_sali FROM sale WHERE numer_sali = '32A'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Aplikacje mobilne'), '2026-12-02', '08:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI'), (SELECT id_sali FROM sale WHERE numer_sali = '32'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych'), '2026-12-03', '09:50:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TP'), (SELECT id_sali FROM sale WHERE numer_sali = '32'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Aplikacje mobilne'), '2026-12-03', '08:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '2TI'), (SELECT id_sali FROM sale WHERE numer_sali = '205'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Testowanie aplikacji'), '2026-12-03', '11:15:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI'), (SELECT id_sali FROM sale WHERE numer_sali = '101'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Sieci komputerowe'), '2026-12-03', '08:30:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TP'), (SELECT id_sali FROM sale WHERE numer_sali = '205'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Programowanie obiektowe'), '2026-12-03', '09:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI'), (SELECT id_sali FROM sale WHERE numer_sali = '32A'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych'), '2026-12-04', '11:40:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI'), (SELECT id_sali FROM sale WHERE numer_sali = '101'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Sieci komputerowe'), '2026-12-04', '08:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '2TI'), (SELECT id_sali FROM sale WHERE numer_sali = '32'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Programowanie obiektowe'), '2026-12-04', '10:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TP'), (SELECT id_sali FROM sale WHERE numer_sali = '205'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Testowanie aplikacji'), '2026-12-04', '09:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI'), (SELECT id_sali FROM sale WHERE numer_sali = '205'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych'), '2026-12-07', '08:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI'), (SELECT id_sali FROM sale WHERE numer_sali = '204'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Programowanie obiektowe'), '2026-12-07', '09:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI'), (SELECT id_sali FROM sale WHERE numer_sali = '32'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Testowanie aplikacji'), '2026-12-07', '08:30:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '2TI'), (SELECT id_sali FROM sale WHERE numer_sali = '32A'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Aplikacje mobilne'), '2026-12-07', '10:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TP'), (SELECT id_sali FROM sale WHERE numer_sali = '204'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Aplikacje mobilne'), '2026-12-07', '08:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI'), (SELECT id_sali FROM sale WHERE numer_sali = '32'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych'), '2026-12-08', '08:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI'), (SELECT id_sali FROM sale WHERE numer_sali = '205'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Programowanie obiektowe'), '2026-12-08', '09:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '2TI'), (SELECT id_sali FROM sale WHERE numer_sali = '204'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Testowanie aplikacji'), '2026-12-08', '11:30:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TP'), (SELECT id_sali FROM sale WHERE numer_sali = '32A'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Aplikacje mobilne'), '2026-12-08', '08:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI'), (SELECT id_sali FROM sale WHERE numer_sali = '204'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych'), '2026-12-08', '12:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI'), (SELECT id_sali FROM sale WHERE numer_sali = '32A'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Programowanie obiektowe'), '2026-12-09', '08:55:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI'), (SELECT id_sali FROM sale WHERE numer_sali = '205'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Testowanie aplikacji'), '2026-12-09', '08:30:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '2TI'), (SELECT id_sali FROM sale WHERE numer_sali = '32'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych'), '2026-12-09', '09:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TP'), (SELECT id_sali FROM sale WHERE numer_sali = '204'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Programowanie obiektowe'), '2026-12-09', '09:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TP'), (SELECT id_sali FROM sale WHERE numer_sali = '205'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych'), '2026-12-09', '12:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TI'), (SELECT id_sali FROM sale WHERE numer_sali = '204'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Bazy danych'), '2026-12-10', '08:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI'), (SELECT id_sali FROM sale WHERE numer_sali = '32A'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Aplikacje mobilne'), '2026-12-10', '10:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '2TI'), (SELECT id_sali FROM sale WHERE numer_sali = '205'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Programowanie obiektowe'), '2026-12-10', '10:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '3TP'), (SELECT id_sali FROM sale WHERE numer_sali = '32'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Testowanie aplikacji'), '2026-12-10', '11:15:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TI'), (SELECT id_sali FROM sale WHERE numer_sali = '204'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Testowanie aplikacji'), '2026-12-10', '08:30:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TP'), (SELECT id_sali FROM sale WHERE numer_sali = '204'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Programowanie obiektowe'), '2026-12-11', '08:00:00'),
    ((SELECT id_klasy FROM klasy WHERE oznaczenie = '4TP'), (SELECT id_sali FROM sale WHERE numer_sali = '32A'), (SELECT id_przedmiotu FROM przedmioty WHERE nazwa = 'Testowanie aplikacji'), '2026-12-11', '12:00:00');
