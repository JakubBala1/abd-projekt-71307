DROP TABLE IF EXISTS audyt, pozycje_zamowienia, zamowienia, produkty, klienci CASCADE;

CREATE TABLE klienci (
    id               SERIAL PRIMARY KEY,
    imie             VARCHAR(50)  NOT NULL,
    nazwisko         VARCHAR(80)  NOT NULL,
    email            VARCHAR(120) NOT NULL UNIQUE,
    miasto           VARCHAR(60)  NOT NULL,
    data_rejestracji DATE         NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE produkty (
    id               SERIAL PRIMARY KEY,
    nazwa            VARCHAR(120)   NOT NULL,
    kategoria        VARCHAR(40)    NOT NULL,
    cena             NUMERIC(10, 2) NOT NULL CHECK (cena > 0),
    stan_magazynowy  INT            NOT NULL CHECK (stan_magazynowy >= 0)
);

CREATE TABLE zamowienia (
    id          SERIAL PRIMARY KEY,
    klient_id   INT            NOT NULL REFERENCES klienci(id),
    data_zam    TIMESTAMP      NOT NULL DEFAULT now(),
    status      VARCHAR(20)    NOT NULL DEFAULT 'nowe'
                CHECK (status IN ('nowe', 'oplacone', 'wyslane', 'anulowane')),
    wartosc     NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (wartosc >= 0)
);

CREATE TABLE pozycje_zamowienia (
    id              SERIAL PRIMARY KEY,
    zamowienie_id   INT            NOT NULL REFERENCES zamowienia(id) ON DELETE CASCADE,
    produkt_id      INT            NOT NULL REFERENCES produkty(id),
    ilosc           INT            NOT NULL CHECK (ilosc > 0),
    cena_jedn       NUMERIC(10, 2) NOT NULL CHECK (cena_jedn > 0)
);

CREATE TABLE audyt (
    id          BIGSERIAL PRIMARY KEY,
    tabela      VARCHAR(40) NOT NULL,
    operacja    VARCHAR(10) NOT NULL,
    uzytkownik  VARCHAR(60) NOT NULL DEFAULT current_user,
    czas        TIMESTAMP   NOT NULL DEFAULT now(),
    stare_dane  JSONB,
    nowe_dane   JSONB
);
