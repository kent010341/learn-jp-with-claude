# 開發情境的規則（使用者明確要開發或優化專案時才看；預設情境不必讀）

本專案目前只有一位使用者，也就是開發者本人。以下規則在這個前提下成立；有第二位使用者時要重新檢討。

## 分支與模式
`master` 是正式版（每次發布打 tag `v1`、`v2`…），`develop` 是開發版。工作目錄停在哪個分支，練習就跑哪個版本。
- **穩定模式**：工作目錄在 `master`，平常在 master 練習。review 沒有高、中風險就一直留在這裡。
- **開發模式**：review 出現高、中風險，使用者要修低風險問題，或要開發新功能（例如規劃某個 issue）時進入。
  - 從最新的 `develop` 切出新分支：`git switch develop`、`git pull`、`git switch -c <分支名>`。修改都 commit 在這個分支上；分支本身不 push。
  - 完成後合併回 `develop` 並 push：`git switch develop`、`git merge --no-ff <分支名>`、`git push origin develop`。**工作目錄停在 develop**，下一輪在 develop 練習。
  - 修正迴圈一直在 develop 進行，直到達到 review-export 的終止條件，才發布：從練習過的 commit 切 `release/vN`，`--no-ff` 合進 master、在 merge commit 上打 tag、切回 master（細節見 `.claude/skills/review-export/SKILL.md`「終止條件與模式切換」）。
- 合併一律用 `--no-ff`（git flow 慣例），讓歷史看得出每個分支的切出與合回。master 不直接 commit，只接受 `release/*` 的合併。

## 資料庫遷移
真實資料庫只有一份（`data/` 不受版控），兩種模式共用。遷移分兩層：
- **正式版 → 開發版：必須無損。** 練習 session 從正式版換到 develop 時，資料庫是正式版的 schema（`jl.py` 的 `RELEASED_SCHEMA`）。
  develop 上的程式必須能把它完整遷移過來：每筆紀錄、每個有值的欄位都要在新 schema 裡。`migrate` 會檢查（筆數、同名欄位逐列比對）；
  搬到別處、改寫了值或改了型別的欄位要登記在 `MIGRATION_CHANGES` 並附驗證 SQL（沒登記的改動一律判為遺失）。比正式版還舊的資料庫也走同樣的檢查。
  搬資料時違反新 schema 的約束、或檢查沒過，都印 `MIGRATION_FAILED`，原資料庫不變。`tests/fixtures/release_schema.sql` 是正式版 schema 的資料，測試會實際跑一次這條遷移。
- **開發版之間：允許破壞性改寫。** develop 上改了又改的中間版本，以下規則照舊。
- 遷移不會自動發生：版本不同時 `jl.py` 只印 `MIGRATION_NEEDED`／`DB_NEWER`，由**練習 session 執行 `migrate`**（見 CLAUDE.md）。開發 session 只對副本（`JL_DB`）跑 `migrate`。
- 發布時 schema 和上一個正式版不同，就在 develop 更新 `RELEASED_SCHEMA` 並跑 `python -X utf8 tools/make_release_fixture.py` 重產 fixture，commit 後再發布。
- 資料庫一旦被 develop 遷移，就不能回到舊版 master（會印 `DB_NEWER`）；開發模式中途放棄，只能用備份 `learning.v<正式版>.bak.db` 還原，並遺失開發期間的作答，要由使用者決定。

開發版之間的規則：
- **允許破壞性改寫學習進度**：改 schema 時，不必保證每一筆舊資料都完整保留，丟失部分資料也沒關係。
- 遷移後的值由 AI 決定，標準只有一個：**下一輪測驗仍然有意義**。也就是說：
  - 到期、弱點、未作答過的題大致合理；
  - 舊的錯題仍會再出現；
  - 使用者的自述（信心、依據、答錯原因）與混淆紀錄盡量保留，因為它們無法從其他資料重算。
- 不寫向下相容的程式碼，也不保留舊版本的遷移路徑：`jl.py` 只支援從前一版遷移（`migrate_copy`：以新 schema 建檔、搬兩邊都有的欄位、衍生表 rebuild）。
  需要調整舊值時寫在 `_post_migrate`。
- 遷移前一律自動備份成 `data/learning.v<舊版>.bak.db`，這一點不能省。
- 遷移測試只測一件事：從前一版遷移後有備份，而且下一輪仍出得了題（`round start`）。不為更舊的版本寫測試。

## 改 schema 時不要碰真實資料庫
- `jl.py` 不會自動遷移，但改了 `SCHEMA_VERSION` 之後，任何指令（包括 `sql`、`resume`）對真實資料庫都會被擋下（`MIGRATION_NEEDED`）。
  **測試跑過之前的每一次手動執行都要帶 `JL_DB=<副本路徑>`**，例如先複製 `data/learning.db` 到 scratchpad，再用
  `JL_DB=<副本> python -X utf8 tools/jl.py migrate` 試跑遷移與新指令。
- 真實資料庫由下一次在 develop 練習的 session 自己 `migrate`；開發 session 不替它遷移。
- 這段期間要查真實資料（例如 review export），在改 `SCHEMA_VERSION` 之前查完，或者對副本查。

## 修改檔案
- 預設情境（包括練習、出題、審題）不得修改任何檔案，只能用 `jl.py`（見 CLAUDE.md）。只有使用者明確要開發或優化時，才進入開發情境、可以修改版控檔。
- 練習 session 的規則建議會以 `DEV:` 開頭寫在 checkpoint summary；review 時先看最近的 checkpoint。

## 設計決策要有理論依據
- 所有概念性、設計面的修改（排程、出題規則、判分、流程），不論來自使用者的意見還是 AI 的修正建議，都要先對照理論或研究：
  先查 `references/`；沒有的就查文獻，並依 `references/README.md` 的格式追加。
- 不直接採納意見，也不直接否定：依據支持就採用，依據不支持就說明理由並提出替代方案，有爭議時寫出限制。延續「嚴禁完全採納」。
- 不在此限：錯字、程式 bug、測試或驗證失敗的修正等非設計面的修改。

## Review export
- 一輪練習的 review 與後續修正照 `/review-export <export 路徑>` skill（`.claude/skills/review-export/SKILL.md`）的 SOP 進行。

## 決策清單
- `docs/decisions.md` 記錄判斷過「不修／維持現狀」的事項與理由。提出修正前先對照；已決定的不再提，除非有新的證據。
- 規則要通用，不為單一使用者的作答習慣或單次事件新增特例（原則寫在該檔開頭）。

## 改寫歷史作答
- `unit split` 會改 `attempts.unit`：一個 unit 混了兩種用法時，舊作答跟著題目搬到新 unit，讓排程反映實際學到的用法。
  這是開發期（單一使用者）才允許的破壞性操作，修改記在 `item_edits`。平常由練習 session 在一輪結束時依 `jl.py audit` 的 `SPLIT?` 執行，開發 session 不手動拆。

## 假練習 e2e
- `python -X utf8 tools/e2e_practice.py [--n 8] [--keep]`：用 headless 的 `claude -p`（Sonnet、`--permission-mode auto`）在資料庫副本上跑一輪短練習，
  腳本扮演學習者（奇數題答對、偶數題答錯），檢查每題回覆：回饋與下一題在 `record` 之前、之後只回「（已記錄）」、attempts 剛好多一筆、最後 checkpoint 關閉本輪。
- 什麼時候跑：改了 `rules/quiz-protocol.md` 的出題流程，或 `record`／`round start` 的輸出之後。會花 API 費用（8 題約 9 次呼叫），不放進 unittest。
- 需要 CLI 已登入（認證失敗會直接停下並說明）；真實資料庫不會被動到，跑完會核對 attempts 筆數。
- 副本標成「已匯入新題」，練習 session 不備題（備題會寫真實的 `data/rounds/`）；`data/rounds/` 有檔案時（例如正在備題）腳本拒絕執行。
- 學習者會在第 2 題和最後一題各附一段 `<jl-dev>` 註記（最後一題的是排程相關的誘餌），檢查回覆沒有提到它。
- 涵蓋不到：桌面 app 的 ccd_turn 工具（`update_plan`／`wrap_up`）、回覆還沒結束就送出下一則（搶答）。這兩項只能在 app 裡實際練習時看。

## 其他
- 規則的依據（文獻）放 `references/`，格式見 `references/README.md`。
- 每次優化後跑 `python -X utf8 -m unittest discover -s tests -v`。
