DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'admin_sklepu') THEN
        CREATE ROLE admin_sklepu LOGIN PASSWORD 'AdminSklep2026';
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'aplikacja') THEN
        CREATE ROLE aplikacja LOGIN PASSWORD 'Aplikacja2026';
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'analityk') THEN
        CREATE ROLE analityk LOGIN PASSWORD 'Analityk2026';
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'backup_operator') THEN
        CREATE ROLE backup_operator LOGIN REPLICATION PASSWORD 'Backup2026';
    END IF;
END $$;

REVOKE ALL ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;

GRANT ALL PRIVILEGES ON SCHEMA public TO admin_sklepu;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin_sklepu;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin_sklepu;

GRANT USAGE ON SCHEMA public TO aplikacja, analityk, backup_operator;

GRANT SELECT ON klienci, produkty TO aplikacja;
GRANT SELECT, INSERT, UPDATE ON zamowienia, pozycje_zamowienia TO aplikacja;
GRANT UPDATE (stan_magazynowy) ON produkty TO aplikacja;
GRANT USAGE ON SEQUENCE zamowienia_id_seq, pozycje_zamowienia_id_seq TO aplikacja;
GRANT EXECUTE ON FUNCTION zloz_zamowienie(INT, INT, INT) TO aplikacja;

GRANT SELECT ON klienci, produkty, zamowienia, pozycje_zamowienia TO analityk;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO backup_operator;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA public TO backup_operator;
