---
source: docs/assets/rea/rea-ui/2026-11-30-206-main-setting-text-box.png
sha256: c58527c35a709166fae3376859ae6d2403ee417d812385ed4e4491af737835ea
bytes: 629283
extractor: vision-ocr
status: ok
received: 4.png
pictures: 2026-11-30-206-main-setting-text-box.png.p1.jpg
---
<!-- page 1 (ocr) · picture: 2026-11-30-206-main-setting-text-box.png.p1.jpg -->
REA 雛型系統
210.59.250.145:8081/payment
A Not Secure
个
項目代
206_限專任醫師執行
儲存…
上次更新時間：一
新增群組
共1個群組
*群組名稱 群組1
醫
且或
排除
符合
（或）
檢核範圍
加入條件
④點擊新增檢核範圍
參考欄位
病
① 醫令執行起日×
② 治療結束日×
～ （其他條件皆不成立時的預設行為）
參考日期
新增條件群
③ 就醫日期 ×
（其他條件皆不成立時的預設行為）
新增條件群
醫師角色
② 處方醫師 ×
① 執行醫師×
主設定
其
NonRemotePrimaryCare
適用院所
Main
目1
Elements
Sources
Performance
Console
Network
MemonV
Lighthouse
Application
女
Q
V Disable cache
V Keep log
No throttling
山
7.
Name
Initiator
Preview
Headers
Timing
Response
"限專任醫師執行"
Label：
#RuleSchema
~ MainFields： ［｛value：
"String"，m｝］
"HospScope"，Label："適用院所"，Type：
｛｝ Payltem？$filter=contains（OrderCode，%27123%27）+or+C..rby=OrderCod...
~0：｛value："HospScope"，Label："適用院所"，Type： "String"，..｝
•｝ Payltem？$filter=contains（OrderCode，%27123%27）+or+C...rby=OrderCod...
• Constraints： ［｛Type： "Required"，Message："必填欄位"｝］
Default："NonRemotePrimaryCare"
｛｝ Payltem？$filter=OrderCode+in+（%2700123C%27） &$orderby=OrderCode...
Label："適用院所"
# RuleSet？$filter=OrderCode+in+（%2700123C%27） &$orderbv=OrderCode....
> Options：［｛value： "All"，Label："無限制”｝，｛Value： "NonRemotePrimaryCare"，Label："除山地離島地區之外基層院所"｝］
｛ RuleSet？$filter=OrderCode+eq+%2700123C%27&$orderby=RuleStartDa...
Type："String"
心 132
Value： "HospScope"
> ReferenceFields：［｛Value： "ReferenceDates"，Label： "參考日期"，Type："StringArray"...｝，..］
Value: m206m
10 /27 requests
905 kB / 3,286 kB resources
909 kB / 3.298 kB transferred
