-- IT Asset Management Analytics: schema (portable SQL; tested on SQLite, works on PostgreSQL/SQL Server with minor type changes)
CREATE TABLE locations (
  location_id   INTEGER PRIMARY KEY,
  location_name VARCHAR(50),
  region        VARCHAR(20)
);

CREATE TABLE service_requests (
  request_id        VARCHAR(10) PRIMARY KEY,
  request_date      DATE,
  request_month     VARCHAR(7),      -- YYYY-MM
  location_id       INTEGER REFERENCES locations(location_id),
  asset_type        VARCHAR(30),
  fulfilment_source VARCHAR(20),     -- New Purchase | Reuse
  sla_target_days   INTEGER,
  validation_days   DECIMAL(6,2),
  approval_days     DECIMAL(6,2),
  procurement_days  DECIMAL(6,2),
  fulfilment_days   DECIMAL(6,2),
  tat_days          DECIMAL(6,2),    -- request to delivery
  sla_met           INTEGER,         -- 1 if tat_days <= sla_target_days
  csat_score        INTEGER,         -- 1-5, NULL if no survey response
  cost_avoided_usd  DECIMAL(10,2),   -- price of a new device avoided via reuse
  phase             VARCHAR(12)      -- Before | Transition | After
);

CREATE TABLE inventory_snapshots (
  snapshot_month VARCHAR(7),
  location_id    INTEGER REFERENCES locations(location_id),
  total_assets   INTEGER,
  idle_assets    INTEGER,
  in_use_assets  INTEGER
);

CREATE TABLE assets (
  asset_id       VARCHAR(10) PRIMARY KEY,
  asset_type     VARCHAR(30),
  location_id    INTEGER REFERENCES locations(location_id),
  purchase_date  DATE,
  age_years      DECIMAL(4,1),
  status         VARCHAR(12),        -- In Use | Idle | Disposed
  idle_days      INTEGER,
  incidents_12m  INTEGER,
  refresh_due    INTEGER             -- 1 if age >= 3 years (refresh policy)
);
