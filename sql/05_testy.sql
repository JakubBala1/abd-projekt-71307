\set ON_ERROR_STOP on
BEGIN;

DO $$
BEGIN
    ASSERT (SELECT count(*) FROM klienci) > 0, 'T1: brak klientow';
    ASSERT (SELECT count(*) FROM produkty) > 0, 'T1: brak produktow';
    ASSERT (SELECT count(*) FROM zamowienia) > 0, 'T1: brak zamowien';
    RAISE NOTICE 'T1 OK: tabele zawieraja dane';
END $$;

DO $$
BEGIN
    ASSERT NOT EXISTS (
        SELECT 1 FROM zamowienia z LEFT JOIN klienci k ON k.id = z.klient_id WHERE k.id IS NULL
    ), 'T2: zamowienia bez klienta';
    ASSERT NOT EXISTS (
        SELECT 1 FROM pozycje_zamowienia p LEFT JOIN zamowienia z ON z.id = p.zamowienie_id WHERE z.id IS NULL
    ), 'T2: pozycje bez zamowienia';
    ASSERT NOT EXISTS (
        SELECT 1 FROM pozycje_zamowienia p LEFT JOIN produkty pr ON pr.id = p.produkt_id WHERE pr.id IS NULL
    ), 'T2: pozycje bez produktu';
    RAISE NOTICE 'T2 OK: integralnosc referencyjna zachowana';
END $$;

DO $$
BEGIN
    ASSERT NOT EXISTS (
        SELECT 1 FROM zamowienia z
        JOIN (SELECT zamowienie_id, sum(ilosc * cena_jedn) AS suma
              FROM pozycje_zamowienia GROUP BY zamowienie_id) s ON s.zamowienie_id = z.id
        WHERE s.suma <> z.wartosc
    ), 'T3: wartosc zamowienia rozna od sumy pozycji';
    RAISE NOTICE 'T3 OK: wartosci zamowien zgodne z pozycjami';
END $$;

DO $$
DECLARE
    v_stan_przed INT;
    v_stan_po    INT;
BEGIN
    SELECT stan_magazynowy INTO v_stan_przed FROM produkty WHERE id = 1;
    BEGIN
        PERFORM zloz_zamowienie(1, 1, 1000000);
        RAISE EXCEPTION 'T4: zamowienie ponad stan nie zostalo odrzucone';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE 'T4:%' THEN RAISE; END IF;
    END;
    SELECT stan_magazynowy INTO v_stan_po FROM produkty WHERE id = 1;
    ASSERT v_stan_przed = v_stan_po, 'T4: stan magazynowy zmienil sie po wycofaniu';
    RAISE NOTICE 'T4 OK: transakcja ponad stan wycofana, stan bez zmian (%)', v_stan_po;
END $$;

DO $$
DECLARE
    v_audyt_przed BIGINT;
    v_zam INT;
BEGIN
    SELECT count(*) INTO v_audyt_przed FROM audyt;
    v_zam := zloz_zamowienie(2, 2, 1);
    ASSERT (SELECT count(*) FROM audyt) = v_audyt_przed + 2, 'T5: wyzwalacz audytu nie zapisal zmian';
    RAISE NOTICE 'T5 OK: zamowienie % zlozone, wyzwalacz zapisal 2 wpisy audytu', v_zam;
END $$;

SET ROLE analityk;
DO $$
BEGIN
    BEGIN
        INSERT INTO produkty (nazwa, kategoria, cena, stan_magazynowy) VALUES ('test', 'test', 1, 1);
        RAISE EXCEPTION 'T6: analityk mogl dodac produkt';
    EXCEPTION WHEN insufficient_privilege THEN
        NULL;
    END;
    BEGIN
        PERFORM count(*) FROM audyt;
        RAISE EXCEPTION 'T6: analityk mogl odczytac audyt';
    EXCEPTION WHEN insufficient_privilege THEN
        NULL;
    END;
    PERFORM count(*) FROM zamowienia;
    RAISE NOTICE 'T6 OK: analityk ma tylko odczyt danych sprzedazy';
END $$;
RESET ROLE;

SET ROLE aplikacja;
DO $$
BEGIN
    BEGIN
        DELETE FROM klienci WHERE id = 1;
        RAISE EXCEPTION 'T7: aplikacja mogla usunac klienta';
    EXCEPTION WHEN insufficient_privilege THEN
        NULL;
    END;
    PERFORM zloz_zamowienie(3, 3, 1);
    RAISE NOTICE 'T7 OK: aplikacja sklada zamowienia, nie moze usuwac klientow';
END $$;
RESET ROLE;

ROLLBACK;
SELECT 'WSZYSTKIE TESTY ZALICZONE' AS wynik;
