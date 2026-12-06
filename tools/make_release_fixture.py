"""產生正式版 schema 的測試 fixture：tests/fixtures/release_schema.sql。

發布（develop → master、打 tag）時，如果 SCHEMA_VERSION 和上一個正式版不同，就更新 jl.py 的 RELEASED_SCHEMA 並重跑這支：
    python -X utf8 tools/make_release_fixture.py
它用暫存資料庫與一份小種子，透過 jl.py 指令把每張非衍生表都寫進資料（含 NULL、日文、多筆），再 dump 成 SQL。
之後 develop 改 schema 時，tests 會用這份 fixture 檢查「從正式版遷移無損」。不碰真實進度。
"""
import json
import os
import sqlite3
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
JL = ROOT / "tools" / "jl.py"
OUT = ROOT / "tests" / "fixtures" / "release_schema.sql"

SEED = {
    "round_id": "fx", "stage": 0,
    "units": [{"unit": "fx_de", "kind": "grammar", "gist": "動作地點→で；存在→に", "skills": ["comprehend", "produce"]}],
    "items": [
        {"key": "fx_choice", "unit": "fx_de", "task": "choice", "prompt": "公園（　）遊ぶ",
         "choices": ["で", {"text": "に", "unit": "fx_ni"}, "が"], "answers": ["で"], "jp": "公園で遊ぶ",
         "reading": "こうえんであそぶ", "zh": "在公園玩", "scenario": "LINE 約朋友", "probe": "遊ぶ"},
        {"key": "fx_free", "unit": "fx_kaikei", "kind": "phrase", "task": "translate", "prompt": "請結帳",
         "answers": ["お会計お願いします"], "jp": "お会計お願いします", "judge": "考點：お会計＋お願いします",
         "zh": "請結帳", "scenario": "居酒屋"},
        {"key": "fx_ni", "unit": "fx_ni", "kind": "grammar", "task": "choice", "prompt": "どこ（　）いる？",
         "choices": ["に", {"text": "で", "unit": "fx_de"}], "answers": ["に"], "jp": "どこにいる？", "scenario": "LINE"},
        {"key": "fx_word", "unit": "fx_seki", "kind": "word", "task": "meaning", "prompt": "席",
         "answers": ["位子"], "jp": "席", "zh": "位子", "scenario": "電影院"},
    ],
}


def main():
    with tempfile.TemporaryDirectory() as d:
        d = Path(d)
        (d / "seed").mkdir()
        (d / "seed" / "fx.json").write_text(json.dumps(SEED, ensure_ascii=False), encoding="utf-8")
        db = d / "learning.db"
        env = dict(os.environ, JL_DB=str(db), JL_SEED=str(d / "seed"), PYTHONIOENCODING="utf-8")
        env.pop("JL_RELEASED_SCHEMA", None)

        def jl(*a, stdin=None, now="2026-01-01T10:00"):
            r = subprocess.run([sys.executable, "-X", "utf8", str(JL), *map(str, a)], input=stdin, text=True,
                               encoding="utf-8", capture_output=True, env=dict(env, JL_NOW=now))
            if r.returncode:
                raise SystemExit(f"jl.py {' '.join(map(str, a))} 失敗：\n{r.stdout}{r.stderr}")
            return r.stdout

        jl("init")
        jl("stage", "0")
        out = jl("round", "start", "--new-round", "-n", "4")
        keys = [ln.split()[1] for ln in out.splitlines() if ln.strip().startswith("[") and "  " in ln and "]" in ln
                and ln.strip()[1].isdigit()][:4]
        answers = {"fx_choice": ("B", "incorrect", ["particle"]), "fx_free": ("お会計ください", "incorrect", ["unnatural"]),
                   "fx_ni": ("A", "correct", []), "fx_word": ("位子", "correct", [])}
        for seq, key in enumerate(keys, 1):
            ans, outcome, tags = answers[key]
            entry = {"seq": seq, "answer": ans, "outcome": outcome, "tags": tags}
            if seq == 1:
                entry.update(note="選了 に（混淆）", confidence="unsure",
                             seen=[{"term": "遊ぶ", "kind": "word", "where": "prompt", "reading": "あそぶ", "zh": "玩"}])
            jl("record", stdin=json.dumps([entry], ensure_ascii=False))
        jl("report", "--attempt", "1", "--note", "問：為什麼不是 に", "--basis", "intuition")
        jl("confusion", "add", "--label", "で vs に", "--kind", "particle", "--axis", "usage",
           "--gist", "做動作→で；存在→に", "--members", "fx_de", "fx_ni", "--attempt", "1")
        jl("item", "edit", "fx_free", "--add-answer", "お勘定お願いします")
        jl("checkpoint", "--summary", "fixture 第一輪", "--next", "で／に 對比")

        con = sqlite3.connect(db)
        empty = [t for (t,) in con.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'")
                 if not con.execute(f"SELECT count(*) FROM {t}").fetchone()[0]]
        version = con.execute("SELECT value FROM meta WHERE key='schema_version'").fetchone()[0]
        dump = "\n".join(con.iterdump())
        con.close()

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(f"-- 正式版 schema v{version} 的 fixture（tools/make_release_fixture.py 產生，不要手改）\n{dump}\n",
                   encoding="utf-8")
    print(f"寫入 {OUT.relative_to(ROOT)}（schema v{version}）")
    if empty:
        print("沒有資料的表：" + "、".join(empty))


if __name__ == "__main__":
    main()
