---
source: docs/assets/rea/2026-11-25-addon-config-backend-api-spec.md
sha256: e9389f61f9529adf9bb87dab15f897d1575ecbc3ee22d42e43480aabade96d38
bytes: 17148
extractor: verbatim
status: ok
received: Backend-API.md
---
# Backend API

[AddOn Config](https://app.notion.com/p/AddOn-Config-422d534cae9581169821cd97b53854f7?pvs=21)　›　**Backend API**　｜　[Frontend](https://app.notion.com/p/Frontend-422d534cae9581cfa9eac9ac8e19bb99?pvs=21)

新增 `AddOnConfig` 資源：**加成設定儲存**、**加成設定查詢**、**現行設定**、**某日有效設定**、**編輯紀錄**五支 API，資料存 MongoDB `add_on_configs`，每次存檔另存快照到 `add_on_config_revisions`；畫面不開放改起日，生效版本機制照做、留給日後試算。不動支付標準（PayItem）與 RuleSet 既有程式

**不包外層**

直接回資料，沒有 success／data

**PascalCase**

值為 null 的欄位不輸出；Params、DayTiers 的 key 原樣存、原樣回

**日期 YYYY-MM-DD**

EffectiveFrom／EffectiveEnd 為 DateOnly；時間戳 +08:00

**不需認證**

目前不用 Authorization

---

## 加成設定儲存　新增

**POST**　`/api/v1/AddOnConfig`　批次、upsert、版本切換；整批 all-or-nothing，上限 100 筆；前端目前一次送一筆

Request

**Body：陣列，每筆一份設定**

| 參數 | 說明 | 類型 | 是否必填 |
| --- | --- | --- | --- |
| `Id` | 設定識別碼，跨版本不變；新設定送 null，存檔時補為 OrderCode | String | 選填 |
| **`OrderCode`** | 主醫令，須包含於 OrderCodes | String | 必填 |
| **`OrderCodes`** | 共用此設定的醫令，至少一筆、不重複 | String[] | 必填 |
| **`EffectiveFrom`** | 本版生效起日 | Date | 必填 |
| **`Revision`** | 樂觀鎖；新設定送 0，之後送讀回的值 | Integer | 必填 |
| **`TotalSetting`** | TourPercent 巡迴加成、CapAfterPercent 上限（0 不限）、SubtotalPercent 小計成數（100 不加乘） | Object | 必填 |
| `Groups[]` | Id、Name、Op（max／min／sum）、Cap（999 不限） | Array | 選填 |
| `Items[]` | 子項目：Id、Code、Category、Name、GroupId、Standalone、SortOrder、Percent、TierAxis、Qualifiers、DayTiers、FeeTiers（舊資料 Scope） | Array | 選填 |
| `Items[].Qualifiers[].Scope` | Day、Time（From／To／CrossDay）、Regions、Visit、Fee、Spec、Bed、Adv[]；同一組內為 AND，多組之間任一符合 | Object | — |
| `Scope.Adv[]` | Id、Field、Op（in／notIn）、Params（依 Field 而異，原樣保存）、Tiers（年齡級距） | Array | — |
| `EffectiveEnd`、`CreatedAt`、`UpdatedAt` | 伺服器管理；可帶（前端會原樣送回），值一律忽略 | — | 選填 |

所有型別（含巢狀）拒絕未知欄位，未知欄位回 400，不會被靜默丟掉。前端日後新增欄位，後端照表補屬性

Op、Category、TierAxis、Unit 以 string 宣告（不用 enum），值與前端字典相同（max、notIn…），由後端檢查值域；成數、Cap、級距值皆為 decimal，17 讀回為 17

**Request sample**（節錄）

```json
[
	{
		"Id": null,
		"OrderCode": "00105B",
		"OrderCodes": ["00105B"],
		"EffectiveFrom": "2021-03-01",
		"Revision": 0,
		"TotalSetting": { "TourPercent": 0, "CapAfterPercent": 0, "SubtotalPercent": 100 },
		"Groups": [],
		"Items": [
			{
				"Id": "1795486668946", "Code": "E001", "Category": "E", "Name": "地區夜間加成",
				"GroupId": null, "SortOrder": 7, "Percent": 10, "TierAxis": null,
				"Qualifiers": [
					{
						"Id": "q1",
						"Scope": {
							"Day": [], "Time": { "From": "18:00", "To": "22:00", "CrossDay": false },
							"Regions": [], "Visit": [], "Fee": [], "Spec": [], "Bed": [],
							"Adv": [ { "Id": "a1", "Field": "Level", "Op": "in", "Params": { "LevelOptions": ["3"] } } ]
						}
					}
				]
			}
		]
	}
]
```

Response

**200：陣列，與請求同序，每筆為存檔後的現行版**（請求內容原樣，加上下表欄位）

| 參數 | 類別 | 說明 |
| --- | --- | --- |
| `Id` | String | 新設定為 OrderCode |
| `Revision` | Integer | 前一現行版 + 1（無前版為 1） |
| `CreatedAt` | DateTime | 本版建立時間；同起日覆寫保留原值 |
| `UpdatedAt` | DateTime | 本次存檔時間 |
| `EffectiveEnd` | Date | 現行版為 null，不輸出 |

**Response sample**（節錄）

```json
[
	{
		"Id": "00105B",
		"OrderCode": "00105B",
		"OrderCodes": ["00105B"],
		"EffectiveFrom": "2021-03-01",
		"Revision": 1,
		"TotalSetting": { "TourPercent": 0, "CapAfterPercent": 0, "SubtotalPercent": 100 },
		"Groups": [],
		"Items": [ ... ],
		"CreatedAt": "2026-11-24T15:30:00+08:00",
		"UpdatedAt": "2026-11-24T15:30:00+08:00"
	}
]
```

儲存邏輯

| # | 層 | 做什麼 | 失敗 |
| --- | --- | --- | --- |
| 0 | API Filter | 空批次、上限 100 筆；逐筆結構檢查（見下方「結構檢查」），一次收集全部錯誤 | 400，不進 DTO |
| 1 | DTO | 批次內 `Id ?? OrderCode` 不重複；各筆 OrderCodes 不交集 | 400 |
| 2 | DTO | 取現行版（同 Id、EffectiveEnd 為 null）；Revision 與現行版不同 | 409 |
| 3 | DTO | 版本判定：無現行版→新增；起日相同→覆寫（保留 CreatedAt）；起日較新→舊版迄日 = 新起日 - 1，新增新版；起日較舊→錯誤 | 起日較舊 400 |
| 4 | DTO | OrderCodes 中任一醫令已屬於其他 Id 的現行版 | 400，列出所屬設定 |
| 5 | DTO | 組新版：Id 補值、Revision + 1、UpdatedAt = now（+08:00）、舊 Scope 轉成單一 Qualifiers | — |
| 6 | DAO | `SaveVersionAsync`：同一 transaction，先 update 關閉舊版，再 insert／覆寫新版，最後每筆新版 insert 一筆編輯紀錄（SavedAt = UpdatedAt） | 並行衝突 409 |
- 步驟 0 在 API 層、1 起在 DTO 層，比照 `RuleSetValidationFilter` → `RuleSetSL`
- DTO 回傳式錯誤、不拋例外：內部 `AddOnConfigResponse { SaveResults, ErrorResults, IsConflict }`，由 Controller 轉 HTTP 狀態碼
- DTO 取現行版一律呼叫 DAO 方法，不對 `Get()` 下 EF async（Mock 不支援，RuleSet 在 Mock 模式因此 500）
		

---

## 加成設定查詢　新增

**GET**　`/api/v1/AddOnConfig`　OData，含所有歷史版本；回陣列，沒帶 $top 最多 50 筆、上限 200；只開$ filter、$orderby、$top、$skip

| 用途 | 呼叫 |
| --- | --- |
| 某醫令所有版本（新到舊） | `?$filter=OrderCodes/any(c: c eq '00105B')&$orderby=EffectiveFrom desc` |
| 多個醫令的現行設定 | `?$filter=EffectiveEnd eq null and OrderCodes/any(c: c in ('00101B','00105B'))&$top=200` |
| 某份設定所有版本 | `?$filter=Id eq '00105B'&$orderby=EffectiveFrom desc` |

`OrderCodes/any(...)` 要確認 MongoDB EF provider 能轉成查詢、不落到記憶體執行，MR 附正式模式證據。不支援時前端改逐醫令呼叫「現行設定」

---

## 現行設定　新增

**GET**　`/api/v1/AddOnConfig/{OrderCode}/Current`　某醫令的現行版（EffectiveEnd 為 null），編輯畫面載入用；OrderCode 可為共用醫令中任一個

```
GET /api/v1/AddOnConfig/00105B/Current      → 200，單一 AddOnConfig
GET /api/v1/AddOnConfig/99999X/Current      → 404，尚未設定
```

---

## 某日有效設定　新增

**GET**　`/api/v1/AddOnConfig/{OrderCode}/Effective?EffectiveDate={yyyy-MM-dd}`　point-in-time，日後檢核／試算用；EffectiveDate 省略時為台灣時區今日

```
GET /api/v1/AddOnConfig/00105B/Effective?EffectiveDate=2026-03-15   → 200，當日有效版
```

現行設定與某日有效設定不可互相取代：有未來起日的新版時，今日有效的是已關閉的舊版，拿來編輯再存會 400／409

---

## 編輯紀錄　新增

**GET**　`/api/v1/AddOnConfig/{Id}/Revisions`　某份設定每次存檔的快照，依 Revision 由新到舊；OData 分頁，沒帶 $top 最多 50 筆、上限 200，只開$ orderby、$top、$skip

Request

| 參數 | 說明 | 類型 | 是否必填 |
| --- | --- | --- | --- |
| **Id**（路徑） | 設定識別碼（讀回設定的 Id） | String | 必填 |
| `$top`、`$skip` | 分頁 | Integer | 選填 |

```
GET /api/v1/AddOnConfig/00105B/Revisions?$top=20
```

Response

**200：陣列；查無為 `[]`，不回 404**

| 參數 | 類別 | 說明 |
| --- | --- | --- |
| `Id` | String | 所屬設定 |
| `Revision` | Integer | 第幾次存檔（該次存檔後的 Revision） |
| `SavedAt` | DateTime | 存檔時間（+08:00） |
| `Config` | Object | 該次存檔後的完整設定，形狀同「加成設定儲存」的回應 |

```json
[
	{ "Id": "00105B", "Revision": 2, "SavedAt": "2026-11-24T16:05:00+08:00", "Config": { "Id": "00105B", "Revision": 2, "Items": [ ... ] } },
	{ "Id": "00105B", "Revision": 1, "SavedAt": "2026-11-24T15:30:00+08:00", "Config": { "Id": "00105B", "Revision": 1, "Items": [ ... ] } }
]
```
		

系統尚無登入，紀錄沒有「誰存的」；日後有登入時新增 SavedBy 欄位（新增欄位不 bump 版本）

---

## 資料型別　請求與回應共用；這裡沒列的欄位前端不會送，送了回 400

位置 POCO/V1/AddOn/AddOnConfig.cs（一檔多型別，比照 RuleSet.cs）。括號內為 C# 型別；? 表示可為 null

| 型別 | 欄位 |
| --- | --- |
| `AddOnConfig` | Id (string；請求型別為 string?)、OrderCode (string)、OrderCodes (string[])、EffectiveFrom (DateOnly)、EffectiveEnd (DateOnly?)、Revision (int)、TotalSetting (AddOnTotalSetting)、Groups (List<AddOnGroup>，預設空陣列)、Items (List<AddOnItem>，預設空陣列)、CreatedAt／UpdatedAt (DateTimeOffset；請求型別為 DateTimeOffset?) |
| `AddOnTotalSetting` | TourPercent、CapAfterPercent、SubtotalPercent (皆 decimal) |
| `AddOnGroup` | Id (string)、Name (string)、Op (string：max／min／sum)、Cap (decimal) |
| `AddOnItem` | Id (string)、Code (string?，存檔時必填)、Category (string：A～E)、Name (string)、GroupId (string?)、Standalone (bool?)、SortOrder (int)、Percent (decimal)、TierAxis (string?：age／day／fee)、Qualifiers (List<AddOnQualifier>)、Scope (AddOnScope?，舊資料；存檔時轉成 Qualifiers 後清為 null)、DayTiers (Dictionary<string, decimal>?)、FeeTiers (Dictionary<string, decimal>?) |
| `AddOnQualifier` | Id (string)、Scope (AddOnScope) |
| `AddOnConfigRevision` | 編輯紀錄，只由伺服器寫入：Id (string)、Revision (int)，兩者為複合主鍵；SavedAt (DateTimeOffset)、Config (AddOnConfig，該次存檔後的完整內容) |
| `AddOnScope` | Day、Regions、Visit、Fee、Spec、Bed (皆 string[])、Time (AddOnTimeRange?)、Adv (List<AddOnCondition>) |
| `AddOnTimeRange` | From、To (string，HH:mm)、CrossDay (bool) |
| `AddOnCondition` | Id (string)、Field (string)、Op (string?：in／notIn；年齡與布林條件沒有)、Params (Dictionary<string, JsonElement>，原樣保存)、Tiers (List<AddOnAgeTier>?) |
| `AddOnAgeTier` | TierId (string?)、OpMin (string：>= 或 >)、Min (decimal?)、OpMax (string：< 或 <=)、Max (decimal?)、Unit (string：Y／M／D)、Percent (decimal) |

上面 9 個型別每一個都要加 `[JsonUnmappedMemberHandling(Disallow)]`，只加在頂層擋不到 Items 裡的欄位。必填欄位以 `[JsonRequired]`＋`required` 雙重宣告。巢狀型別從資料庫讀回時也套用此設定，日後刪除屬性要一併轉換舊資料

---

## 結構檢查　API Filter，照搬前端 validate.js 的 error 規則

前端存得過的，後端一定接受；前端的 warning（資格重複、級距缺口）後端不檢查；代碼值合法性由前端字典負責

| 規則 | Path 範例 |
| --- | --- |
| 空批次、超過 100 筆 | `Parameters` |
| OrderCode 必填且包含於 OrderCodes；OrderCodes 至少一筆、不重複 | `[0] ➔ OrderCode` |
| 成數 0.0～999.0、最多一位小數（TotalSetting 三欄、Groups Cap、無級距時的 Percent、DayTiers／FeeTiers、年齡級距 Percent） | `[0] ➔ Items[3] ➔ Percent` |
| Groups Op 為 max／min／sum | `[0] ➔ Groups[1] ➔ Op` |
| Items Name 不可空白 | `[0] ➔ Items[2] ➔ Name` |
| Items Code 必填、A～E 加三位數字、首碼 = Category、同份設定內不重複 | `[0] ➔ Items[2] ➔ Code` |
| Items GroupId 須存在於 Groups | `[0] ➔ Items[2] ➔ GroupId` |
| 級距軸最多一條（年齡／DayTiers／FeeTiers；空物件也算），且 TierAxis 有值時須與實際軸相符 | `[0] ➔ Items[2] ➔ TierAxis` |
| 年齡級距不可重疊（照搬 tiers.js ageTierIssues 的 overlap） | `… ➔ Scope ➔ Adv[1] ➔ Tiers` |
| Time From／To 為 HH:mm；Adv Op 有值時為 in／notIn | `… ➔ Scope ➔ Time` |

---

## 錯誤回應　四支共用，ApiErrorResponse

| HTTP | 情形 | Title |
| --- | --- | --- |
| **400** | 結構檢查、批次一致性、起日較舊、醫令已屬其他設定、日期格式錯 | 加成設定未通過檢查 |
| **404** | 現行設定／某日有效設定查無 | 查無加成設定 |
| **409** | Revision 不符、並行寫入衝突 | 加成設定版本衝突 |

```json
{
	"TraceId": "00-8f3a…-01",
	"Status": 400,
	"Title": "加成設定未通過檢查",
	"Errors": [
		{ "Code": "A003", "Name": "地區-婦兒外科加成", "Path": "[0] ➔ Items[2] ➔ Percent", "Message": "「地區-婦兒外科加成」的成數最多一位小數" }
	]
}
```

JSON 反序列化失敗（缺必填、型別錯、未知欄位）由框架回 ValidationProblemDetails，本次不處理

---

## 資料庫　MongoDB add_on_configs

**存法**

- 複合主鍵 `{Id, EffectiveFrom}`，比照 RuleSet
- TotalSetting 用 OwnsOne
- Groups、Items 整段序列化成 JSON 字串（同 RuleSet.Logic），Params 才能原樣保存
- POCO 的 Id 為 string（主鍵不可 null）；請求型別才可 null
- 名為 Id 的屬性會被對應到 `_id`，MR 附實際 BSON 文件確認位置

**索引與並行**

- Partial unique：每份設定只有一個現行版
- Partial unique multikey：同一醫令只屬一份現行設定
- 啟動時 `EnsureAddOnConfigIndexes` 建立（失敗不阻斷，留 log）
- Transaction 需 MongoDB 5.0+ 或 Replica Set
- Revision 設 concurrency token，DAO 更新時把**請求的 Revision** 設為 OriginalValue；只照 RuleSet 的 FindAsync＋SetValues 擋不到並行修改
- duplicate key、DbUpdateConcurrencyException 都轉 409

**編輯紀錄**

- Collection `add_on_config_revisions`，主鍵 `{Id, Revision}`（Revision 跨版本連續遞增，所以不重複）
- Config 整段序列化成 JSON 字串（同 Groups、Items）
- 只 insert，不 update、不刪；與 add_on_configs 同一 transaction，存檔失敗就沒有紀錄

---

## 驗收標準

- [ ]  Mock 模式與正式模式（MongoDB Replica Set）五支 API 都能用
- [ ]  同起日連續存檔三次：add_on_configs 一筆、編輯紀錄三筆（Revision 1～3，各為當次內容）；400／409 不留紀錄
- [ ]  前端 00105B 實際設定（7 個子項目）存入後讀回，除伺服器欄位與值為 null 的屬性（讀回時省略）外與送出內容相同；Params、DayTiers、FeeTiers 的 key 大小寫不變，Params 裡的 null 保留
- [ ]  起日改晚再存：舊版迄日 = 新起日前一天、新版迄日空白、Revision 接續
- [ ]  同一 Revision 連送兩次，第二次 409；DTO 讀完現行版後、DAO 寫入前 Revision 被改掉，也回 409
- [ ]  已有未來起日版本時，/Current 回未來那一版，/Effective 依日期回當日有效版
- [ ]  400／404／409 的 body 都是 ApiErrorResponse，含 TraceId；400 列出全部錯誤
- [ ]  未帶 $top 最多 50 筆；$top=500、$select、$expand 回 400
- [ ]  回應 PascalCase、日期 YYYY-MM-DD、null 不輸出
- [ ]  Controller、DTO 不持有 DbContext
- [ ]  dotnet test 全部通過，沒有新增失敗

---

## 要做的事

**資料與存取**

- [ ]  Model：`POCO/V1/AddOn/AddOnConfig.cs`（9 個型別＋`AddOnConfigRevision`）
- [ ]  `ClaimValidatorDbContext`：DbSet、collection、主鍵、OwnsOne、HasConversion、concurrency token；另加 `AddOnConfigRevisions`（add_on_config_revisions）
- [ ]  DAO `IAddOnConfigSL`／`AddOnConfigSL`：Get、GetCurrentAsync、GetEffectiveAsync、GetRevisions、SaveVersionAsync（含寫編輯紀錄）
- [ ]  `MockAddOnConfigSL`（也要比對 Revision、寫編輯紀錄）
- [ ]  `EnsureAddOnConfigIndexes`＋`Program.cs` 呼叫

**業務與 API**

- [ ]  DTO 型別：`AddOnConfigParameter`（巢狀型別都拒絕未知欄位）、`AddOnConfigResponse`、`ApiErrorResponse`
- [ ]  DTO `AddOnConfigSL`：SaveAsync、GetCurrentAsync、GetEffectiveAsync
- [ ]  `AddOnConfigValidator`＋`AddOnConfigValidationFilter`
- [ ]  `AddOnConfigApiController`：五支 API、EnableQuery、ProducesResponseType、upsert XML doc
- [ ]  `ServiceCollectionExtensions` 註冊（Mock／正式）

**測試與收尾**

- [ ]  `AddOnConfigSLTests`：版本切換、樂觀鎖、並行、醫令歸屬、Params 讀回逐位元相同、00105B 實際設定
- [ ]  `AddOnConfigValidatorTests`：與前端 validate.js 同輸入對照
- [ ]  `AddOnConfigApiTests`：200／400／404／409、分頁上限
- [ ]  正式模式實測：BSON 的 Id 位置、兩個索引、OrderCodes/any 查詢，附 MR
- [ ]  文件：`CLAUDE.md`、`CONTEXT.md`

不動：PayItem 相關檔案、Program.cs 全域 OData 設定、RuleSet 既有程式。版本影響：API version、SchemaVersion、TranslatorVersion 皆不 bump
