---
source: docs/assets/rea/2026-11-25-addon-config-frontend-spec.md
sha256: 73dc205f0079b921b05e6bdebe9f061d67ac69c14af5c5dc43719adfc25a4914
bytes: 5300
extractor: verbatim
status: ok
received: Frontend.md
---
# Frontend

[AddOn Config](https://app.notion.com/p/AddOn-Config-422d534cae9581169821cd97b53854f7?pvs=21)　›　[Backend API](https://app.notion.com/p/Backend-API-422d534cae95811a93c0f17842e86e4a?pvs=21)　｜　**Frontend**

ui 加成頁（`views/AddOn.vue`、`stores/addOn.js`、`api/modules/addOn/`）目前呼叫的 `PUT /api/v1/AddOnConfig/{Id}` 與 `GET /api/v1/AddOnConfig?OrderCode=` 在 kernel 都不存在，只有 mock 能動。改接 kernel 要做下列調整

**本期畫面不改**：只改 API 串接（F1、F2、F4、F5），畫面唯一的改動是用一行 v-if 隱藏複製按鈕（F9）。編輯紀錄畫面（F8）與迄日顯示（F7）排下期；後端從本期第一次存檔就開始留編輯紀錄，下期做的畫面看得到本期的紀錄

### 操作對照

| 操作 | 現在 | 改成 |
| --- | --- | --- |
| 選醫令、載入編輯 | `GET /api/v1/AddOnConfig?OrderCode=00105B` | `GET /api/v1/AddOnConfig/00105B/Current`；404 仍當「尚未設定」 |
| 存檔 | `PUT /api/v1/AddOnConfig/{Id}`，body 為單一物件 | `POST /api/v1/AddOnConfig`，body 為 `[ruleSet]`，回應取第一筆 |
| 左欄「已設定 N 項」、複製對話框 | 每個醫令各打一次 GET | 建議改一次 OData：`?$filter=EffectiveEnd eq null and OrderCodes/any(c: c in (...))`；不改也能用（改打 /Current） |
| 看編輯紀錄　下期 | 無 | `GET /api/v1/AddOnConfig/{Id}/Revisions`，每次存檔一筆（revision、savedAt、config），由新到舊；沒帶 $top 最多 50 筆 |

### 要注意的地方

| 項目 | 說明 |
| --- | --- |
| 載入要用 /Current | 不要用 /Effective。已建立未來起日的新版時，今日有效的是舊版，拿舊版編輯再存會失敗 |
| 大小寫轉換 | `KERNEL_API_PATTERN` 沒加 AddOnConfig 時送出 camelCase，後端會因必填缺漏回 400 |
| 驗證失敗改 400 | 不再是 422＋`data.errors`；改為 400，錯誤在 `errors[]`（path、message、code、name） |
| 錯誤訊息 | `formatErrorResponseV1` 只讀 `payload.message`，ApiErrorResponse 沒有 message，畫面只會顯示「Request failed with status code 400」。醫令已屬其他設定只有後端檢查得到，409 的「版本衝突」對話框也用這個訊息，所以 F5 為必要 |
| 迄日 | 現行版不回 EffectiveEnd。本期畫面不改，存過的設定會顯示「2021/03/01 至 -」（尚未存過的顯示支付標準迄日），不影響功能；下期 F7 改為「持續有效」 |
| null 欄位讀回省略 | 存了 `groupId: null`、`tierAxis: null` 等，讀回來沒有這個 key。現有加成程式都用 falsy 判斷，不受影響；新寫程式不要用 `=== null` |
| 生效起日維持唯讀 | 頂部「規則生效」照現在只顯示、不開放修改，存檔帶載入時的 effectiveFrom 原樣送出。歷史靠編輯紀錄保留 |
| 編輯紀錄只能看　下期 | 點選某筆為唯讀檢視該次內容（可沿用編輯畫面元件設唯讀），不可直接存檔：快照的 revision 已過期會 409。「還原成此版」不在本期。系統尚無登入，只顯示存檔時間、不顯示是誰存的 |
| 複製功能這次沒有後端 | 「複製到其他醫令」呼叫的 `/copy` 不在這次範圍，接 kernel 會回 404。本期先隱藏複製按鈕（`AddOn.vue` 開啟 AddOnCopyDialog 的按鈕加 v-if），等複製 API 另開票再打開 |

---

## 要做的事

**本期必做**

- [ ]  F1 `api/interceptors.js`：`KERNEL_API_PATTERN` 加 AddOnConfig
- [ ]  F2 `getAddOnConfig` 改打 `/{OrderCode}/Current`
- [ ]  F4 `saveAddOnConfig` 改 `POST`、body 包陣列、回應取 `data[0]`；註解 422 改 400
- [ ]  F5 `api/request.js` `formatErrorResponseV1`：`payload.message` 沒有時，依序改讀 `errors[0].message`、`title`（只是補後備，其他端點行為不變）
- [ ]  F9 隱藏「複製到其他醫令」按鈕（一行 v-if）

**下期**

- [ ]  F7 `types.ts` `effectiveEnd` 改可省略；畫面迄日空白顯示「持續有效」
- [ ]  F8 「編輯紀錄」唯讀清單：呼叫 `/{Id}/Revisions`，列第幾次存檔、存檔時間，點選唯讀檢視該次內容；新設定（id 為 null）不顯示
- [ ]  F3 `getAddOnConfigs` 改一次 OData 查詢（建議，不改也能用）

**Mock**

- [ ]  `mock/addOnApi.js` 本期改成 POST 陣列、/Current、400＋errors；/Revisions 跟 F8 下期一起。不改的話開 mock 與 kernel 行為不一致

---

## 驗收標準

**本期**

- [ ]  接 kernel（非 mock）於加成頁選 00105B、設定後存檔成功，重新整理後內容相同（null 欄位省略不算差異）
- [ ]  同一醫令再改再存，每次都成功；「規則生效」起日維持唯讀
- [ ]  兩個分頁先後存同一份設定，後存的跳出「版本衝突」對話框，訊息為後端回的中文
- [ ]  醫令已屬其他設定時，畫面顯示後端的中文錯誤，不是「Request failed with status code 400」
- [ ]  看不到「複製到其他醫令」按鈕
- [ ]  後端 `GET /api/v1/AddOnConfig/00105B/Revisions` 可查到上述每次存檔（用 Swagger 確認）

**下期**

- [ ]  編輯紀錄列出每次存檔（含本期的紀錄），點各筆看得到當次存的內容且不能存檔
- [ ]  現行版迄日顯示「持續有效」
- [ ]  開 mock 時以上行為與接 kernel 一致
