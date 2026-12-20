# Data Flow

![Data flow](assets/data_flow.svg)

```mermaid
flowchart LR
  A[ServiceNow requests] --> D
  B[Asset repository] --> D
  C[Procurement and CSAT surveys] --> D
  D[(CSV data model)] --> E[SQL KPI queries]
  D --> F[Power BI + DAX]
  D --> G[index.html live dashboard]
  E --> H[Insights and actions]
  F --> H
  G --> H
```

> In this repo, step 1 is replaced by **synthetic data** created by `src/generate_sample_data.py`. In a real engagement the same model would be loaded from the source systems.

## Lifecycle modelled
Request > Approval > Procurement > Inventory > Allocation > Usage > Recovery > Disposal

## Tables
| File | Grain | Used for |
|---|---|---|
| `data/locations.csv` | 1 row per location | Slicer and joins |
| `data/service_requests.csv` | 1 row per request (3,000) | TAT, SLA, stage days, reuse, CSAT, cost avoided |
| `data/inventory_snapshots.csv` | 1 row per month per location (48) | Idle and in-use inventory |
| `data/assets.csv` | 1 row per asset (2,500) | Asset age and incidents (SQL Q9, refresh policy) |

## Key columns
- `phase`: **Before** (Jan-Mar), **Transition** (Apr-Sep), **After** (Oct-Dec). KPI cards compare Before with After.
- `tat_days`: request to delivery. `sla_met = 1` when `tat_days <= sla_target_days` (2).
- `csat_score`: 1-5; a score of 4 or 5 counts as satisfied.
- `cost_avoided_usd`: price of the new device avoided when an idle asset is reused.

## How the live dashboard works
1. `index.html` fetches the CSVs from `/data` in the browser.
2. Every filter (location, asset type, Before / After / Compare) re-filters the raw rows.
3. KPIs, charts and the matrix are recalculated from those rows, so editing a CSV changes the dashboard.

## KPI definitions
| KPI | Definition |
|---|---|
| Avg TAT | Mean of `tat_days` |
| SLA adherence | Share of requests with `sla_met = 1` |
| Idle inventory | Sum of `idle_assets` / sum of `total_assets` (Jan-Mar for Before, Oct-Dec for After) |
| In-use inventory | 100% minus idle inventory |
| Reuse ratio | Share of requests fulfilled from existing stock |
| CSAT | Share of survey responses scoring 4 or 5 |
| Cost avoided | Sum of `cost_avoided_usd` |
