---
source: docs/assets/rea/rea-kernel/2026-11-05-payitem-api-spec.md
sha256: 00f449575f6ed4831d6182311b2b7b869cac4b80419f94c80718b6105e12a7e3
bytes: 12762
extractor: verbatim
status: ok
received: 2026-11-05-payitem-api-spec.md
---
# PayItem（診療項目查詢 API）

<aside>
🎯

**新增唯讀端點** `GET /api/v1/PayItem`**（OData）**，讀 Oracle 支付標準（`MHCT_PAYITEMS` ＋ `MHCT_PAYMENT`），每個診療項目回一筆，取代舊 `Payment/Item/Get` 與 `Payment/Detail/Get`。

</aside>

<aside>
⚠️

**實作時最容易出錯的三件事**

1. 每個項目取**今日有效版**，沒有才取起日最大者（見「查詢邏輯」）
2. 取版＋join＋OData 篩選必須在 Oracle **整段轉成一句 SQL**；Mock 測試抓不到這個問題（見「寫法限制」）
3. Label 用條件運算式投影（轉成 SQL `CASE`），不可用 `switch`／Dictionary（見「Label 對照」）
</aside>

| 項目 | 內容 |
| --- | --- |
| 功能範圍 | `docs/Features.md` §3：`REANC1001N01` 清單、`N02` 明細、`N08` 代碼選單 |
| 來源 | 舊專案 `NhiDeclareVerify` 之 `PaymentController`；只移植功能，不沿用舊 API 形狀 |
| 狀態 | needs-triage（2026-11-02） |
| repo 正本 | `.scratch/payitem-api/spec.md`（兩邊不一致時以 repo 為準） |

---

## 背景

- 前端設定規則前要先選診療項目（醫令代碼），並看它的支付標準（名稱、點數、章節、類別、公告）。
- 舊 API 全是 `POST` 查詢、自訂分頁、Controller 直接持有 `DbContext`，不符 API-Guideline；屬性名也和 kernel 詞彙表不一致（醫令代碼叫 `OrderCode`，多語系用 `Zh_tw`／`En_us`）。
- 舊 `ExecutionScope/Item/Get` **不移植**：內容已由 `GET /api/v1/Options/PxxtCode/PBA/{DataType}` 提供。
- 舊「規則生效日期歷史」**不併入**：Oracle 與 MongoDB 無法在同一個 `IQueryable` join，前端改查 `GET /api/v1/RuleSet`。

---

## 端點

| 項目 | 內容 |
| --- | --- |
| 路由 | `GET /api/v1/PayItem`，硬編 `[Route("api/v1/PayItem")]` |
| 回應 | `200`，`PayItem[]` |
| `[EnableQuery]` | `PageSize = 50`、`MaxTop = 200`；`AllowedQueryOptions` 為 Filter、OrderBy、Top、Skip、Select |
| 開放 | `$filter`、`$orderby`、`$top`、`$skip`、`$select`（來源為 Oracle，可投影；選單用） |
| 不開放 | `$expand`、`$count`（未設 EDM，`$count` 不會帶出總數，開放反而誤導） |
| 預設排序 | 無 `$orderby` 時依 `OrderCode` 升冪 |
| 錯誤 | OData 語法錯誤由框架回 `400`（`ProblemDetails`，屬既有落差 `G-01`／`G-05`，本票不處理） |

### 常用查詢

| 用途 | Query |
| --- | --- |
| 選單（關鍵字） | `?$select=OrderCode,NameZh_tw&$filter=contains(OrderCode,'{kw}') or contains(NameZh_tw,'{kw}')&$orderby=OrderCode` |
| 明細（分頁） | `?$filter=…&$orderby=OrderCode&$top={PageSize}&$skip={(PageNumber-1)*PageSize}` |
| 指定多個代碼 | `?$filter=OrderCode in ('09001C','09002C')` |

---

## 回應欄位（PayItem）

| 屬性 | 型別 | 來源 | 說明 |
| --- | --- | --- | --- |
| `OrderCode` | `string` | `MHCT_PAYITEMS.TREAT_CODE` | 必填；即 `RuleSet.OrderCode` |
| `PayStartDate` | `DateOnly` | `MHCT_PAYITEMS.PAY_S_DATE` | 本版實施日期 |
| `PayEndDate` | `DateOnly` | `MHCT_PAYITEMS.PAY_E_DATE` | 本版停止日期 |
| `NameZh_tw` | `string?` | `MHCT_PAYITEMS.CURE_CNAME` |  |
| `NameEn_us` | `string?` | `MHCT_PAYITEMS.CURE_ENAME` |  |
| `Note` | `string?` | `MHCT_PAYITEMS.CURE_MEMO` |  |
| `PayPrice` | `int?` | `MHCT_PAYITEMS.PAY_PRICE` | 保留 null（舊版轉 0） |
| `PayPriceOld` | `int?` | `MHCT_PAYITEMS.PAY_PRICE_OLD` | 同上 |
| `DocumentNo` | `string?` | `MHCT_PAYITEMS.NO` | 公文文號 |
| `AnnType` | `string?` | `MHCT_PAYITEMS.ANN_TYPE` | 代碼 |
| `AnnTypeLabel` | `string?` | 同上 | 對照表 D |
| `ChapterCode` | `string?` | `MHCT_PAYMENT.TREAT_CHAP_CODE` |  |
| `TreatType` | `string?` | `MHCT_PAYMENT.TREAT_TYPE` | 代碼 |
| `TreatTypeLabel` | `string?` | 同上 | 對照表 A |
| `CureFeeType` | `string?` | `MHCT_PAYMENT.CURE_FEE_TYPE` | 代碼 |
| `CureFeeTypeLabel` | `string?` | 同上 | 對照表 B |
| `CntType` | `string?` | `MHCT_PAYMENT.CNT_TYPE` | 代碼 |
| `CntTypeLabel` | `string?` | 同上 | 對照表 C |
| `IsInspPartExcluded` | `bool` | `MHCT_PAYMENT.EXCLD_INSP_PART = 'Y'` | 無主檔資料時為 `false` |
- 兩表都有 `CURE_CNAME`、`CNT_TYPE`、`CURE_FEE_TYPE`、`TREAT_CHAP_CODE` 等同名欄位，**依上表取**（與舊 `PaymentService` 相同）。
- null 屬性不輸出（`WhenWritingNull`），舊版補空字串的行為取消。

### Label 對照（點開）

照搬舊 `PaymentService`；未列之值，Label 回原代碼。

<aside>
⚠️

必須在 `IQueryable` 投影內用條件運算式（`x == "1" ? "西牙醫" : x == "2" ? … : x`）產生，讓 Oracle 轉成 `CASE`。用 `switch` 或 Dictionary 會無法轉譯，`$filter`／`$orderby` 失效。

</aside>

**A. TreatType**

| 值 | Label |
| --- | --- |
| `1` | 西牙醫 |
| `2` | 預防保健 |
| `3` | 中醫 |
| `4` | 其他 |

**B. CureFeeType**

| 值 | Label |
| --- | --- |
| `01` | 01-診查費 |
| `02` | 02-病房費 |
| `03` | 03-管灌膳實費 |
| `04` | 04-檢查費 |
| `05` | 05-放射線診療費 |
| `06` | 06-治療處置費 |
| `07` | 07-手術費 |
| `08` | 08-復健治療費 |
| `09` | 09-血液血漿費 |
| `10` | 10-血液透析費 |
| `11` | 11-麻醉費 |
| `14` | 14-藥事服務費 |
| `15` | 15-精神治療費 |
| `16` | 16-注射技術費 |

**C. CntType**

| 值 | Label |
| --- | --- |
| `1` | 醫學中心 |
| `2` | 區域醫院 |
| `3` | 地區醫院 |
| `4` | 診所 |

**D. AnnType**

| 值 | Label |
| --- | --- |
| `1` | 新增 |
| `2` | 修訂 |

---

## 查詢邏輯

| 步驟 | 做什麼 | 規則 |
| --- | --- | --- |
| 1 | 取版 | 每個 `TREAT_CODE` 取今日有效版（`PAY_S_DATE <= 今日 <= PAY_E_DATE`）；沒有（尚未實施或已停用）則取 `PAY_S_DATE` 最大者。暫定，待業務確認（Q1） |
| 2 | 關聯主檔 | `MHCT_PAYITEMS` **left join** `MHCT_PAYMENT` on `TREAT_CODE`；主檔欄位可為 null |
| 3 | 投影 | 依「回應欄位」組 `PayItem`，Label 用條件運算式 |
| 4 | OData | 由 `[EnableQuery]` 疊上 `$filter`／`$orderby`／`$top`／`$skip` |

| 補充 | 規則 |
| --- | --- |
| 今日 | 台灣時區日期，在 DTO 算好當參數傳入；不用 SQL 的 `SYSDATE` |
| 主鍵 | `MHCT_PAYITEMS` 為 `(TREAT_CODE, PAY_S_DATE)`、`MHCT_PAYMENT` 為 `TREAT_CODE`（依舊專案 DbContext），join 後每個項目恰一筆 |
| 大小寫 | `contains` 在 Oracle 區分大小寫（與舊版相同） |
| 唯讀 | 一律 `AsNoTracking()`，不得寫入 |
| 舊版差異 | 舊 `Detail/Get` 為 inner join、`Item/Get` 不 join；統一為 left join |

### 寫法限制

<aside>
🚫

步驟 1～4 在正式模式下**必須轉成一句 SQL**，不得落到記憶體執行。Mock 模式用記憶體資料，寫錯也會過測試，所以 MR 要附 `ToQueryString()` 輸出當證據。

</aside>

| 項目 | 規則 |
| --- | --- |
| 取版寫法 | 相關子查詢：`PaySDate` 等於「同 `TreatCode` 今日有效版之 `Max(PaySDate)`」，無則等於「同 `TreatCode` 之 `Max(PaySDate)`」，兩個子查詢以 `??` 串接 |
| 不得使用 | `GroupBy(...).Select(g => g.OrderBy(...).First())`：Oracle provider 不保證可轉譯 |
| 驗證 | MR 附正式模式 `ToQueryString()` 輸出（含一組 `$filter`），確認為單一 SQL |

對應 SQL：

```sql
WHERE a.PAY_S_DATE = NVL(
  (SELECT MAX(x.PAY_S_DATE) FROM MHCT_PAYITEMS x
    WHERE x.TREAT_CODE = a.TREAT_CODE
      AND x.PAY_S_DATE <= :Today AND x.PAY_E_DATE >= :Today),
  (SELECT MAX(y.PAY_S_DATE) FROM MHCT_PAYITEMS y
    WHERE y.TREAT_CODE = a.TREAT_CODE))
```

---

## 實作檔案

| 層 | 檔案 | 內容 |
| --- | --- | --- |
| Model | `POCO/V1/MhctPayitem.cs` | 用到之 `MHCT_PAYITEMS` 欄位；`TreatCode`、`PaySDate` 為 `required`（複合主鍵） |
| Model | `POCO/V1/MhctPayment.cs` | 用到之 `MHCT_PAYMENT` 欄位；`TreatCode` 為主鍵 |
| Model | `Context/OracleDbContext.cs` | 新增 `DbSet<MhctPayitem> MhctPayitems`、`DbSet<MhctPayment> MhctPayments` 及欄位對應（`#region 支付標準`） |
| DAO | `Interface/V1/IPayItemSL.cs` | `IQueryable<MhctPayitem> GetPayitems()`、`IQueryable<MhctPayment> GetPayments()` |
| DAO | `Implementation/V1/PayItemSL.cs` | 讀 `OracleDbContext`，`AsNoTracking()`（比照 `ClaimSL`） |
| DAO | `Implementation/V1/MockPayItemSL.cs` | 記憶體集合 + `AsAsyncQueryable()`（比照 `MockClaimSL`）；`Insert(...)` 供測試塞資料（比照 `MockOptionSL`） |
| DTO | `Specification/V1/PayItem.cs` | 回應 record |
| DTO | `Interface/V1/IPayItemSL.cs`、`Implementation/V1/PayItemSL.cs` | `IQueryable<PayItem> Get()`：步驟 1～3 |
| API | `Controllers/V1/PayItemApiController.cs` | `IQueryable<PayItem> Get() => _PayItemSL.Get();` |
| API | `Extensions/ServiceCollectionExtensions.cs` | Mock／正式各註冊 DAO；DTO 註冊 `IDto.IPayItemSL` |
| Test | `WebApplicationFactory.cs` | 以 `MockPayItemSL` 塞測試資料 |

<aside>
📅

**日期型別**：`PAY_S_DATE`／`PAY_E_DATE` 在 POCO 宣告為 `DateOnly`（`HasColumnType("DATE")`），讓 `$filter=PayStartDate ge 2026-01-01` 可轉 SQL。kernel 其他 Oracle POCO 用 `DateTime`，這裡是刻意不同；若實測無法對應，改為 POCO 用 `DateTime`、DTO 投影時轉 `DateOnly`，並在 MR 說明日期 `$filter` 的限制。

</aside>

---

## 測試

**PayItemSLTests**

| 情境 | 預期 |
| --- | --- |
| 同一項目有過去、今日有效、未來三版 | 回今日有效版 |
| 只有未來版（尚未實施） | 回起日最大者 |
| 全部版本已停用 | 回起日最大者 |
| 無主檔資料 | 仍回傳，主檔欄位為 null、`IsInspPartExcluded = false` |
| 各對照表代碼 | Label 正確；未列代碼回原值 |
| `EXCLD_INSP_PART` | `'Y'` → `true`，其他 → `false` |

**PayItemApiControllerTests**

| 情境 | 預期 |
| --- | --- |
| `GET /api/v1/PayItem` | `200` |
| `$filter=contains(NameZh_tw,'…')` | 只回符合者 |
| `$select=OrderCode,NameZh_tw` | 只含兩欄 |
| 未帶 `$top` | 最多 50 筆 |
| `$top=500` | `400`（超過 MaxTop） |
| `$expand`、`$count` | `400` |

---

## 驗收標準

- [ ]  Mock 模式（`MockData:Enabled = true`）與正式模式（Oracle）皆可運作
- [ ]  MR 附正式模式 `ToQueryString()` 輸出，證明為單一 SQL
- [ ]  舊 `Item/Get`、`Detail/Get` 的每種查詢都能用 OData 重現（見「舊 API 對照」）
- [ ]  Controller、DTO 不持有 `DbContext`；SQL／資料表名只出現在 DAO 與 Model
- [ ]  屬性 PascalCase、日期 `"YYYY-MM-DD"`、null 不輸出
- [ ]  上方測試全數通過，`dotnet test` 無新增失敗
- [ ]  文件同步：`CLAUDE.md`「API 端點」表加一列；`CONTEXT.md` 加「診療項目（PayItem）」詞條；`docs/Features.md` §3 之 `N01`／`N02`／`N08` 改 ✅ 並註明端點；Notion 依 `docs/agents/notion-sync.md` 同步

## 版本影響

| 版本 | 是否 bump | 理由 |
| --- | --- | --- |
| API version（`v1`） | 否 | 新增端點，非破壞性 |
| `SchemaVersion` | 否 | 不動 RuleSchema |
| `TranslatorVersion` | 否 | 不動 Translator |

---

## 舊 API 對照（前端改接、驗收比對用）

**端點**

| 舊 | 新 |
| --- | --- |
| `POST /api/v1/Payment/Item/Get`（body `{ Keyword }`） | `GET /api/v1/PayItem` ＋ `$select`（選單） |
| `POST /api/v1/Payment/Detail/Get`（body 篩選＋分頁） | `GET /api/v1/PayItem` ＋ `$filter`／`$top`／`$skip`（明細） |
| `POST /api/v1/Payment/ExecutionScope/Item/Get` | 不移植，改用 `GET /api/v1/Options/PxxtCode/PBA/{DataType}` |

**請求參數**

| 舊參數 | OData |
| --- | --- |
| `ItemCodes: string[]` | `$filter=OrderCode in ('09001C','09002C')` |
| `Keyword` | `$filter=contains(OrderCode,'x') or contains(NameZh_tw,'x') or contains(NameEn_us,'x') or contains(Note,'x')` |
| `NameZh`／`NameEn`／`Note` | `$filter=contains(NameZh_tw,'x')`／`contains(NameEn_us,'x')`／`contains(Note,'x')` |
| `PageNumber`／`PageSize` | `$skip`／`$top` |
| 無任何條件時回空集合 | **取消**；改由預設 50 筆限制 |

**回應屬性**

| 舊 | 新 |
| --- | --- |
| `ItemCode` | `OrderCode` |
| `StartDate`／`EndDate` | `PayStartDate`／`PayEndDate` |
| `NameZh`／`NameEn` | `NameZh_tw`／`NameEn_us` |
| `Chapter` | `ChapterCode` |
| `ItemCategory`／`ItemFeeCategory`／`ItemLevel` | `TreatTypeLabel`／`CureFeeTypeLabel`／`CntTypeLabel`（另增代碼欄位） |
| `FeePoint`／`OriginalFeePoint` | `PayPrice`／`PayPriceOld` |
| `DocumentCode` | `DocumentNo` |
| `AnnounceType` | `AnnTypeLabel`（另增 `AnnType`） |
| `IsCheckFeeExcluded` | `IsInspPartExcluded` |
| `Id` | **移除**（OData 分頁不需要） |
| `RuleStartDate`／`RuleEndDate`／`RuleDateHistory` | **移除**；改查 `GET /api/v1/RuleSet?$filter=OrderCode eq '{OrderCode}'&$orderby=RuleStartDate desc` |
