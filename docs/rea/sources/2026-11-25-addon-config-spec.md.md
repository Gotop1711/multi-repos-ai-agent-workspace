---
source: docs/assets/rea/2026-11-25-addon-config-spec.md
sha256: bb578575935a5affe1e615983acfc669a7ae20d674710e79129524a80efc19ee
bytes: 3633
extractor: verbatim
status: ok
received: AddOn-Config.md
---
# AddOn Config

加成頁的設定存進 kernel：前端送出的整份設定原樣保存，每次存檔留下編輯紀錄，使用者可以看到每次存了什麼

**概要**

本頁：設計重點、版本規則

**[Backend API](https://app.notion.com/p/Backend-API-422d534cae95811a93c0f17842e86e4a?pvs=21)**

API 規格、儲存邏輯、資料庫、要做的事

**[Frontend](https://app.notion.com/p/Frontend-422d534cae9581cfa9eac9ac8e19bb99?pvs=21)**

ui 加成頁要改的地方

---

### 本階段範圍

**要做**

- 存得進去：前端現有欄位全部保存，不丟欄位、不改大小寫
- 讀得回來：選醫令時載入現行設定
- 編輯紀錄：每次存檔留一份快照，畫面可回看每次的內容；不擋使用者修改
- 生效版本：後端保留依起日切版的機制，供日後加成試算依日期取成數

**不做**

- 複製到其他醫令（copy）
- 後端檢查端點（validate）、試算（AddOnEvaluate）
- 依申報資料計算加成點數
- 畫面改生效起日（起日維持唯讀）
- 編輯紀錄「還原成此版」、記錄是誰存的（系統尚無登入）
- 刪除版本、撤銷未來版本
- 不動支付標準（PayItem）任何程式

---

### 設計重點

**編輯紀錄**

每次存檔成功就多一筆快照（第幾次存檔、時間、整份內容），存在 add_on_config_revisions；存檔失敗不留紀錄

**生效版本（後端保留）**

複合主鍵 {Id, EffectiveFrom}，規則同 RuleSet。畫面不開放改起日，所以目前每次存檔都是同起日覆寫

**樂觀鎖**

每次存檔帶 Revision，與現行版不同回 409「設定已被更新，請重新載入」。兩個分頁同時改，後存的人會收到提示

**同一醫令只屬一份現行設定**

多個醫令可共用一份設定（OrderCodes），但同一醫令不能同時出現在兩份現行設定

**錯誤格式統一**

400／404／409 一律回 ApiErrorResponse（TraceId、Status、Title、Errors），是第一個採用規範錯誤格式的端點

### 版本範例　醫令 00105B

畫面不開放改起日，實際只會發生前兩列與「別人已先存」；其餘各列是後端保留的生效版本行為，日後試算時才用得到

| 情境 | 送出 | 資料庫變成 |
| --- | --- | --- |
| 第一次設定 | Id = null、EffectiveFrom 2021-03-01、Revision 0 | 新增一版：Id 00105B、Revision 1、迄日空白（現行）；編輯紀錄第 1 筆 |
| 同起日再改 | EffectiveFrom 2021-03-01、Revision 1 | 覆寫同一版，Revision 2，建立時間保留；編輯紀錄第 2 筆，第 1 筆仍看得到改前內容 |
| 公告調整成數 | EffectiveFrom 2026-07-01、Revision 2 | 舊版迄日 2026-06-30；新增 2026-07-01 起的新版，Revision 3 |
| 起日填太早 | EffectiveFrom 2020-01-01 | 不寫入，400 |
| 別人已先存 | Revision 仍是 2 | 不寫入，409；編輯紀錄不增加 |
| 預先建立下一期公告 | EffectiveFrom 為未來日期 | 照常關閉舊版、新增新版；依日期查詢時今日仍取舊版 |
| 新版拿掉共用醫令 | OrderCodes 少了 00106B | 00106B 自新起日起無加成設定；舊版仍保留含 00106B 的 OrderCodes |

編輯畫面要載入**現行版**（/Current），不是今日有效版（/Effective）。已預先建立未來起日的新版時，今日有效的是舊版，拿舊版編輯再存一定失敗

---

版本影響：API version、SchemaVersion、TranslatorVersion 皆不 bump

[Backend API](https://app.notion.com/p/Backend-API-422d534cae95811a93c0f17842e86e4a?pvs=21)

[Frontend](https://app.notion.com/p/Frontend-422d534cae9581cfa9eac9ac8e19bb99?pvs=21)
