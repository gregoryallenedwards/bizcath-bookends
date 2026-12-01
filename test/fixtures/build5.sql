-- Copyright the BizCath contributors.
-- The database as build 5 (version 2) laid it out, with made-up data only.
CREATE TABLE days (date TEXT NOT NULL, morning_feeling TEXT NULL, morning_strength TEXT NULL, morning_why TEXT NULL, goal_text TEXT NULL, goal_source TEXT NULL, line_id TEXT NULL, morning_completed_at INTEGER NULL, evening_feeling TEXT NULL, evening_strength TEXT NULL, evening_why TEXT NULL, goal_outcome TEXT NULL, good_kind TEXT NULL, good_text TEXT NULL, evening_completed_at INTEGER NULL, PRIMARY KEY (date));
CREATE TABLE lines (id TEXT NOT NULL, body TEXT NOT NULL, source TEXT NOT NULL, author TEXT NULL, work TEXT NULL, year TEXT NULL, checked_source TEXT NULL, favourite INTEGER NOT NULL DEFAULT 0 CHECK (favourite IN (0, 1)), created_at INTEGER NOT NULL, PRIMARY KEY (id));
CREATE TABLE notes (day_date TEXT NOT NULL, author TEXT NOT NULL, body TEXT NOT NULL, PRIMARY KEY (day_date, author));
CREATE TABLE steady_sessions (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, kind TEXT NOT NULL, length_minutes INTEGER NOT NULL, started_at INTEGER NOT NULL, completed INTEGER NOT NULL CHECK (completed IN (0, 1)));
CREATE TABLE settings_rows (id INTEGER NOT NULL, morning_minutes INTEGER NOT NULL, evening_minutes INTEGER NOT NULL, morning_reminder_on INTEGER NOT NULL CHECK (morning_reminder_on IN (0, 1)), evening_reminder_on INTEGER NOT NULL CHECK (evening_reminder_on IN (0, 1)), haptics INTEGER NOT NULL CHECK (haptics IN (0, 1)), reduced_motion TEXT NOT NULL, hidden_feelings TEXT NOT NULL, use_my_lines INTEGER NOT NULL CHECK (use_my_lines IN (0, 1)), first_run_done INTEGER NOT NULL CHECK (first_run_done IN (0, 1)), first_name TEXT NULL, background_sound INTEGER NOT NULL DEFAULT 0 CHECK (background_sound IN (0, 1)), PRIMARY KEY (id));
INSERT INTO settings_rows VALUES (0, 450, 1200, 1, 1, 1, 'system', 'wired', 1, 1, 'Sam', 1);
INSERT INTO lines VALUES ('toast-2', 'Small steps still count.', 'toast', NULL, NULL, NULL, NULL, 1, 1795000000);
INSERT INTO lines VALUES ('own-1', 'A made-up line of my own.', 'own', NULL, NULL, NULL, NULL, 1, 1793500000);
INSERT INTO days VALUES ('2026-11-19', 'hopeful', 'some', 'made-up reason', 'a made-up goal', 'own', 'own-1', 1795070400, 'calm', NULL, NULL, 'partly', 'outside', NULL, 1795116000);
INSERT INTO notes VALUES ('2026-11-19', 'cocoa', 'A made-up note.');
INSERT INTO steady_sessions (kind, length_minutes, started_at, completed) VALUES ('focus', 25, 1795080000, 1);
PRAGMA user_version = 2;
