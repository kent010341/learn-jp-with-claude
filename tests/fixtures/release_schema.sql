-- 正式版 schema v8 的 fixture（tools/make_release_fixture.py 產生，不要手改）
BEGIN TRANSACTION;
CREATE TABLE attempt_reports(   -- 自述與改判（append-only；各欄最新的非空值有效，none＝撤回）
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  attempt_id INTEGER NOT NULL REFERENCES attempts(id),
  ts REAL NOT NULL,
  phase TEXT NOT NULL CHECK(phase IN ('with_answer','after_feedback','correction')),
  confidence TEXT CHECK(confidence IS NULL OR confidence IN ('sure','unsure','guess','none')),
  basis TEXT CHECK(basis IS NULL OR basis IN ('known','intuition','context','assisted','other','none')),
  note TEXT,
  miss TEXT CHECK(miss IS NULL OR miss IN ('slip','probe','unreadable','none')),
  outcome TEXT CHECK(outcome IS NULL OR outcome IN ('correct','incorrect','skipped'))   -- 改判（phase=correction）
);
INSERT INTO "attempt_reports" VALUES(1,1,1767232800.0,'with_answer','unsure',NULL,NULL,NULL,NULL);
INSERT INTO "attempt_reports" VALUES(2,1,1767232800.0,'after_feedback',NULL,'intuition','問：為什麼不是 に',NULL,NULL);
CREATE TABLE attempt_tags(
  attempt_id INTEGER NOT NULL REFERENCES attempts(id),
  tag TEXT NOT NULL CHECK(tag IN ('particle','conjugation','vocab','kana_form','long_vowel','sokuon','register','word_order','unnatural','omission','meaning','other')),
  PRIMARY KEY(attempt_id, tag)
);
INSERT INTO "attempt_tags" VALUES(1,'particle');
INSERT INTO "attempt_tags" VALUES(2,'unnatural');
CREATE TABLE attempts(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  item_id INTEGER NOT NULL REFERENCES items(id),
  unit TEXT NOT NULL REFERENCES units(unit),
  presentation_id INTEGER UNIQUE REFERENCES presentations(id),
  ts REAL NOT NULL,
  learn_day INTEGER NOT NULL,
  session_id INTEGER REFERENCES sessions(id),
  outcome TEXT NOT NULL CHECK(outcome IN ('correct','incorrect','skipped')),
  answer_mode TEXT NOT NULL CHECK(answer_mode IN ('jp','romaji','choice','unknown')),
  user_answer TEXT,            -- 原始作答
  picked_text TEXT,            -- 選擇題實際選到的選項
  picked_unit TEXT,            -- 該選項對應的 unit
  grade_result TEXT CHECK(grade_result IS NULL OR grade_result IN ('exact','tolerant','mismatch','judged','unknown')),
  note TEXT                    -- 批改備註（使用者自述放 attempt_reports）
);
INSERT INTO "attempts" VALUES(1,1,'fx_de',1,1767232800.0,739617,1,'incorrect','choice','B','が',NULL,'mismatch','選了 に（混淆）');
INSERT INTO "attempts" VALUES(2,2,'fx_kaikei',2,1767232800.0,739617,1,'incorrect','jp','お会計ください',NULL,NULL,'judged',NULL);
INSERT INTO "attempts" VALUES(3,3,'fx_ni',3,1767232800.0,739617,1,'correct','choice','A','で','fx_de','mismatch',NULL);
INSERT INTO "attempts" VALUES(4,4,'fx_seki',4,1767232800.0,739617,1,'correct','jp','位子',NULL,NULL,'judged',NULL);
CREATE TABLE checkpoints(
  id INTEGER PRIMARY KEY AUTOINCREMENT, session_id INTEGER, ts REAL,
  kind TEXT NOT NULL DEFAULT 'manual' CHECK(kind IN ('manual','auto')),
  summary TEXT, next_focus TEXT
);
INSERT INTO "checkpoints" VALUES(1,1,1767232800.0,'manual','fixture 第一輪','で／に 對比');
CREATE TABLE confusion_attempts(
  confusion_id INTEGER NOT NULL REFERENCES confusions(id),
  attempt_id INTEGER NOT NULL REFERENCES attempts(id),
  PRIMARY KEY(confusion_id, attempt_id)
);
INSERT INTO "confusion_attempts" VALUES(1,1);
CREATE TABLE confusion_members(
  confusion_id INTEGER NOT NULL REFERENCES confusions(id),
  unit TEXT NOT NULL REFERENCES units(unit),
  PRIMARY KEY(confusion_id, unit)
);
INSERT INTO "confusion_members" VALUES(1,'fx_de');
INSERT INTO "confusion_members" VALUES(1,'fx_ni');
CREATE TABLE confusions(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  label TEXT NOT NULL,
  kind TEXT NOT NULL CHECK(kind IN ('particle','request_form','politeness','false_friend','similar_form','other')),
  cause TEXT NOT NULL CHECK(cause IN ('zh_transfer','overgeneralize','form_mixup','sound_mixup','unknown')),
  axis TEXT NOT NULL CHECK(axis IN ('form','meaning','usage')),
  gist TEXT NOT NULL CHECK(length(gist) <= 80),
  pair_key TEXT NOT NULL UNIQUE,
  miss_count INTEGER NOT NULL DEFAULT 1,
  first_seen REAL NOT NULL, last_seen REAL NOT NULL,
  taught_at REAL, taught_session INTEGER,
  merged_into INTEGER REFERENCES confusions(id),
  dropped_at REAL, drop_reason TEXT    -- 證據不成立而撤銷（例如事後自述是看不懂詞，不是對比錯誤）
);
INSERT INTO "confusions" VALUES(1,'で vs に','particle','unknown','usage','做動作→で；存在→に','fx_de|fx_ni',1,1767232800.0,1767232800.0,NULL,NULL,NULL,NULL,NULL);
CREATE TABLE encounter_attempts(
  encounter_id INTEGER NOT NULL REFERENCES encounters(id),
  attempt_id INTEGER NOT NULL REFERENCES attempts(id),
  location TEXT NOT NULL CHECK(location IN ('prompt','choice','answer')),
  PRIMARY KEY(encounter_id, attempt_id)
);
INSERT INTO "encounter_attempts" VALUES(1,1,'prompt');
CREATE TABLE encounters(    -- 題目中看到但不認識、或作答時想用但不會的元素；答不出考點本身不記這裡
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  term TEXT NOT NULL UNIQUE,
  reading TEXT, zh TEXT,
  kind TEXT NOT NULL CHECK(kind IN ('word','grammar','expression')),
  first_seen REAL NOT NULL, last_seen REAL NOT NULL,
  seen_count INTEGER NOT NULL DEFAULT 1,
  unit TEXT REFERENCES units(unit),       -- 已升格或本來就對應的 unit
  note TEXT
);
INSERT INTO "encounters" VALUES(1,'遊ぶ','あそぶ','玩','word',1767232800.0,1767232800.0,1,NULL,NULL);
CREATE TABLE item_edits(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  item_id INTEGER NOT NULL REFERENCES items(id), ts REAL NOT NULL,
  field TEXT NOT NULL, old TEXT, new TEXT
);
INSERT INTO "item_edits" VALUES(1,2,1767232800.0,'answers','["お会計お願いします"]','["お会計お願いします", "お勘定お願いします"]');
CREATE TABLE items(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  key TEXT UNIQUE NOT NULL,
  unit TEXT NOT NULL REFERENCES units(unit),
  task TEXT NOT NULL REFERENCES task_types(task),
  prompt TEXT NOT NULL,
  choices TEXT,                -- JSON list of text（有值＝選擇式作答）
  choice_units TEXT,           -- JSON list，與 choices 對齊：該選項對應的 unit（可為 null）
  answers TEXT NOT NULL,       -- JSON list，可接受答案（核心寫法即可；產出題的變體交由判斷）
  jp TEXT, reading TEXT, zh TEXT, scenario TEXT, why_natural TEXT, explain TEXT,
  stage INTEGER NOT NULL DEFAULT 0,
  source TEXT,
  retired TEXT,                -- NULL＝使用中；否則為停用原因（parked: 開頭＝暫停，可 unpark）
  probe TEXT,                  -- 刻意放入題目的未知元素（每題最多一個）
  judge TEXT                   -- 判分準則：考點、什麼算對、可接受的考點外差異（AI 依此判斷）
);
INSERT INTO "items" VALUES(1,'fx_choice','fx_de','choice','公園（　）遊ぶ','["で", "に", "が"]','[null, "fx_ni", null]','["で"]','公園で遊ぶ','こうえんであそぶ','在公園玩','LINE 約朋友',NULL,NULL,0,'fx',NULL,'遊ぶ',NULL);
INSERT INTO "items" VALUES(2,'fx_free','fx_kaikei','translate','請結帳',NULL,NULL,'["お会計お願いします", "お勘定お願いします"]','お会計お願いします',NULL,'請結帳','居酒屋',NULL,NULL,0,'fx',NULL,NULL,'考點：お会計＋お願いします');
INSERT INTO "items" VALUES(3,'fx_ni','fx_ni','choice','どこ（　）いる？','["に", "で"]','[null, "fx_de"]','["に"]','どこにいる？',NULL,NULL,'LINE',NULL,NULL,0,'fx',NULL,NULL,NULL);
INSERT INTO "items" VALUES(4,'fx_word','fx_seki','meaning','席',NULL,NULL,'["位子"]','席',NULL,'位子','電影院',NULL,NULL,0,'fx',NULL,NULL,NULL);
CREATE TABLE meta(key TEXT PRIMARY KEY, value TEXT);
INSERT INTO "meta" VALUES('target_retention','0.9');
INSERT INTO "meta" VALUES('cons_min_days','3');
INSERT INTO "meta" VALUES('cons_gap_days','21');
INSERT INTO "meta" VALUES('cons_min_stability','60');
INSERT INTO "meta" VALUES('learn_step_min','10');
INSERT INTO "meta" VALUES('day_start_hour','4');
INSERT INTO "meta" VALUES('round_max','20');
INSERT INTO "meta" VALUES('new_item_ratio','0.35');
INSERT INTO "meta" VALUES('d_init','5');
INSERT INTO "meta" VALUES('d_mean_reversion','0.1');
INSERT INTO "meta" VALUES('stage','0');
INSERT INTO "meta" VALUES('current_session','1');
INSERT INTO "meta" VALUES('schema_version','8');
CREATE TABLE presentations(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  item_id INTEGER NOT NULL REFERENCES items(id),
  ts REAL NOT NULL,
  session_id INTEGER REFERENCES sessions(id),
  shown_choices TEXT,          -- 實際顯示順序（JSON list）
  round_id INTEGER REFERENCES rounds(id),
  seq INTEGER                  -- 在該輪的順序（1 起）
);
INSERT INTO "presentations" VALUES(1,1,1767232800.0,1,'["で", "が", "に"]',1,1);
INSERT INTO "presentations" VALUES(2,2,1767232800.0,1,NULL,1,2);
INSERT INTO "presentations" VALUES(3,3,1767232800.0,1,'["で", "に"]',1,3);
INSERT INTO "presentations" VALUES(4,4,1767232800.0,1,NULL,1,4);
CREATE TABLE rounds(            -- 一輪＝round start 一次排好的題目；手動 checkpoint 關閉
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id INTEGER REFERENCES sessions(id),
  started_ts REAL NOT NULL, closed_ts REAL,
  planned INTEGER NOT NULL
);
INSERT INTO "rounds" VALUES(1,1,1767232800.0,1767232800.0,4);
CREATE TABLE sessions(id INTEGER PRIMARY KEY AUTOINCREMENT, started_ts REAL, ended_ts REAL);
INSERT INTO "sessions" VALUES(1,1767232800.0,1767232800.0);
CREATE TABLE task_types(
  task TEXT PRIMARY KEY,
  skill TEXT NOT NULL CHECK(skill IN ('comprehend','produce')),
  grading TEXT NOT NULL CHECK(grading IN ('auto','auto_then_judge','judge')),
  description TEXT NOT NULL
);
INSERT INTO "task_types" VALUES('choice','comprehend','auto','選擇題：從選項選出正確的一項');
INSERT INTO "task_types" VALUES('natural_pick','comprehend','auto','哪句自然：從幾個說法選出在該情境最自然的');
INSERT INTO "task_types" VALUES('reading','comprehend','auto','讀音：看日文寫出假名讀音');
INSERT INTO "task_types" VALUES('meaning','comprehend','auto_then_judge','意思：看/聽日文說出中文意思');
INSERT INTO "task_types" VALUES('respond','produce','auto_then_judge','情境回應：在情境中用日文回應');
INSERT INTO "task_types" VALUES('translate','produce','auto_then_judge','情境翻譯：「你想說 X」用日文怎麼說');
INSERT INTO "task_types" VALUES('reorder','produce','auto_then_judge','排序構句：把片段排成自然的句子');
INSERT INTO "task_types" VALUES('cloze','produce','auto_then_judge','挖空：在句中填入缺的部分（助詞、活用等）');
CREATE TABLE unit_skills(
  unit TEXT NOT NULL REFERENCES units(unit),
  skill TEXT NOT NULL CHECK(skill IN ('comprehend','produce')),
  PRIMARY KEY(unit, skill)
);
INSERT INTO "unit_skills" VALUES('fx_de','comprehend');
INSERT INTO "unit_skills" VALUES('fx_de','produce');
INSERT INTO "unit_skills" VALUES('fx_kaikei','produce');
INSERT INTO "unit_skills" VALUES('fx_ni','comprehend');
INSERT INTO "unit_skills" VALUES('fx_seki','comprehend');
CREATE TABLE unit_state(
  unit TEXT NOT NULL REFERENCES units(unit),
  skill TEXT NOT NULL CHECK(skill IN ('comprehend','produce')),
  tier TEXT NOT NULL CHECK(tier IN ('learning','review','consolidated')),
  difficulty REAL, stability_days REAL, due_ts REAL,
  reps_success INTEGER, lapses INTEGER,
  distinct_success_days INTEGER, max_successful_gap_days INTEGER,
  success_days TEXT, last_ts REAL,
  last_fail_day INTEGER,       -- 最近一次答錯/跳過的學習日（同日之後的答對不算成功日）
  PRIMARY KEY(unit, skill)
);
INSERT INTO "unit_state" VALUES('fx_kaikei','produce','learning',5.0,0.5,1767233400.0,0,0,0,0,'[]',1767232800.0,739617);
INSERT INTO "unit_state" VALUES('fx_ni','comprehend','learning',4.5,1.5,1767362400.0,1,0,1,0,'[739617]',1767232800.0,NULL);
INSERT INTO "unit_state" VALUES('fx_seki','comprehend','learning',3.0,3.0,1767492000.0,1,0,1,0,'[739617]',1767232800.0,NULL);
INSERT INTO "unit_state" VALUES('fx_de','comprehend','learning',5.0,0.5,1767233400.0,0,0,0,0,'[]',1767232800.0,739617);
CREATE TABLE unit_stats(
  unit TEXT NOT NULL, skill TEXT NOT NULL,
  n INTEGER, n_correct INTEGER, n_incorrect INTEGER, n_skipped INTEGER,
  n_guess INTEGER, n_unsure INTEGER, n_no_evidence INTEGER, n_after_feedback_reports INTEGER,
  n_slip INTEGER, n_probe_miss INTEGER, n_unreadable INTEGER,
  last_incorrect_ts REAL, last_ts REAL, top_wrong_pick TEXT,
  PRIMARY KEY(unit, skill)
);
INSERT INTO "unit_stats" VALUES('fx_kaikei','produce',1,0,1,0,0,0,0,0,0,0,0,1767232800.0,1767232800.0,NULL);
INSERT INTO "unit_stats" VALUES('fx_ni','comprehend',1,1,0,0,0,0,0,0,0,0,0,NULL,1767232800.0,'fx_de');
INSERT INTO "unit_stats" VALUES('fx_seki','comprehend',1,1,0,0,0,0,0,0,0,0,0,NULL,1767232800.0,NULL);
INSERT INTO "unit_stats" VALUES('fx_de','comprehend',1,0,1,0,0,1,0,1,0,0,0,1767232800.0,1767232800.0,NULL);
CREATE TABLE units(
  unit TEXT PRIMARY KEY,
  kind TEXT NOT NULL CHECK(kind IN ('kana','word','phrase','grammar','other')),
  label TEXT, jp TEXT, zh TEXT,
  stage INTEGER NOT NULL DEFAULT 0,
  gist TEXT CHECK(gist IS NULL OR length(gist) <= 80)      -- 一行構式重點
);
INSERT INTO "units" VALUES('fx_de','grammar',NULL,NULL,NULL,0,'動作地點→で；存在→に');
INSERT INTO "units" VALUES('fx_kaikei','phrase','お会計お願いします','お会計お願いします','請結帳',0,NULL);
INSERT INTO "units" VALUES('fx_ni','grammar','どこにいる？','どこにいる？',NULL,0,NULL);
INSERT INTO "units" VALUES('fx_seki','word','席','席','位子',0,NULL);
CREATE INDEX idx_items_unit ON items(unit);
CREATE INDEX idx_items_task ON items(task);
CREATE INDEX idx_presentations_item ON presentations(item_id, ts);
CREATE INDEX idx_presentations_round ON presentations(round_id, seq);
CREATE INDEX idx_attempts_unit ON attempts(unit, ts);
CREATE INDEX idx_attempts_item ON attempts(item_id);
CREATE INDEX idx_attempts_day ON attempts(learn_day);
CREATE INDEX idx_attempts_session ON attempts(session_id);
CREATE INDEX idx_attempts_outcome ON attempts(outcome);
CREATE INDEX idx_attempts_picked ON attempts(picked_unit);
CREATE INDEX idx_reports_attempt ON attempt_reports(attempt_id);
CREATE INDEX idx_encounters_unit ON encounters(unit);
CREATE INDEX idx_tags_tag ON attempt_tags(tag);
CREATE INDEX idx_unit_state_due ON unit_state(due_ts);
CREATE INDEX idx_confusion_members_unit ON confusion_members(unit);
CREATE INDEX idx_confusions_kind ON confusions(kind);
CREATE INDEX idx_confusions_last_seen ON confusions(last_seen);
CREATE VIEW v_attempt_effective AS 
SELECT a.id, a.item_id, a.unit, a.presentation_id, a.ts, a.learn_day, a.session_id,
  COALESCE((SELECT r.outcome FROM attempt_reports r WHERE r.attempt_id=a.id AND r.outcome IS NOT NULL
     ORDER BY r.id DESC LIMIT 1), a.outcome) AS outcome,
  a.outcome AS recorded_outcome, a.answer_mode, a.user_answer, a.picked_text, a.picked_unit, a.grade_result, a.note,
  i.key AS item_key, i.task AS task, t.skill AS skill,
  NULLIF((SELECT r.confidence FROM attempt_reports r WHERE r.attempt_id=a.id AND r.confidence IS NOT NULL
     ORDER BY r.id DESC LIMIT 1), 'none') AS confidence,
  NULLIF((SELECT r.basis FROM attempt_reports r WHERE r.attempt_id=a.id AND r.basis IS NOT NULL
     ORDER BY r.id DESC LIMIT 1), 'none') AS basis,
  NULLIF((SELECT r.miss FROM attempt_reports r WHERE r.attempt_id=a.id AND r.miss IS NOT NULL
     ORDER BY r.id DESC LIMIT 1), 'none') AS miss,
  EXISTS(SELECT 1 FROM attempt_reports r WHERE r.attempt_id=a.id AND r.phase='after_feedback') AS has_after_feedback,
  EXISTS(SELECT 1 FROM attempt_reports r WHERE r.attempt_id=a.id AND r.outcome IS NOT NULL) AS regraded,
  (SELECT group_concat(g.tag, ',') FROM attempt_tags g WHERE g.attempt_id=a.id) AS tags,
  i.probe AS probe, p.round_id AS round_id, p.seq AS seq
FROM attempts a JOIN items i ON i.id=a.item_id JOIN task_types t ON t.task=i.task
  LEFT JOIN presentations p ON p.id=a.presentation_id;
CREATE VIEW v_unit_status AS 
SELECT u.unit, u.kind, u.stage, u.gist,
  (SELECT group_concat(k.skill, ',') FROM unit_skills k WHERE k.unit=u.unit) AS skills,
  EXISTS(SELECT 1 FROM items i WHERE i.unit=u.unit AND i.retired IS NULL) AS active,
  CASE
    WHEN NOT EXISTS(SELECT 1 FROM unit_state s WHERE s.unit=u.unit) THEN 'new'
    WHEN NOT EXISTS(SELECT 1 FROM unit_skills k LEFT JOIN unit_state s ON s.unit=k.unit AND s.skill=k.skill
                    WHERE k.unit=u.unit AND COALESCE(s.tier,'new')!='consolidated') THEN 'consolidated'
    WHEN EXISTS(SELECT 1 FROM unit_state s WHERE s.unit=u.unit AND s.tier='learning') THEN 'learning'
    ELSE 'review'
  END AS status
FROM units u;
CREATE VIEW v_schedule AS 
SELECT s.unit, s.skill, s.tier, s.stability_days, s.difficulty, s.lapses, s.reps_success,
  s.distinct_success_days, s.max_successful_gap_days, s.due_ts,
  datetime(s.due_ts,'unixepoch','localtime') AS due_at, datetime(s.last_ts,'unixepoch','localtime') AS last_at
FROM unit_state s;
CREATE VIEW v_item_progress AS 
SELECT i.id AS item_id, i.key, i.unit, i.task, t.skill, i.retired, i.scenario,
  (SELECT COUNT(*) FROM presentations p WHERE p.item_id=i.id) AS n_shown,
  (SELECT COUNT(*) FROM attempts a WHERE a.item_id=i.id) AS n_attempts,
  (SELECT COUNT(*) FROM attempts a WHERE a.item_id=i.id AND a.outcome='correct') AS n_correct,
  (SELECT COUNT(DISTINCT a.learn_day) FROM attempts a WHERE a.item_id=i.id AND a.outcome='correct') AS n_correct_days,
  (SELECT MAX(a.ts) FROM attempts a WHERE a.item_id=i.id) AS last_ts
FROM items i JOIN task_types t ON t.task=i.task;
CREATE VIEW v_recent_errors AS 
SELECT e.id AS attempt_id, datetime(e.ts,'unixepoch','localtime') AS at, e.learn_day, e.item_key, e.unit, e.task,
  e.skill, i.jp, i.zh, e.user_answer, e.picked_text, e.picked_unit, e.outcome, e.confidence, e.basis, e.tags, e.note
FROM v_attempt_effective e JOIN items i ON i.id=e.item_id WHERE e.outcome!='correct';
CREATE VIEW v_distractor_picks AS 
SELECT unit, picked_unit, COUNT(*) AS n, MAX(ts) AS last_ts
FROM attempts WHERE picked_unit IS NOT NULL AND picked_unit!=unit GROUP BY unit, picked_unit;
CREATE VIEW v_unseen_items AS 
SELECT i.id AS item_id, i.key, i.unit, i.task, t.skill, i.source, i.stage
FROM items i JOIN task_types t ON t.task=i.task
WHERE i.retired IS NULL AND NOT EXISTS(SELECT 1 FROM attempts a WHERE a.item_id=i.id);
CREATE VIEW v_rounds AS 
SELECT r.id, r.session_id, r.started_ts, r.closed_ts, r.planned,
  (SELECT COUNT(*) FROM presentations p JOIN attempts a ON a.presentation_id=p.id WHERE p.round_id=r.id) AS recorded,
  (SELECT MIN(p.seq) FROM presentations p WHERE p.round_id=r.id
     AND NOT EXISTS(SELECT 1 FROM attempts a WHERE a.presentation_id=p.id)) AS next_seq
FROM rounds r;
CREATE VIEW v_basis_accuracy AS 
SELECT task, skill, COALESCE(confidence,'unreported') AS confidence, COALESCE(basis,'unreported') AS basis,
  COUNT(*) AS n, SUM(outcome='correct') AS n_correct
FROM v_attempt_effective GROUP BY 1,2,3,4;
CREATE VIEW v_tag_counts AS 
SELECT g.tag, e.unit, e.outcome, COUNT(*) AS n, MAX(e.ts) AS last_ts
FROM attempt_tags g JOIN v_attempt_effective e ON e.id=g.attempt_id GROUP BY g.tag, e.unit, e.outcome;
CREATE VIEW v_comprehend_vs_produce AS 
SELECT u.unit, c.tier AS comp_tier, c.stability_days AS comp_S, p.tier AS prod_tier, p.stability_days AS prod_S,
  sc.n AS comp_n, sc.n_correct AS comp_ok, sp.n AS prod_n, sp.n_correct AS prod_ok
FROM units u
JOIN unit_skills k1 ON k1.unit=u.unit AND k1.skill='comprehend'
JOIN unit_skills k2 ON k2.unit=u.unit AND k2.skill='produce'
LEFT JOIN unit_state c ON c.unit=u.unit AND c.skill='comprehend'
LEFT JOIN unit_state p ON p.unit=u.unit AND p.skill='produce'
LEFT JOIN unit_stats sc ON sc.unit=u.unit AND sc.skill='comprehend'
LEFT JOIN unit_stats sp ON sp.unit=u.unit AND sp.skill='produce';
CREATE VIEW v_variants_needed AS 
SELECT p.unit, p.skill, COUNT(*) AS n_items, group_concat(p.key, ',') AS keys,
  group_concat(p.scenario, ' / ') AS scenarios
FROM v_item_progress p LEFT JOIN unit_state s ON s.unit=p.unit AND s.skill=p.skill
WHERE p.retired IS NULL AND COALESCE(s.tier,'new')!='consolidated'
GROUP BY p.unit, p.skill HAVING MIN(p.n_correct_days) >= 2;
CREATE VIEW v_skill_gaps AS 
SELECT k.unit, k.skill FROM unit_skills k
WHERE NOT EXISTS(SELECT 1 FROM items i JOIN task_types t ON t.task=i.task
                 WHERE i.unit=k.unit AND t.skill=k.skill AND i.retired IS NULL)
  AND EXISTS(SELECT 1 FROM items i WHERE i.unit=k.unit AND i.retired IS NULL);
CREATE VIEW v_encounters AS 
SELECT e.id, e.term, e.reading, e.zh, e.kind, e.seen_count, e.first_seen, e.last_seen, e.unit, e.note,
  CASE WHEN e.unit IS NULL THEN 'open' ELSE 'linked' END AS status,
  v.status AS unit_status,
  (SELECT COUNT(*) FROM encounter_attempts x JOIN attempts a ON a.id=x.attempt_id JOIN items i ON i.id=a.item_id
     WHERE x.encounter_id=e.id AND i.probe=e.term) AS n_as_probe,
  (SELECT COUNT(*) FROM encounter_attempts x WHERE x.encounter_id=e.id AND x.location='answer') AS n_wanted,
  (SELECT group_concat(x.attempt_id || ':' || x.location, ',') FROM encounter_attempts x
     WHERE x.encounter_id=e.id) AS attempts
FROM encounters e LEFT JOIN v_unit_status v ON v.unit=e.unit;
CREATE VIEW v_parked AS 
SELECT i.id AS item_id, i.key, i.unit, i.task, substr(i.retired, 8) AS reason,
  (SELECT group_concat(e.term || '→' || COALESCE(e.unit, '-') || '(' || COALESCE(v.status, 'open') || ')', ', ')
     FROM encounters e JOIN encounter_attempts x ON x.encounter_id=e.id JOIN attempts a ON a.id=x.attempt_id
     LEFT JOIN v_unit_status v ON v.unit=e.unit WHERE a.item_id=i.id) AS encounters
FROM items i WHERE i.retired LIKE 'parked:%';
CREATE VIEW v_miss_reasons AS 
SELECT unit, skill, task, miss, COUNT(*) AS n, MAX(ts) AS last_ts
FROM v_attempt_effective WHERE miss IS NOT NULL AND outcome!='correct' GROUP BY unit, skill, task, miss;
CREATE VIEW confusion_status AS 
SELECT c.id AS id,
  CASE
    WHEN c.merged_into IS NOT NULL THEN 'merged'
    WHEN c.dropped_at IS NOT NULL THEN 'dropped'
    WHEN c.taught_at IS NULL THEN 'observed'
    WHEN EXISTS(SELECT 1 FROM confusion_members m LEFT JOIN v_unit_status v ON v.unit=m.unit
                WHERE m.confusion_id=c.id AND COALESCE(v.status,'new')!='consolidated') THEN 'drilling'
    WHEN NOT EXISTS(SELECT 1 FROM confusion_members m WHERE m.confusion_id=c.id) THEN 'drilling'
    ELSE 'resolved'
  END AS status
FROM confusions c;
DELETE FROM "sqlite_sequence";
INSERT INTO "sqlite_sequence" VALUES('items',4);
INSERT INTO "sqlite_sequence" VALUES('sessions',1);
INSERT INTO "sqlite_sequence" VALUES('rounds',1);
INSERT INTO "sqlite_sequence" VALUES('presentations',4);
INSERT INTO "sqlite_sequence" VALUES('attempts',4);
INSERT INTO "sqlite_sequence" VALUES('attempt_reports',2);
INSERT INTO "sqlite_sequence" VALUES('encounters',1);
INSERT INTO "sqlite_sequence" VALUES('confusions',1);
INSERT INTO "sqlite_sequence" VALUES('item_edits',1);
INSERT INTO "sqlite_sequence" VALUES('checkpoints',1);
COMMIT;
