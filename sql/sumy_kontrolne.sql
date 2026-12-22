SELECT tabela, wiersze, suma_md5 FROM (
    SELECT 1 AS lp, 'klienci' AS tabela, count(*) AS wiersze,
           coalesce(md5(string_agg(k::text, '|' ORDER BY k.id)), '-') AS suma_md5 FROM klienci k
    UNION ALL
    SELECT 2, 'produkty', count(*), coalesce(md5(string_agg(p::text, '|' ORDER BY p.id)), '-') FROM produkty p
    UNION ALL
    SELECT 3, 'zamowienia', count(*), coalesce(md5(string_agg(z::text, '|' ORDER BY z.id)), '-') FROM zamowienia z
    UNION ALL
    SELECT 4, 'pozycje_zamowienia', count(*), coalesce(md5(string_agg(pz::text, '|' ORDER BY pz.id)), '-') FROM pozycje_zamowienia pz
    UNION ALL
    SELECT 5, 'audyt', count(*), coalesce(md5(string_agg(a::text, '|' ORDER BY a.id)), '-') FROM audyt a
) s ORDER BY lp;
