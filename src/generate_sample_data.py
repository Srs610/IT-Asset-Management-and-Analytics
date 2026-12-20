"""Generate SYNTHETIC sample data for the IT Asset Management Analytics case study.
Run: python scripts/generate_sample_data.py
The data is modelled to approximate the case study KPIs (TAT 5 -> 2 days, SLA 60% -> 92%,
idle 30% -> 18%, CSAT 70% -> 88%). It is NOT real company data."""
import csv, random, os
random.seed(42)
OUT = os.path.join(os.path.dirname(__file__), "..", "data")
LOC = [(1, "North America", "Americas"), (2, "Europe", "EMEA"), (3, "APAC", "APAC"), (4, "India", "APAC")]
W = [.22, .30, .20, .28]
SLA_B, SLA_A = [66, 60, 52, 62], [95, 93, 88, 92]
IDL_B, IDL_A = [26, 29, 34, 31], [15, 17, 21, 19]
TAT_B, TAT_A = [4.2, 5, 5.8, 5], [1.8, 2, 2.3, 1.9]
TR = [5.2, 5.1, 5, 4.6, 4, 3.4, 3, 2.6, 2.3, 2.1, 2, 2]  # monthly avg TAT journey
TYPES = [("Laptop", 1200), ("Desktop", 900), ("Monitor", 250), ("Peripheral Kit", 120)]
TW = [.5, .15, .2, .15]
clip = lambda x, a, b: max(a, min(b, x))

with open(f"{OUT}/locations.csv", "w", newline="") as f:
    w = csv.writer(f); w.writerow(["location_id", "location_name", "region"]); w.writerows(LOC)

# ---- service requests ----
rows = []
for i in range(1, 3001):
    loc = random.choices(range(4), W)[0]
    m = random.randint(0, 11)
    t = clip((5.2 - TR[m]) / 3.2, 0, 1)            # transformation progress 0..1
    rate = (SLA_B[loc] * (1 - t) + SLA_A[loc] * t) / 100
    f_loc = (TAT_B[loc] / 4.98) * (1 - t) + (TAT_A[loc] / 1.99) * t
    target = TR[m] * f_loc
    if random.random() < rate:
        tat = random.uniform(0.4, 2.0)
    else:
        bm = max(3.5, (target - rate * 1.2) / (1 - rate))
        tat = 2.0 + random.expovariate(1 / (bm - 2.0))
    sh = [.25 * (1 - t) + .20 * t, .35 * (1 - t) + .18 * t, .25 * (1 - t) + .35 * t]
    sh.append(1 - sum(sh))
    sh = [s * random.uniform(.8, 1.2) for s in sh]; ssum = sum(sh); sh = [s / ssum for s in sh]
    appr, val, proc, ful = [round(tat * s, 2) for s in sh]
    atype, price = random.choices(TYPES, TW)[0]
    reuse = random.random() < (.05 + .35 * t)
    p_sat = clip(0.97 - 0.075 * (tat - 1), 0.15, 0.97)
    resp = random.random() < .7
    score = (random.choice([4, 5]) if random.random() < p_sat else random.choice([1, 2, 3])) if resp else ""
    rows.append([f"REQ{i:05d}", f"2025-{m+1:02d}-{random.randint(1,28):02d}", f"2025-{m+1:02d}", loc + 1,
                 atype, "Reuse" if reuse else "New Purchase", 2, val, appr, proc, ful, round(tat, 2),
                 1 if tat <= 2 else 0, score, price if reuse else 0,
                 "Before" if m <= 2 else ("After" if m >= 9 else "Transition")])
with open(f"{OUT}/service_requests.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["request_id", "request_date", "request_month", "location_id", "asset_type", "fulfilment_source",
                "sla_target_days", "validation_days", "approval_days", "procurement_days", "fulfilment_days",
                "tat_days", "sla_met", "csat_score", "cost_avoided_usd", "phase"])
    w.writerows(rows)

# ---- inventory snapshots (monthly, per location) ----
snap = []
for m in range(12):
    t = clip((5.2 - TR[m]) / 3.2, 0, 1)
    for l in range(4):
        total = round(12000 * W[l])
        idle_pct = IDL_B[l] * (1 - t) + IDL_A[l] * t
        idle = round(total * idle_pct / 100)
        snap.append([f"2025-{m+1:02d}", l + 1, total, idle, total - idle])
with open(f"{OUT}/inventory_snapshots.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["snapshot_month", "location_id", "total_assets", "idle_assets", "in_use_assets"]); w.writerows(snap)

# ---- asset register (current state, Dec 2025) ----
bands = [(0.5, .15, .04), (1.5, .22, .06), (2.5, .22, .09), (3.5, .20, .15), (4.8, .21, .28)]
assets = []
for i in range(1, 2501):
    loc = random.choices(range(4), W)[0]
    age, _, rate = random.choices(bands, [b[1] for b in bands])[0]
    age = round(age + random.uniform(-.5, .5), 1)
    atype, _ = random.choices(TYPES, TW)[0]
    r = random.random()
    status = "Idle" if r < IDL_A[loc] / 100 else ("Disposed" if r > .97 else "In Use")
    assets.append([f"AST{i:05d}", atype, loc + 1, f"{2025 - int(age)}-06-30", max(age, 0.1), status,
                   random.randint(15, 240) if status == "Idle" else 0, 1 if random.random() < rate else 0,
                   1 if age >= 3 else 0])
with open(f"{OUT}/assets.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["asset_id", "asset_type", "location_id", "purchase_date", "age_years", "status", "idle_days",
                "incidents_12m", "refresh_due"]); w.writerows(assets)
print("Generated", len(rows), "requests,", len(snap), "snapshots,", len(assets), "assets")
