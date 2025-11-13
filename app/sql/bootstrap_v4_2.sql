PRAGMA foreign_keys=ON;
PRAGMA journal_mode=WAL;
PRAGMA wal_autocheckpoint=1000;

-- معرفة أساسية + FTS
CREATE TABLE IF NOT EXISTS knowledge_base(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT, raw_data TEXT NOT NULL, category TEXT NOT NULL,
  analysis_summary TEXT,
  confidence_score REAL DEFAULT 0.7,
  importance_score REAL DEFAULT 0.5,
  source_link TEXT, tags TEXT, page_title TEXT,
  checksum TEXT UNIQUE,
  date_learned DATETIME DEFAULT CURRENT_TIMESTAMP,
  deleted_at DATETIME
);
CREATE VIRTUAL TABLE IF NOT EXISTS kb_fts USING fts5(
  title, raw_data, category, tags,
  content='knowledge_base', content_rowid='id',
  tokenize='unicode61'
);
CREATE TRIGGER IF NOT EXISTS kb_ai AFTER INSERT ON knowledge_base BEGIN
  INSERT INTO kb_fts(rowid,title,raw_data,category,tags)
  VALUES (new.id,new.title,new.raw_data,new.category,new.tags);
END;
CREATE TRIGGER IF NOT EXISTS kb_au AFTER UPDATE ON knowledge_base BEGIN
  UPDATE kb_fts SET title=new.title, raw_data=new.raw_data, category=new.category, tags=new.tags
  WHERE rowid=new.id;
END;
CREATE TRIGGER IF NOT EXISTS kb_ad AFTER DELETE ON knowledge_base BEGIN
  DELETE FROM kb_fts WHERE rowid=old.id;
END;

-- تفاعلات ومقاييس
CREATE TABLE IF NOT EXISTS interactions(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id TEXT, user_id TEXT,
  user_input TEXT NOT NULL, ai_response TEXT,
  intent_type TEXT, latency_ms INTEGER, error_code TEXT,
  timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS system_metrics(
  metric_name TEXT PRIMARY KEY, metric_value INTEGER DEFAULT 0,
  last_updated DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- صلاحيات وقرارات تنفيذ
CREATE TABLE IF NOT EXISTS executive_decisions(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT, command TEXT NOT NULL,
  intent_classified TEXT, risk_assessment TEXT,
  decision_taken TEXT, reasoning TEXT,
  timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS authorization_log(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT, action_type TEXT, authorized INTEGER, reason TEXT,
  timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ذاكرة موحدة + تلخيص/قواعد
CREATE TABLE IF NOT EXISTS memories(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL, mem_type TEXT NOT NULL, content TEXT NOT NULL,
  importance REAL NOT NULL DEFAULT 0.5,
  created_at INTEGER NOT NULL DEFAULT (strftime('%s','now')),
  content_hash TEXT NOT NULL,
  UNIQUE(user_id, content_hash) ON CONFLICT IGNORE
);
CREATE TABLE IF NOT EXISTS rules(
  id INTEGER PRIMARY KEY, user_id TEXT, text TEXT NOT NULL,
  confidence REAL DEFAULT 0.5, created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS summaries(
  id INTEGER PRIMARY KEY, user_id TEXT, scope TEXT, text TEXT NOT NULL,
  coverage TEXT, created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS env_map(
  id INTEGER PRIMARY KEY AUTOINCREMENT, kind TEXT, name TEXT, status TEXT,
  meta_json TEXT, updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS state(
  id INTEGER PRIMARY KEY CHECK (id=1), version TEXT, last_reflection_at DATETIME
);
INSERT OR IGNORE INTO state(id,version) VALUES(1,'v4.2');

-- قنوات الزحف الخفيف + سبايدر
CREATE TABLE IF NOT EXISTS data_channels(
  channel_id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  source_type TEXT NOT NULL,  -- web|file|api
  endpoint TEXT,
  enabled INTEGER DEFAULT 1 CHECK(enabled IN (0,1)),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS channel_runs(
  run_id TEXT PRIMARY KEY,
  channel_id TEXT NOT NULL,
  started_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  finished_at DATETIME, status TEXT, items INT DEFAULT 0, errors INT DEFAULT 0,
  FOREIGN KEY(channel_id) REFERENCES data_channels(channel_id) ON DELETE CASCADE
);
CREATE TABLE IF NOT EXISTS channel_items(
  item_id TEXT PRIMARY KEY,
  run_id TEXT NOT NULL,
  uri TEXT, title TEXT, content TEXT, tags TEXT, importance REAL,
  discovered_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(run_id) REFERENCES channel_runs(run_id) ON DELETE CASCADE
);
CREATE TABLE IF NOT EXISTS spiders(
  spider_id TEXT PRIMARY KEY, name TEXT NOT NULL,
  seed_url TEXT, schedule_cron TEXT,
  enabled INTEGER DEFAULT 1 CHECK(enabled IN (0,1)),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS spider_runs(
  run_id TEXT PRIMARY KEY, spider_id TEXT NOT NULL,
  started_at DATETIME DEFAULT CURRENT_TIMESTAMP, finished_at DATETIME,
  status TEXT, pages INT DEFAULT 0, items INT DEFAULT 0, errors INT DEFAULT 0,
  FOREIGN KEY(spider_id) REFERENCES spiders(spider_id) ON DELETE CASCADE
);
CREATE TABLE IF NOT EXISTS spider_items(
  item_id TEXT PRIMARY KEY, run_id TEXT NOT NULL,
  url TEXT, title TEXT, content TEXT, tags TEXT, importance REAL,
  discovered_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(run_id) REFERENCES spider_runs(run_id) ON DELETE CASCADE
);

-- استيراد CSV
CREATE TABLE IF NOT EXISTS bot_commands(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT UNIQUE, description TEXT, intent TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS api_catalog(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  method TEXT, path TEXT, summary TEXT, auth TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(method, path)
);

-- كاش صفحات اختياري
CREATE TABLE IF NOT EXISTS web_cache(
  url TEXT PRIMARY KEY, title TEXT, content TEXT, fetched_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
