# CER TO USER SUITE

Struttura iniziale della piattaforma modulare multi-tenant per CER TO USER S.p.A. Benefit.

## Contenuti principali
- `index.html`: dashboard entry-point con navigazione moduli.
- `assets/`: risorse statiche (tema dark/green, script gestione ruoli).
- `netlify/`: funzioni serverless con accesso Postgres.
- `schema.sql`: bozza schema relazionale multi-tenant.
- `suite.config.json`: configurazione centralizzata moduli/ruoli.
- `modules/`: cartelle dedicate a ciascun verticale applicativo.

## Deploy
- Hosting previsto su Netlify (build statico, functions Node.js).
- Configurazione funzioni/API in `netlify.toml` con proxy `/api/*`.

## Sviluppi futuri
- Implementare autenticazione locale e predisposizione SSO.
- Ampliare moduli e documentazione per normative CER/CEC.
- Generazione documenti (.docx/.pdf) a partire dai template parametrizzati.
