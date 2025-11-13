PRAGMA journal_mode=WAL;
CREATE TABLE IF NOT EXISTS rules(
  id INTEGER PRIMARY KEY,
  user_id TEXT, text TEXT NOT NULL,
  confidence REAL DEFAULT 0.5,
  source_fingerprint TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS ix_rules_user_ts ON rules(user_id, created_at);

CREATE TABLE IF NOT EXISTS summaries(
  id INTEGER PRIMARY KEY,
  user_id TEXT, scope TEXT, text TEXT NOT NULL, coverage TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS ix_sum_user_ts ON summaries(user_id, created_at);

CREATE TABLE IF NOT EXISTS preferences(
  id INTEGER PRIMARY KEY,
  user_id TEXT, key TEXT, value TEXT,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE UNIQUE INDEX IF NOT EXISTS ix_prefs_uid_key ON preferences(user_id,key);

CREATE TABLE IF NOT EXISTS achievements(
  id INTEGER PRIMARY KEY, user_id TEXT, key TEXT, meta_json TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS state(
  id INTEGER PRIMARY KEY CHECK (id=1),
  persona_json TEXT, capabilities_json TEXT, version TEXT,
  last_reflection_at DATETIME
);
INSERT OR IGNORE INTO state(id,version) VALUES(1,'v4');

CREATE TABLE IF NOT EXISTS env_map(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  kind TEXT, name TEXT, status TEXT, meta_json TEXT,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS metrics(
  ts DATETIME DEFAULT CURRENT_TIMESTAMP, k TEXT, v REAL
);
