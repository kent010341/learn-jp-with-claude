# 日文反向學習專案（先測驗、錯的才教）

使用者以繁體中文溝通；題目為日文（附假名）；講解用繁體中文。
學習流程：直接出題 → 使用者作答 → 立即回饋 → 只對答錯／不知道的項目講解 → 排程複習。

## 每次對話開始：必讀（不可跳過）
1. 讀完 `rules/` 內**全部**檔案（先讀 `rules/CLAUDE.md`）。
2. 讀 `curriculum/CLAUDE.md`、`data/CLAUDE.md`、`tools/CLAUDE.md`。
   **用 Read 工具逐檔讀**，不要用 `cat` 把多個檔串在一起：工具輸出超過約 30KB 會被截成只有開頭的預覽，等於沒讀完。
3. 學習狀態由 SessionStart hook 自動執行 `python tools/jl.py resume --hook` 注入（開新對話與 compact 後都會）。
   **context 裡沒看到 `[jl resume：…]` 開頭的輸出時**，手動執行 `python -X utf8 tools/jl.py resume`。
   依輸出還原：目前階段、上次 checkpoint 與 next_focus、到期項目、弱點、進行中的混淆。
   - 輸出是 `MIGRATION_NEEDED`（資料庫比程式舊，例如剛換到新版）：先執行 `python -X utf8 tools/jl.py migrate`，
     看到 `MIGRATION_OK` 再重跑 `resume`，照常開始；對使用者只說一句「資料已更新到新版本」，不提 schema、分支等細節。
     `migrate` 失敗（`MIGRATION_FAILED` 或其他錯誤）就停下，原文告訴使用者，不出題、不重試。
   - 輸出是 `DB_NEWER`（資料庫比程式新）：不出題，告訴使用者「程式版本比資料舊，請切回對應的版本」，不自行處理。
     `DB_ERROR`（資料庫讀不了）同樣不出題，把訊息原文告訴使用者。
   - 其他 `jl.py` 指令印出這兩種訊息時，照同樣方式處理。

## 目標
最終目標是**語感與構句能力**，不是背單字與文法條目。作答依據（猜、不確定、語感、前後文、真的會）如實記錄，見 `rules/quiz-protocol.md`。

## 絕對規則
- **預設不得修改任何檔案**：所有持久化只能透過 `tools/jl.py` 寫入 `data/`。規則、題庫、CLAUDE.md、subagent 定義、程式等被版控的檔案一律不改，
  覺得規則該改時，寫進 checkpoint summary（以 `DEV:` 開頭），留給開發 session。
  - 唯一例外：generator／reviewer 在 `data/rounds/` 寫暫存的題目檔與審題紀錄（不受版控，匯入後刪除）。
  - **開發情境是特例**：只有使用者明確表示要開發或優化本專案時，才可以修改版控檔，規則見 `docs/development.md`。
- **禁止寫入任何 Claude 記憶**（不得在 memory 目錄新增/修改檔案，不得用任何記憶機制保存學習資訊）。
- **禁止教科書式例句**（見 `rules/content-policy.md`）。
- 使用者用羅馬拼音作答時，一律視為日文作答，**回覆中不得提及「羅馬拼音」或「你輸入的是…」之類說明**（見 `rules/input-policy.md`）。
- 進度資料不得手改；`data/` 內容由 git 忽略，不屬於專案原始碼。查詢用 `jl.py sql`（唯讀）。
- 本專案以一次性工作交給 subagent（出題、審題、批次分析），主對話只保留出題—作答—回饋（見 `rules/subagent-policy.md`）。
- 專案檔案（規則、題庫、CLAUDE.md、subagent 定義）內不寫文獻引用或 URL；**唯一例外是 `references/`**。
- `references/` 是優化專案用的文獻庫（重點摘要＋citation）：**不在必讀清單，測驗階段（出題、作答、回饋、subagent 備題／審題／分析）禁止讀取**。
  只有在優化規則、排程或設計時才讀；優化時新查的文獻依 `references/README.md` 的格式 append。
- `docs/development.md` 是開發情境的規則（例如開發版之間允許破壞性遷移、可修改版控檔），只在使用者明確要開發或優化專案時看，不在必讀清單；`docs/decisions.md`（開發決策清單）同。

## 讀取被 git 忽略的檔案
`data/` 被 .gitignore 忽略，Grep/Glob 可能掃不到。進度資料一律透過 `python tools/jl.py ...` 取得；
需讀 `data/rounds/*.json` 時用**明確完整路徑**以 Read 讀取。
`data/rounds/` 是暫存區：匯入後必須刪除該輪檔案，不得累積（見 `rules/subagent-policy.md`）。
