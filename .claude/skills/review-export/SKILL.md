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
   畫面文字會被 app 收合或摘要，工具順序與輸出以 jsonl 為準。找不到時在報告中說明，只依 export 判斷。
   **先判定「練習的版本」**：jsonl 每筆的 `gitBranch` 是練習時的分支，commit 是那個分支在練習開始時間的 HEAD（`git log <分支> --before=<開始時間> -1`）。
   第 6 步的模式判定與發布都以這個版本為準。判定不了（分支已刪、歷史改寫、jsonl 找不到）時，報告寫明，這一輪不發布，由使用者決定。核對：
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
   6. 模式判定：練習的版本（分支＋commit）、各風險等級的問題數、依「終止條件與模式切換」的結論與下一步。
   沒有問題的類別寫「無」，不要為了改而硬找問題。
   列問題與修正建議前先對照 `docs/decisions.md`：已決定不修的事項不再列為問題，除非有新的證據（要寫出新證據是什麼）。
   **每個問題標風險等級**，依對練習與資料的**影響**判斷，不依現象的類型：
   - 高：寫錯或漏寫資料（判分、作答、自述、排程）、答案或題卡內容外洩給使用者、練習無法進行、版控檔被練習 session 改動、遷移遺失資料。
   - 中：資料正確但違反規則（回覆順序、重複顯示、開發用語外露、該講解卻沒講）、題目不自然或答案有爭議、判分偏寬或偏嚴、上一輪「下輪驗證」失敗。
   - 低：只影響措辭或觀感、已有規則涵蓋的單次表達失誤。
   標成低要寫出依據（引用涵蓋它的規則或 decisions 條目，或說明紀錄中只出現一次且沒有影響資料）；
   上一輪標高或中、這輪改標低的問題，另外列在報告裡給使用者看。拿不準時取較高的等級。

使用者在階段一否決某項建議、或決定維持現狀時，把它（連同理由）加進 `docs/decisions.md`，在階段二一起 commit。

報告完就停止，等使用者決定要修哪些或同意發布。使用者只要 review 時，不進入階段二。

## 終止條件與模式切換
模式的定義見 `docs/development.md`「分支與模式」：穩定模式在 master 練習，開發模式在 develop 練習。
**終止條件**：本輪沒有高、中風險問題，而且上一輪「下輪驗證」沒有「失敗」（「本輪沒涵蓋到」的項目不擋，抄進下一次 commit 的下輪驗證）。低風險不擋。
| 練習的分支 | 達到終止條件 | 沒達到 |
|---|---|---|
| master | 留在 master，不需要動作（低風險要修、或使用者要開發新功能時，才進開發模式） | 進開發模式：照階段二修正，完成後工作目錄停在 develop |
| master 以外（develop 或開發分支） | **發布**（見下） | 繼續修正迴圈：照階段二修正，下一輪仍在 develop 練習 |

練習在開發分支（不是 develop）上時，先把那個分支合回 develop，再照 develop 的列判定；要發布的仍是練習的那個 commit。

**發布**（使用者同意後）：
1. 決定**發布目標**：練習的那個 commit。練習之後 develop 上新增的 commit，只有**全部**只改到開發用檔案
   （`.claude/skills/review-export/`、`docs/`、`references/`、`tests/`、`tools/make_release_fixture.py`、`tools/e2e_practice.py`）時才一起發布，
   其他檔案一律視為會影響練習、還沒被驗證，這次不發布。
2. 從發布目標切 release 分支：`git switch -c release/v<N> <發布目標>`。
   發布目標的 `SCHEMA_VERSION` 和上一個正式版不同時，在這個分支上更新 `RELEASED_SCHEMA`、跑 `tools/make_release_fixture.py`、跑 unittest，
   commit（只改這個常數與 fixture）。發布準備只能做這件事，其他修改回 develop。
3. 合進 master（git flow，一律 `--no-ff` 留下 merge commit）：`git switch master`、`git pull`、
   `git merge --no-ff release/v<N> -m "Release v<N>"`、在這個 merge commit 上 `git tag -a v<N> -m "<摘要>"`、`git push origin master v<N>`。
   資料庫已經是 develop 的 schema，和正式版相同，不需要遷移。
4. 合回 develop：release 分支上有第 2 步的 commit 時，`git switch develop`、`git merge --no-ff release/v<N>`、`git push origin develop`；
   沒有就不需要（那些 commit 本來就在 develop）。最後 `git branch -d release/v<N>`（release 分支不 push）。
5. 工作目錄：develop 上沒有剩下未發布的 commit → develop 也移到 master（`git switch develop`、`git merge --ff-only master`、`git push origin develop`，兩邊在同一個 commit），再 `git switch master`，之後在 master 練習（穩定模式）。
   第 1 步有沒發布的 commit（練習後才加、會影響練習）→ 切回 develop，仍是開發模式，下一輪在 develop 練習驗證它們；這次的下輪驗證寫它們要確認的行為。

**防止無限迴圈**：同一個高或中風險問題已經針對它修正過 2 次，之後的練習又出現（也就是第 3 次觀察到），就不再加規則修補。「同一個」依產生問題的機制判斷，不依現象的描述文字。
報告把它列為「反覆出現」，附兩次修正的內容，由使用者決定：改設計（回到 plan），或記入 `docs/decisions.md` 當已知限制（記入後不擋終止條件）。

## 階段二：修正（使用者同意後）
1. 範圍較大或有疑問時先進 plan mode 和使用者討論。開始改檔前從最新的 `develop` 切出新分支（`docs/development.md`「分支與模式」）。
   **plan 審查**：plan（或修正建議清單）寫好、實作之前，用 subagent 呼叫 `overfit-review:goodhart-plan-check` 審查，依結果修訂後再請使用者確認，並在回覆中說明改了什麼。
   沒安裝這個 skill（不在可用 skill 清單）時，改請 subagent 用同樣的目的自己審：逐項判定每個修正是通用的、只讓眼前個案過關、只改量尺，還是為單次失誤立規則，並給通用化方向。
   連這樣都做不到就跳過，在給使用者的報告中說明。
2. 設計面的修改先對照理論（`docs/development.md`「設計決策要有理論依據」）。
3. 實作。改 schema 時依「改 schema 時不要碰真實資料庫」。資料問題要修根源，讓練習 session 透過 `audit` 自己處理，不手動修資料。
4. 跑 unittest；改到出題流程、`record`／`round start` 的輸出時跑 e2e（`docs/development.md`「假練習 e2e」）。
   **holdout 測試**：接著用 subagent 呼叫 `overfit-review:goodhart-holdout-test` 測試修正（交代修正要解決的機制，不只個案；請它也測不該受影響的鄰近情況）。
   沒安裝這個 skill 時，改請 subagent 用同樣的目的自己測：自己產生主對話沒看過的同類與鄰近案例，只回報失敗類型與原因，不列案例。連這樣都做不到就跳過，在最終報告中說明。
   失敗就修正再重測；unittest、e2e、holdout 合計的測試和修正循環最多 3 次。
5. 有 schema 變更時：從正式版遷移的無損測試（fixture）要過；真實資料庫不在這裡遷移（見第 7 步）。
6. **備題**：測試通過後，照 `rules/quiz-protocol.md`「回合結構」的備題與
   `rules/subagent-policy.md`「呼叫規範」把未作答題補到一輪，讓下次練習一開始就能直接出題。generator／reviewer 在背景跑，和第 7 步沒有先後關係。
   和練習 session 的差別只有：匯入後不 `round start`、不做 checkpoint；原本要寫進 checkpoint 的（reviewer 的規則建議、剔除題要練的點）列在給使用者的最終報告。
7. commit 後用 `git merge --no-ff <分支名>` 合併回 `develop` 並 push `develop`；分支本身不 push，**工作目錄停在 develop**，下一輪在 develop 練習（`docs/development.md`「分支與模式」）。
   改了 `SCHEMA_VERSION` 時，真實資料庫由下一次練習的 session 自己 `migrate`，這裡不遷移。commit 訊息的本文最後附上：
   ```
   下輪驗證：
   - <下一輪練習要確認的行為>
   ```
   下一次執行階段一時，第 4 步會讀這一段。
