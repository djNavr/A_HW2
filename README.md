# A_HW2 – No-code AI agent nad databází (n8n + Langflow)

AI agent pro malý e-shop. Odpovídá na dotazy v přirozeném jazyce (česky) přes LLM
(Claude od Anthropic). Pro odpověď si sám sáhne do **databáze PostgreSQL** a podle
potřeby použije další **nástroje**.

Stejný agent je postavený ve dvou no-code platformách:

| Platforma | Soubor |
|---|---|
| **n8n** | [`n8n/n8n_eshop_agent_workflow.json`](n8n/n8n_eshop_agent_workflow.json) |
| **Langflow** | [`langflow/langflow_eshop_agent_flow.json`](langflow/langflow_eshop_agent_flow.json) |

## Architektura

```
Uživatel (chat)
   │
   ▼
AI Agent ──── LLM: Claude (Anthropic)
   │          paměť konverzace
   │
   ├── nástroj query_database  → PostgreSQL (SELECT nad customers / products / orders)
   ├── nástroj calculator      → výpočty (DPH, průměry, procenta…)
   └── nástroj current_datetime → aktuální datum a čas
```

Agent dostane v systémovém promptu schéma databáze a pravidla (jen `SELECT`,
nevymýšlet si čísla, zrušené objednávky nepočítat do tržeb…). Na dotaz uživatele sám
napíše SQL, spustí ho nástrojem, výsledky případně dopočítá kalkulačkou a odpoví.

## Databáze

[`database/init.sql`](database/init.sql) vytvoří ukázkový e-shop:

| Tabulka | Sloupce |
|---|---|
| `customers` | id, name, email, city, created_at |
| `products` | id, name, category, price (Kč), stock (ks skladem) |
| `orders` | id, customer_id, product_id, quantity, order_date, status (`nová` / `odeslaná` / `doručená` / `zrušená`) |

Agent se připojuje uživatelem **`agent_readonly`**, který má jen právo `SELECT`, takže
data nemůže změnit ani při chybném dotazu.

## Spuštění

Vše (PostgreSQL s daty, n8n a Langflow) spustí Docker:

```bash
docker compose up -d
```

- n8n: http://localhost:5678
- Langflow: http://localhost:7860

Pro LLM je potřeba API klíč od Anthropic (https://console.anthropic.com).

### n8n

1. **Workflows → Import from File** → `n8n/n8n_eshop_agent_workflow.json`.
2. V uzlu **Anthropic Chat Model** vytvoř credential *Anthropic* s API klíčem.
3. V uzlu **query_database** vytvoř credential *Postgres*:
   host `postgres`, database `shop`, user `agent_readonly`, password `agent_readonly`, port `5432`.
4. Klikni na **Open chat** a ptej se.

### Langflow

1. Na úvodní stránce **Upload a flow** (nebo přetáhni soubor) → `langflow/langflow_eshop_agent_flow.json`.
2. V komponentě **Agent** klikni na **Language Model → Setup Provider**, zvol **Anthropic**,
   vlož API klíč a vyber model Claude (např. Claude Opus 5.5).
3. Komponenta **SQL Database** (v režimu *Tool*) má připojení
   `postgresql://agent_readonly:agent_readonly@postgres:5432/shop` už vyplněné.
4. Otevři **Playground** a ptej se.

Flow obsahuje: `Chat Input → Agent → Chat Output`, a jako nástroje agenta jsou připojené
komponenty **SQL Database**, **Calculator** a **Current Date** (Europe/Prague).

> Testováno s n8n 3.4 a Langflow 1.13.

## Ukázkové dotazy

- *Kolik máme zákazníků a z jakých měst?*
- *Které produkty nejsou skladem?*
- *Jakou tržbu udělala kategorie Elektronika? Kolik je to bez 21% DPH?*
- *Co si objednala Jana Nováková a kolik celkem utratila?*
- *Kolik objednávek je ve stavu „nová“ a jaká je jejich celková hodnota?*
- *Který zákazník utratil nejvíc?*
