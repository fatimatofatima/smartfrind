PRAGMA foreign_keys=ON;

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

CREATE TABLE IF NOT EXISTS interactions(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id TEXT, user_id TEXT,
  user_input TEXT NOT NULL, ai_response TEXT,
  intent_type TEXT, latency_ms INTEGER, error_code TEXT,
  timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
);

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
CREATE TABLE IF NOT EXISTS system_metrics(
  metric_name TEXT PRIMARY KEY, metric_value INTEGER DEFAULT 0,
  last_updated DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- unified "memories" table
CREATE TABLE IF NOT EXISTS memories(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL, mem_type TEXT NOT NULL, content TEXT NOT NULL,
  importance REAL NOT NULL DEFAULT 0.5, created_at INTEGER NOT NULL DEFAULT (strftime('%s','now')),
  content_hash TEXT NOT NULL,
  UNIQUE(user_id, content_hash) ON CONFLICT IGNORE
);

-- import targets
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
