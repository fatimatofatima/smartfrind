PRAGMA journal_mode=WAL;
CREATE TABLE IF NOT EXISTS rules(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT, text TEXT, confidence REAL DEFAULT 0.7,
  source_fingerprint TEXT, created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_rules_user_created ON rules(user_id, created_at);

CREATE TABLE IF NOT EXISTS summaries(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT, scope TEXT, text TEXT, coverage TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_summ_user_created ON summaries(user_id, created_at);

CREATE TABLE IF NOT EXISTS preferences(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT, key TEXT, value TEXT,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_prefs_user_key ON preferences(user_id, key);

CREATE TABLE IF NOT EXISTS achievements(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT, key TEXT, meta_json TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS state(
  id INTEGER PRIMARY KEY CHECK (id=1),
  persona_json TEXT, capabilities_json TEXT,
  version TEXT, last_reflection_at DATETIME
);
INSERT OR IGNORE INTO state(id, persona_json, capabilities_json, version, last_reflection_at)
VALUES (1,'{}','{}','v4.0',NULL);

CREATE TABLE IF NOT EXISTS env_map(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  kind TEXT, name TEXT, status TEXT, meta_json TEXT,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_env_kind_name ON env_map(kind, name);

CREATE TABLE IF NOT EXISTS metrics(
  ts DATETIME DEFAULT CURRENT_TIMESTAMP,
  k TEXT, v REAL
);
CREATE INDEX IF NOT EXISTS idx_metrics_k_ts ON metrics(k, ts);
