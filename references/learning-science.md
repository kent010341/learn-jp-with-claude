# 學習科學：測驗、困難與理解門檻

查證時間：2026-11（為決定「題目出現未知元素」與「整題看不懂」的處理方式而查）。

## 結論摘要（對應 schema v5 的設計）
- **看得懂題目、答不出來**：猜錯後立即看到正解，學得比直接讀答案好。所以保留「先測驗再講解」，回饋要立即給（#1–#4）。
- **連題目都看不懂**：學習者無法對考點做出有意義的嘗試，困難變成「不理想的困難」（#5）。
  考點以外的內容應大致可懂（#6），未知元素不宜同時太多（#7、#8），先測後教要能動用先備知識（#9），太難的題目對考點幾乎沒有量測資訊（#10）。
  → `miss=unreadable` 記為無證據、題目暫停（park），把未知元素拆成可測的小題；每題最多 1 個刻意放入的 probe。
- **目標答對率**：「中高答對率但需要努力」與 #10、#11 的方向一致，但沒有可以直接套用的精確數字。

---

### 1. Kornell, Hays & Bjork（2009）— 失敗的提取嘗試也能促進學習
- citation：Kornell, N., Hays, M. J., & Bjork, R. A. (2009). Unsuccessful retrieval attempts enhance subsequent learning. *Journal of Experimental Psychology: Learning, Memory, and Cognition*. https://pubmed.ncbi.nlm.nih.gov/19586265/
- 重點：讓受試者先猜幾乎一定猜錯的答案、再看正解，之後的記憶比只讀正解更好。好處來自「嘗試」本身。
- 本專案怎麼用：先出題、答錯才講；新項目直接用題目呈現（`rules/quiz-protocol.md` 原則 1）。
- 限制：實驗材料多為詞對、事實；題目本身受試者看得懂。

### 2. Potts & Shanks（2014）— 錯誤生成的好處與機制
- citation：Potts, R., & Shanks, D. R. (2014). The benefit of generating errors during learning. *Journal of Experimental Psychology: General*（卷期頁碼待查證）. https://discovery-pp.ucl.ac.uk/10052994/1/Shanks_Errorful%20generation%20FINAL.pdf
- 重點：即使猜測總是錯，先生成答案再看正解仍有好處；機制未定，一說是生成提升了好奇心，讓人更專注處理回饋。
- 本專案怎麼用：回饋要立即且聚焦差異點，因為好處很可能發生在處理回饋的那一刻。
- 限制：有研究指出延遲公布正解會讓猜錯的好處消失；也有結果不一致的報告（來源待查證）。本專案一律立即回饋。

### 3. Seabrooke et al.（2021）— 「不可能的測驗」：猜不認識的詞
- citation：Seabrooke, T., Mitchell, C. J., Wills, A. J., Inkster, A. B., & Hollins, T. J. (2021). The benefits of impossible tests: Assessing the role of error-correction in the pretesting effect. *Memory & Cognition*. https://doi.org/10.3758/s13421-021-01218-6
- 重點：猜外語生詞的意思（多半猜錯），之後辨認正確意思的表現優於只讀；猜在正確類別附近的錯，比猜在錯誤類別的好處更大。
- 本專案怎麼用：支持在題目放入少量未知元素（probe）並讓使用者先推測；「靠情境推到大方向」本身有價值。
- 限制：受試者看得懂題目（「這個詞是什麼意思」），只是不認識那個詞；這不等於整句看不懂。

### 4. Chan & St. Hilaire（2024）— 預先提問（prequestion）的統合分析
- citation：Chan, J. C. K., & St. Hilaire, K. J. (2024). （prequestion 效果的預先登記統合分析；完整標題待查證）. *Psychonomic Bulletin & Review*. https://doi.org/10.3758/s13423-023-02353-8
- 重點：學習前先回答之後會教到的題目，能提升對這些內容的學習，效果中等（g≈0.54，k=97）；學習者需要在後續材料中主動找到答案。
- 本專案怎麼用：「先測驗」的效果量依據；探索題要有後續回饋或後續題目讓使用者找到答案（encounter → 新 unit）。
- 限制：主要是閱讀與課堂材料；對非相關材料的轉移效果較弱或不一致。

### 5. Bjork & Bjork（2011）— desirable difficulties 的邊界
- citation：Bjork, E. L., & Bjork, R. A. (2011). Making things hard on yourself, but in a good way: Creating desirable difficulties to enhance learning. In *Psychology and the real world*. https://bjorklab.psych.ucla.edu/wp-content/uploads/sites/13/2016/04/EBjork_RBjork_2011.pdf
- 重點：間隔、交錯、生成等困難之所以「desirable」，前提是學習者能成功回應；如果缺少背景知識，無法回應，困難就變成 undesirable。
- 本專案怎麼用：「整題看不懂」不當測驗，改當讀懂的範例並暫停題目（`miss=unreadable`、`item park`）；探索題的未知元素限 1 個。
- 限制：「能否成功回應」沒有精確門檻，需要靠使用者自述判斷。

### 6. 詞彙覆蓋率門檻：Laufer（1989）、Hu & Nation（2000）、Laufer & Ravenhorst-Kalovski（2010）
- citation：
  - Laufer, B. (1989). What percentage of text-lexis is essential for comprehension?（出處細節待查證）
  - Hu, M., & Nation, I. S. P. (2000). Unknown vocabulary density and reading comprehension. *Reading in a Foreign Language*, 13(1).
  - Laufer, B., & Ravenhorst-Kalovski, G. C. (2010). Lexical threshold revisited. *Reading in a Foreign Language*, 22(1).
  - 相關整理：https://nflrc.hawaii.edu/rfl/item-detail/654
- 重點：已知詞約 95% 是最低理解門檻，約 98% 才能獨立理解。
- 本專案怎麼用：題目中考點以外的部分應大致已知（約 95% 以上）；未知元素每題最多 1 個（`rules/content-policy.md`「探索未知元素」）。
- 限制：研究對象是英文長文閱讀，不是日文短句；短題目一個生詞就可能低於 95%。所以只取「絕大部分要可懂」的方向，不機械計算比例。
  另有 2025 年的部分重現研究發現 90%、95%、98% 三組間無顯著差異（Webb、Pellicer-Sánchez、Wang；書目待查證），門檻並非定論。

### 7. Sweller（2010）— 元素互動性與內在負荷
- citation：Sweller, J. (2010). Element interactivity and intrinsic, extraneous, and germane cognitive load. *Educational Psychology Review*. https://doi.org/10.1007/s10648-010-9128-5
- 重點：必須同時處理、彼此相關的新元素越多，工作記憶負荷越高；這是內在認知負荷的來源。
- 本專案怎麼用：一題只有一個考點，加上最多一個 probe；不一次塞多個新概念。
- 限制：一般學習理論，沒有針對語言題目的量化建議。

### 8. Chen, Kalyuga & Sweller（2017）— 專家反轉效果
- citation：Chen, O., Kalyuga, S., & Sweller, J. (2017). The expertise reversal effect is a variant of the more general element interactivity effect. *Educational Psychology Review*. https://doi.org/10.1007/s10648-016-9359-1
- 重點：同一份材料，對新手是高負荷、需要引導（例如範例）；對熟手則引導變多餘。支援程度應隨學習者程度調整。
- 本專案怎麼用：整題看不懂時改給「讀懂的範例」（翻譯＋關鍵點）；等相關 unit 有進展再 unpark 原題延後再測。
- 限制：多數實驗為數學、科學等領域。

### 9. Sinha & Kapur（2021）— productive failure 統合分析
- citation：Sinha, T., & Kapur, M. (2021). When problem solving followed by instruction works: Evidence for productive failure. *Review of Educational Research*, 91(5), 761–798. https://doi.org/10.3102/00346543211019105
- 重點：先解題、後教學，在設計符合 productive failure 原則時優於先教後練（g 約 0.37–0.58）；其原則包含能活化先備知識的題目，Kapur 也表示需要一定的先備知識。
- 本專案怎麼用：先測後教的方向正確，但題目要讓使用者能動用已有的知識去嘗試；完全無從下手的題目不算 productive。
- 限制：先備知識作為調節變項的細節，未從原文查證。

### 10. Eggen & Verschoor（2004）— 適性測驗的題目資訊量
- citation：Eggen, T. J. H. M., & Verschoor, A. J. (2004). Optimal testing with easy or difficult items in computerized adaptive testing. Cito. https://cito.nl/media/rm1cwxkr/2004-optimal-testing-with-easy-or-diffcult-items-in-computerized-adaptive-testing.pdf
- 重點：在 1PL 模型下，答對機率約 50% 的題目提供最多資訊；遠太難或太易的題目對該受試者幾乎沒有資訊。也有研究為了受試者感受，把目標答對率提高到約 80%，但量測效率會下降。
- 本專案怎麼用：整題看不懂的題目對考點沒有量測價值，所以記為無證據、不扣分；練習以「中高答對率但需要努力」為目標，屬於刻意取捨。
- 限制：這是量測效率，不是學習效果。

### 11. Wilson et al.（2019）— 85% 規則
- citation：Wilson, R. C., Shenhav, A., Straccia, M., & Cohen, J. D. (2019). The Eighty Five Percent Rule for optimal learning. *Nature Communications*, 10, 4646. https://pmc.ncbi.nlm.nih.gov/articles/PMC6831579/
- 重點：在一類梯度式學習演算法的二元分類任務中，最佳訓練錯誤率約 15.87%（答對約 85%）。
- 本專案怎麼用：只當「不要全對、也不要太難」的方向參考，不作為目標數字。
- 限制：作者自己提醒只適用於簡單的知覺學習類任務，不宜推論到學校成績或語言學習。

### 12. Krashen — 輸入假說（i+1）
- citation：Krashen 的輸入假說（綜述）：https://www.frontiersin.org/journals/psychology/articles/10.3389/fpsyg.2025.1636777/full （2025 年的批判性回顧）
- 重點：主張習得發生在理解「略高於現有程度」的輸入時；輸入必須可理解。
- 本專案怎麼用：只作為「略高一點、但要可理解」的直覺背景，不作為設計依據。
- 限制：難以證偽、證據有爭議；2025 年的回顧認為它在概念與實證上都不足。

### 13. Metcalfe（2017）— 從錯誤中學習（綜述）
- citation：Metcalfe, J. (2017). Learning from errors. *Annual Review of Psychology*, 68, 465–489. https://doi.org/10.1146/annurev-psych-010416-044022
- 重點：實驗顯示「犯錯後立即給正確回饋」有利學習，刻意避免犯錯反而可能適得其反；高信心的錯誤更容易被糾正（hypercorrection）。回饋是關鍵。
- 本專案怎麼用：完全沒學過的點（例如意向形）連錯多次不是問題，不為此改排題；要顧的是每次回饋都正確、說法一致（`rules/quiz-protocol.md`「答錯回饋格式」）。
- 限制：只讀到摘要；多為實驗室研究，材料多為事實與詞彙。

### 14. Norris & Ortega（2000）— 第二語言教學效果的統合分析
- citation：Norris, J. M., & Ortega, L. (2000). Effectiveness of L2 instruction: A research synthesis and quantitative meta-analysis. *Language Learning*, 50(3), 417–528.
- 重點：針對特定語言形式的教學效果大，且明示（explicit，直接說規則）優於隱示；效果能持續。
- 本專案怎麼用：形式規則（如動詞變形）在回饋中直接、正確地說出規則是合理的；規則的標準說法寫在 unit 的 gist。
- 限制：Shin（2010）等批評原始研究品質與編碼方式；明示教學的優勢可能部分來自測驗形式偏向明示知識。

### 15. Lyster & Saito（2010）— 課堂口語糾錯回饋的統合分析
- citation：Lyster, R., & Saito, K. (2010). Oral feedback in classroom SLA: A meta-analysis. *Studies in Second Language Acquisition*, 32(2), 265–302.
- 重點：15 個課堂研究；「提示學習者自己改正」（prompts）的效果大於直接給出正確說法（recasts），在自由產出的測量上最明顯。
- 本專案怎麼用：目前未採用（每題一問一答、一輪內不重測，以保持節奏）；下一輪同 unit 換題重考，等於延後的自我修正機會。若某個形式長期卡關，可考慮在回饋後加一句「換這個動詞試試」。
- 限制：研究數少、為口語課堂互動，不直接等於文字測驗。

### 結論（2026-11，意向形連錯五次的檢討）
- 依 #13，連錯本身不需處理；不改排題（不強制先出理解題）。
- 實際的破口是回饋品質：練習時模型自行歸納出「える／いる 結尾→よう」，下一輪的 帰る→帰ろう 正好是例外。
  → unit gist 寫出兩類動詞的標準說法，回饋照 gist 講、不自創通則（#14）。

---

## 待補
- 間隔重複與遺忘曲線、排程模型（目前排程為 FSRS 風格的簡化版）的依據。
- 睡眠與記憶鞏固（目前以凌晨 4:00 為學習日日界）的依據。
- 自述信心（metacognition）與猜測在排程中的處理依據。

### 16. Cepeda, Pashler, Vul, Wixted & Rohrer（2006）— 分散練習的統合分析
- citation：Cepeda, N. J., Pashler, H., Vul, E., Wixted, J. T., & Rohrer, D. (2006). Distributed practice in verbal recall tasks: A review and quantitative synthesis. *Psychological Bulletin*, 132(3), 354–380. https://doi.org/10.1037/0033-2909.132.3.354
- 重點：839 個評估、317 個實驗；分散練習普遍優於集中練習，且最佳的複習間隔會隨「要記住多久」而變長。
- 本專案怎麼用：答對後間隔要逐步拉長、答錯才縮短；「鞏固」（隔 21 天仍答對）只是標籤，不代表這段期間每天出題。
- 限制：多為詞表、事實回憶；對規則類技能（計算等）效果較不一致。

### 17. Ye, Su & Cao（2022）與 FSRS — 記憶模型與難度的 mean reversion
- citation：Ye, J., Su, J., & Cao, Y. (2022). A stochastic shortest path algorithm for optimizing spaced repetition scheduling. *Proceedings of the 28th ACM SIGKDD Conference*, 4381–4390. https://doi.org/10.1145/3534678.3539081 ；FSRS 演算法說明：https://expertium.github.io/Algorithm.html
- 重點：以穩定度與難度描述記憶狀態、依預期保留率排程。FSRS 每次更新難度時會往初始值拉回一部分（mean reversion），避免難度永遠卡在上下限。
- 本專案怎麼用：排程是 FSRS 風格的簡化版。2026-11 發現難度卡在上限（第一次作答多半是 pretest 失敗、答對時難度幾乎不降、選擇題答對反而加難度），導致答對後間隔不拉長；
  修正為：第一次答對前的失敗不決定難度、加入 mean reversion、選擇題答對不加難度（`tools/jl.py` 的 `apply_attempt`）。
- 限制：本專案的參數未經個人資料擬合；FSRS 原本的初始難度假設學習者先讀過再測，不完全適用先測後教。mean reversion 的公式依社群整理的演算法說明（非原始論文）。

### 18. R. Ellis（2005）— 內隱與外顯知識可以分開量測
- citation：Ellis, R. (2005). Measuring implicit and explicit knowledge of a second language: A psychometric study. *Studies in Second Language Acquisition*, 27(2), 141–172. https://doi.org/10.1017/S0272263105050096
- 重點：五種測驗做因素分析，分出兩個因素：有時間壓力、靠「感覺」的作業（限時文法判斷、口頭模仿）對應內隱知識；不限時、可以想規則的作業對應外顯知識。兩種知識不是同一件事，學習者可能一邊對、一邊錯。
- 本專案怎麼用：使用者自述「語感覺得怪、但依規則改掉而答錯」是兩種知識衝突的直接證據，值得記下（note 前綴「語感覆蓋：」）；使用者不自述時，以資料上的「理解／選自然的題答對、產出答錯」當替代訊號（`v_comprehend_vs_produce`），由 analyst 寫進出題規格。
- 限制：只讀到摘要；Isemonger（2007）質疑操作型定義。本專案的選擇題沒有時間壓力，「選哪句自然」不等於內隱知識，只能當弱替代訊號，不改排程。

### 19. Schmidt（1990）— noticing 假說
- citation：Schmidt, R. W. (1990). The role of consciousness in second language learning. *Applied Linguistics*, 11(2), 129–158. https://doi.org/10.1093/applin/11.2.129
- 重點：輸入要被「注意到」才會變成可學的材料。後來作者自己放寬成「注意到有幫助，但不是每個特徵都必要」。
- 本專案怎麼用：使用者主動追問某個對比（隣 vs 横）代表已注意到差異，是出對比題的好時機；統一記在 note 前綴「問：」，由 analyst 彙整。沒有追問時不補問（「不主動逐題追問」維持），不影響排程。
- 限制：只讀到摘要與二手資料；強版本有爭議（Truscott 等）。這裡只用弱版本。

### 20. Webb（2007）— 接觸次數對詞彙知識的效果
- citation：Webb, S. (2007). The effects of repetition on vocabulary knowledge. *Applied Linguistics*, 28(1), 46–65. https://doi.org/10.1093/applin/aml048
- 重點：在語境中遇到同一個詞的次數越多，詞彙知識的多個面向（含產出）越好；後續研究（Chen & Truscott 2010）大致一致，但延後測驗時接收與產出的差異會反轉。
- 本專案怎麼用：想不起或不認識詞（vocab 型錯誤）時，回饋多給 2–3 個短的真實片段，等於在同一次回饋裡多接觸幾次、換幾個語境；其他錯誤維持「正解＋差異點」的簡短回饋（#13 的回饋品質與一致性優先）。
- 限制：只讀到書目與二手摘要，具體效果量未查證；研究是閱讀中的附帶學習，不是測驗後回饋。例句數量 2–3 是本專案的折衷，不是文獻給的數字。

### 21. Field（2008）— 第二語言聽解的斷詞
- citation：Field, J. (2008). Revising segmentation hypotheses in first and second language listening. *System*, 36(1)（頁碼待查證）
- 重點：從連續語流切出單字（lexical segmentation）和認得單字是不同的能力；學習者「認得這個詞，卻沒能從連續語流切出來」是聽不懂的常見原因之一。建議做針對斷詞的練習。
- 本專案怎麼用：全假名台詞保留，作為聽解的替代（看不到漢字、要自己切詞）。「同一 unit 在別的題答對過，卻在全假名理解題答錯／跳過」視為斷詞缺口，由 `audit` 的 `SEGMENT?` 列出，寫進 next_focus 請 generator 多出假名連寫的理解題；使用者自述時 note 前綴「斷詞：」。
- 限制：只讀到摘要與二手整理；原研究是聽覺輸入，文字的全假名只是近似（沒有語音線索，也沒有漢字幫忙）。

### 結論（2026-11，Round 5 review：自述與沉默兩條路徑）
- 使用者可能一路只給答案、不自述。新訊號都要有不靠自述的路徑（AI 判的 tag、資料推得的 audit 候選、analyst 彙整），自述只讓它更精確。
- 「miss 不從答案推論」維持；沉默使用者的粗心會被當一般失誤、多複習一次，成本可接受。
- unit 粒度（audit 的 `SPLIT?` 碰到一題同時考兩種用法）沒有找到直接的文獻，依實務處理：複合題不拆，改寫 gist 或併入既有 unit。
