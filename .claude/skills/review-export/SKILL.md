---
name: review-export
description: 開發用：review 一輪練習的 export，必要時接著修正。只在使用者輸入 /review-export 時使用。
argument-hint: <export 檔路徑>
disable-model-invocation: true
---

# 單輪練習 review（開發 SOP）

使用這個 skill 就是開發情境：規則以 `docs/development.md` 為準，先讀完它。

## 參數
export 檔路徑：`$ARGUMENTS`

**沒有參數時不執行**：只回一行「請附上 export 檔路徑，例如 `/review-export ../export_20261201.txt`」，然後停止，不讀檔、不查資料庫。

## 階段一：review（只報告，不改任何檔案）
1. **讀 export**（用 Read）。先抽出使用者的開發註記：`<jl-dev>` … `</jl-dev>`，以及舊寫法「以下備註…dev 才能看」。每一條都要在報告中回應。
2. **找出練習 session 的完整紀錄**：在 `~/.claude/projects/` 底下本專案的資料夾，用 Grep 搜 export 裡一句獨特的日文或中文，找到對應的 `<session>.jsonl`。
   畫面文字會被 app 收合或摘要，工具順序與輸出以 jsonl 為準。找不到時在報告中說明，只依 export 判斷。核對：
   - 每題的順序：回饋與下一題的文字 → `record` →「（已記錄）」；有沒有被要求補輸出（no visible output）。
   - 每題有沒有呼叫 `update_plan`／`wrap_up`（只有最後一題可以）。
   - 最後一題的順序：`record` → `audit` → `checkpoint` → 一段回饋＋報告，中間沒有文字。
   - 有沒有寫入 `data/rounds/` 以外的檔案（另跑 `git status` 確認版控檔沒有被改）；`data/rounds/` 有沒有留下暫存檔。
   - 給使用者看的文字有沒有英文句子、開發用語（checkpoint、audit、DEV、開發註記）或提到 `<jl-dev>`。
   - subagent（generator／reviewer）的退回與重做、hook 有沒有擋下寫入。
3. **查資料庫**（只用 `jl.py`，`sql` 唯讀）：
   - 本輪作答：`v_attempt_effective` 依 `round_id`／`seq`，核對判分、tags、自述是否和對話一致。
   - 最近的 checkpoint summary 與 next_focus，尤其 `DEV:` 開頭的建議。
   - `audit` 現況：上一輪的候選是否處理掉、有沒有新的。
   - 排程是否合理：`due`、`weak`、`unit show`，答對的間隔有沒有拉長，答錯的有沒有很快再出現。
4. **核對上一輪的「下輪驗證」**：用 `git log` 找最近一次訊息含「下輪驗證：」的 commit，逐項判定 通過／失敗／本輪沒涵蓋到。
5. **輸出報告**，依以下順序，用繁體中文：
   1. 使用者註記：每條註記的回應。
   2. 下輪驗證：上一輪清單逐項的結果。
   3. 問題：現象、證據（jsonl 或資料庫的哪裡）、根源。分成流程／判分與資料／出題內容／排程。
   4. 練習 session 的 `DEV:` 建議：逐條評估，不直接採納。
   5. 修正建議：每條標出屬於設計面（要查理論依據）或非設計面（bug、錯字），以及要不要跑 e2e。
   沒有問題的類別寫「無」，不要為了改而硬找問題。
   列問題與修正建議前先對照 `docs/decisions.md`：已決定不修的事項不再列為問題，除非有新的證據（要寫出新證據是什麼）。

使用者在階段一否決某項建議、或決定維持現狀時，把它（連同理由）加進 `docs/decisions.md`，在階段二一起 commit。

報告完就停止，等使用者決定要修哪些。使用者只要 review 時，不進入階段二。

## 階段二：修正（使用者同意後）
1. 範圍較大或有疑問時先進 plan mode 和使用者討論。開始改檔前從最新的 `develop` 切出新分支（`docs/development.md`「分支」）。
   **plan 審查**：plan（或修正建議清單）寫好、實作之前，用 subagent 呼叫 `overfit-review:goodhart-plan-check` 審查，依結果修訂後再請使用者確認，並在回覆中說明改了什麼。
   沒安裝這個 skill（不在可用 skill 清單）時，改請 subagent 用同樣的目的自己審：逐項判定每個修正是通用的、只讓眼前個案過關、只改量尺，還是為單次失誤立規則，並給通用化方向。
   連這樣都做不到就跳過，在給使用者的報告中說明。
2. 設計面的修改先對照理論（`docs/development.md`「設計決策要有理論依據」）。
3. 實作。改 schema 時依「改 schema 時不要碰真實資料庫」。資料問題要修根源，讓練習 session 透過 `audit` 自己處理，不手動修資料。
4. 跑 unittest；改到出題流程、`record`／`round start` 的輸出時跑 e2e（`docs/development.md`「假練習 e2e」）。
   **holdout 測試**：接著用 subagent 呼叫 `overfit-review:goodhart-holdout-test` 測試修正（交代修正要解決的機制，不只個案；請它也測不該受影響的鄰近情況）。
   沒安裝這個 skill 時，改請 subagent 用同樣的目的自己測：自己產生主對話沒看過的同類與鄰近案例，只回報失敗類型與原因，不列案例。連這樣都做不到就跳過，在最終報告中說明。
   失敗就修正再重測；unittest、e2e、holdout 合計的測試和修正循環最多 3 次。
5. 有 schema 變更時，測試通過後才遷移真實資料庫，並核對筆數。
6. **備題**：測試通過（有 schema 變更時則是真實資料庫遷移完）後，照 `rules/quiz-protocol.md`「回合結構」的備題與
   `rules/subagent-policy.md`「呼叫規範」把未作答題補到一輪，讓下次練習一開始就能直接出題。generator／reviewer 在背景跑，和第 7 步沒有先後關係。
   和練習 session 的差別只有：匯入後不 `round start`、不做 checkpoint；原本要寫進 checkpoint 的（reviewer 的規則建議、剔除題要練的點）列在給使用者的最終報告。
7. commit 後合併回 `develop` 並 push `develop`；分支本身不 push（`docs/development.md`「分支」）。commit 訊息的本文最後附上：
   ```
   下輪驗證：
   - <下一輪練習要確認的行為>
   ```
   下一次執行階段一時，第 4 步會讀這一段。
