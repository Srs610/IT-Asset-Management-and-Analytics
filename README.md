# IT Asset Management Analytics

Interactive analytics for **end-user IT asset management**: lifecycle visibility, turnaround time (TAT), SLA adherence, idle inventory, reuse savings and user satisfaction (CSAT). Built as a Solution Analyst case study with synthetic data, SQL, DAX and a live browser dashboard.

> **Note:** all data in `data/` is **synthetic**, generated to approximate the case study outcomes. It is not real company data.

## Live dashboard
**[Open the live dashboard](file:///Users/srishtishimpi/Downloads/IT%20Asset%20Management%20Dashboard%20(Version%201).html)** — no download needed, it opens in your browser. It reads the CSVs in `data/` in the browser and recalculates every visual from the filters (location, asset type, Before / After / Compare).

To run it locally: `python -m http.server`, then open http://localhost:8000.

## Business problem
A global enterprise (10,000+ employees) had no clear view of its end-user IT assets:
- Delivery took **4-7 days** against a **2-day SLA**
- **25-30%** of inventory sat idle while new devices were still being bought
- Devices over 4 years old caused frequent breakdowns
- CSAT was stuck at about **70%**

## Results (case study)
| Metric | Before | After |
|---|---|---|
| Avg TAT | 5 days | 2 days |
| SLA adherence | 60% | 92% |
| Idle inventory | 30% | 18% |
| CSAT | 70% | 88% |
| Annual savings via reuse | Minimal | ~$350K |

Sample data in this repo gives roughly: TAT 5.0 to 1.9 days, SLA 63% to 93%, idle inventory 30% to 18%, CSAT 75% to 92%, and about $227K cost avoided in the After quarter. These approximate the case study figures but are not identical.

## Repository structure
```
├── index.html                 # live dashboard (reads data/*.csv in the browser)
├── data/                      # synthetic CSVs
│   ├── locations.csv
│   ├── service_requests.csv
│   ├── inventory_snapshots.csv
│   └── assets.csv
├── sql/
│   ├── 01_schema.sql          # table definitions
│   └── 02_kpi_queries.sql     # TAT, SLA, idle, reuse, CSAT, asset-age queries
├── src/
│   ├── generate_sample_data.py  # regenerate the CSVs
│   ├── test_sql.py              # load CSVs into SQLite and run every query
│   └── measures.dax             # Power BI measures
├── assets/data_flow.svg
├── CASE_STUDY.md              # problem, approach, outcomes
├── DATA_FLOW.md               # data model and KPI definitions
└── README.md
```

## Run it
```bash
python src/generate_sample_data.py   # optional: regenerate the data
python src/test_sql.py               # run all SQL queries on SQLite
python -m http.server                # view the live dashboard
```

## Build the Power BI version
1. Get Data > Text/CSV: load the four files in `data/`.
2. Relate `locations[location_id]` (one) to `service_requests`, `inventory_snapshots` and `assets` (many); add a Date table on `request_date`. In Power Query add `snapshot_date` (first day of `snapshot_month`).
3. Paste `src/measures.dax` into a Measures table.
4. Add KPI cards, location and phase slicers, TAT by location, average stage days, an idle vs in-use donut, a monthly trend and a conditional-format matrix.
5. Add the `Last Refreshed` measure and a named owner to every page.

## Insight to action
| Insight | Action |
|---|---|
| High idle inventory | Asset reuse policy |
| Delays in approvals | Automated workflows |
| Ageing assets causing incidents | 3-year refresh cycle |
| Poor vendor performance | Vendor benchmarking and renegotiation |

## Tools
Power BI | DAX | SQL | Python | JavaScript / Chart.js | Data modelling | KPI design

## License
MIT
