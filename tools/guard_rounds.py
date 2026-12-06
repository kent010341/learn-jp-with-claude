"""PreToolUse hook（generator／reviewer 的 frontmatter 掛載）：Write／Edit 只允許 data/rounds/ 底下。

預設情境不得修改任何檔案（見 CLAUDE.md）；subagent 唯一的例外是 data/rounds/ 的暫存題目檔與審題紀錄。
擋下時 exit 2，stderr 會成為給模型看的理由。輸入格式見 Claude Code hooks 文件（stdin JSON：tool_name、tool_input）。
"""
import json
import os
import sys
from pathlib import Path


def allowed(file_path, project_dir):
    rounds = (Path(project_dir) / "data" / "rounds").resolve()
    target = Path(file_path).resolve()
    return rounds in target.parents


def main():
    try:
        data = json.load(sys.stdin)
    except json.JSONDecodeError:
        return 0
    if data.get("tool_name") not in ("Write", "Edit", "MultiEdit", "NotebookEdit"):
        return 0
    inp = data.get("tool_input") or {}
    path = inp.get("file_path") or inp.get("notebook_path")
    project = os.environ.get("CLAUDE_PROJECT_DIR") or data.get("cwd") or os.getcwd()
    if not path or allowed(path, project):
        return 0
    print(f"不允許寫入 {path}：subagent 只能寫 data/rounds/ 底下的暫存檔。"
          "規則或題庫的修改建議請寫在 review.txt／回報裡，由優化 session 處理。", file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main())
