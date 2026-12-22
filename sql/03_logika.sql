CREATE INDEX idx_zamowienia_klient   ON zamowienia (klient_id);
CREATE INDEX idx_zamowienia_data     ON zamowienia (data_zam);
CREATE INDEX idx_pozycje_zamowienie  ON pozycje_zamowienia (zamowienie_id);
CREATE INDEX idx_pozycje_produkt     ON pozycje_zamowienia (produkt_id);
CREATE INDEX idx_produkty_kategoria  ON produkty (kategoria);

CREATE OR REPLACE FUNCTION fn_audyt() RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO audyt (tabela, operacja, stare_dane, nowe_dane)
    VALUES (
        TG_TABLE_NAME,
        TG_OP,
        CASE WHEN TG_OP IN ('UPDATE', 'DELETE') THEN to_jsonb(OLD) END,
        CASE WHEN TG_OP IN ('INSERT', 'UPDATE') THEN to_jsonb(NEW) END
    );
    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER trg_audyt_produkty
AFTER INSERT OR UPDATE OR DELETE ON produkty
FOR EACH ROW EXECUTE FUNCTION fn_audyt();

CREATE TRIGGER trg_audyt_zamowienia
AFTER INSERT OR UPDATE OR DELETE ON zamowienia
FOR EACH ROW EXECUTE FUNCTION fn_audyt();

CREATE OR REPLACE FUNCTION zloz_zamowienie(p_klient INT, p_produkt INT, p_ilosc INT)
RETURNS INT AS $$
DECLARE
    v_cena  NUMERIC(10, 2);
    v_stan  INT;
    v_zam   INT;
BEGIN
    SELECT cena, stan_magazynowy INTO v_cena, v_stan
    FROM produkty WHERE id = p_produkt FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Produkt % nie istnieje', p_produkt;
    END IF;
    IF v_stan < p_ilosc THEN
        RAISE EXCEPTION 'Brak towaru: produkt %, stan %, zamawiane %', p_produkt, v_stan, p_ilosc;
    END IF;

    UPDATE produkty SET stan_magazynowy = stan_magazynowy - p_ilosc WHERE id = p_produkt;

    INSERT INTO zamowienia (klient_id, status, wartosc)
    VALUES (p_klient, 'nowe', v_cena * p_ilosc)
    RETURNING id INTO v_zam;

    INSERT INTO pozycje_zamowienia (zamowienie_id, produkt_id, ilosc, cena_jedn)
    VALUES (v_zam, p_produkt, p_ilosc, v_cena);

    RETURN v_zam;
END;
$$ LANGUAGE plpgsql;
