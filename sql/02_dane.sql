SELECT setseed(0.71307);

INSERT INTO klienci (imie, nazwisko, email, miasto, data_rejestracji)
SELECT
    (ARRAY['Anna','Jan','Piotr','Katarzyna','Tomasz','Magdalena','Michał','Agnieszka','Paweł','Ewa'])[1 + (i % 10)],
    (ARRAY['Nowak','Kowalski','Wiśniewski','Wójcik','Kamiński','Lewandowski','Zieliński','Szymański'])[1 + (i % 8)],
    'klient' || i || '@sklep.pl',
    (ARRAY['Rzeszów','Kraków','Warszawa','Gdańsk','Wrocław','Lublin'])[1 + (i % 6)],
    DATE '2024-01-01' + (i % 700)
FROM generate_series(1, 2000) i;

INSERT INTO produkty (nazwa, kategoria, cena, stan_magazynowy)
SELECT
    'Produkt ' || i,
    (ARRAY['Elektronika','Książki','Dom','Sport','Zabawki'])[1 + (i % 5)],
    round((10 + random() * 990)::numeric, 2),
    100 + (random() * 900)::int
FROM generate_series(1, 200) i;

INSERT INTO zamowienia (klient_id, data_zam, status)
SELECT
    1 + (random() * 1999)::int,
    TIMESTAMP '2025-01-01' + random() * INTERVAL '700 days',
    (ARRAY['nowe','oplacone','wyslane','anulowane'])[1 + (random() * 3)::int]
FROM generate_series(1, 10000);

INSERT INTO pozycje_zamowienia (zamowienie_id, produkt_id, ilosc, cena_jedn)
SELECT z.id, p.id, 1 + (random() * 4)::int, p.cena
FROM zamowienia z
CROSS JOIN generate_series(1, 3) g
JOIN produkty p ON p.id = 1 + ((z.id * 37 + g * 11) % 200);

UPDATE zamowienia z
SET wartosc = s.suma
FROM (
    SELECT zamowienie_id, sum(ilosc * cena_jedn) AS suma
    FROM pozycje_zamowienia
    GROUP BY zamowienie_id
) s
WHERE s.zamowienie_id = z.id;
