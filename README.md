# Sklep internetowy - archiwizacja i odtwarzanie bazy PostgreSQL

Projekt z przedmiotu Administracja systemami baz danych. Autor: Jakub Bała, 71307.

| Katalog | Zawartość |
|---|---|
| `sql/` | schemat, dane, logika (wyzwalacz, funkcja, indeksy), role, testy, sumy kontrolne |
| `konfiguracja/` | ustawienia serwera (`conf.d/sklep.conf`) |
| `skrypty/` | wdrożenie, kopie logiczne i bazowe, odtwarzanie (PITR), harmonogram cron |
| `.github/workflows/` | pipeline testujący kopię i odtworzenie bazy |

Wdrożenie na Ubuntu z PostgreSQL 16: `sudo ./skrypty/wdrozenie.sh`
