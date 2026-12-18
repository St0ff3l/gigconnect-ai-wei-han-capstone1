# GigConnect Capstone Project I（PRJ63504）个人报告整改清单

- **文档对象**：`GigConnect_Ai_Wei_Han_Capstone1.docx`
- **作者 / 角色**：Ai Wei Han（0378704）｜Group 64｜AI Engineer
- **核对基准**：小组立项书 `GigConnect_Capstone_Proposal-Group 64.pdf` + 团队代码与架构仓库 `GigConnect-team-main`（截至 2026-12-10 决议）

---

## 0. 总体评估

你的报告**整体大方向和个人分工边界是正确的**：
1. 准确对齐了团队 `D-06`（`docs/minutes/2026-11-16-pending-decisions.md`）与 `ADR-10`（`"No advanced AI"`）调整后的个人三大模块：**① 基于规则的 Top Matches 排序（`FR-08`）**、**② 工人可靠性评分（`BR-12`）**、**③ eKYC 第三方身份核验集成与置信度阈值（`FR-03` / `FR-04`）**，并同步了 12 月 10 日的 `ADR-17` 独立 Admin Web 端和 `browse-jobs` 模糊坐标隐私规则。
2. 严守了 **Capstone 1（研究与目标设计）** 与 **Capstone 2（开发实现与评估）** 的阶段边界，如实指出现有 `rankJobs` 和 `MockEkycProvider` 仅为桩代码/Mock，没有编造虚假实验结果。

但目前文档中存在**几处严重的草稿残留穿帮、多处算法/架构逻辑漏洞、图表视觉错误、病句口语化以及 Word 排版硬伤**。请按以下 **P0 → P4 优先级**逐条勾选整改。

---

## P0：致命穿帮与提交红线（必须第一优先处理）

- [ ] **1. 删除 Abstract 页底部的“草稿范围说明框”**
  - **位置**：第 2 页 `ABSTRACT` 正文最下方带边框的单行表格。
  - **问题原文**：`Scope: Chapter 1 is an editable adaptation of the supplied group proposal. Chapters 2–4 present individual research and target designs...`
  - **原因**：正式学术报告摘要页绝不能保留这种文档编写说明框，属于一眼穿帮的草稿痕迹。

- [ ] **2. 删除 Appendix A 表 A.1 第一行的“待替换提醒”，并核对全组统一的 Chapter 1**
  - **位置**：第 76 页 `APPENDIX A` 中 `Table A.1` 第一行（`Chapter 1 group project baseline`）。
  - **问题原文**：`Editable adaptation of supplied proposal; use the final group-approved common text for submission.`
  - **特别注意**：虽然小组要求 Chapter 1 全组统一，但**你当前 `.docx` 里的 Chapter 1 并不是小组原版 Proposal 原文**，而是被改写成了第三人称转述（大量出现 *"This chapter presents the original Group 64 proposal baseline..."*、*"The proposal cites a study..."*），且删掉了原 Proposal 的 Figure 1 架构图、9 平台对比表和权重分工表，`Figure 1.1` 头像也全是灰框 `Photo` 占位符。
  - **整改动作**：
    1. 删掉 `Table A.1` 第一行这句草稿提醒；
    2. **立刻跟组长（Ahmad Ali Algarni）确认其他 4 位组员提交的 Chapter 1 原文版本**，直接替换成全组一字不差的统一版 Chapter 1，避免全组只有你的 Chapter 1 文本不一致。
    3. 封面标题目前仍是 `GigConnect: A Timetable-Aware Part-Time Job Platform...`，而第 2–4 章已不含课表识别。如果全组统一保留原注册标题，请在 **Section 2.1 第一段明确写清立项后的范围变更原因**（见下方参考英文），让评阅老师理解为何标题带 Timetable 而你的个人章节做的是 `D-06` 三个模块：
       > **Section 2.1 开头可直接替换的过渡段参考**：
       > *"While Chapter 1 retains the shared Group 64 proposal baseline under the project's registered title, subsequent client constraints ('No advanced AI', ADR-10) removed machine-learning ranking and timetable clash detection from the target platform scope (GigConnect Team, 2026a). Under leader decision D-06 recorded on 16 November 2026, the AI Engineer's individual scope was formally reallocated to three deterministic and integration modules: rule-based Top Matches job ranking (FR-08), worker reliability scoring (BR-12), and external eKYC provider integration including confidence-threshold routing to human review (FR-03, FR-04 and ADR-14) (GigConnect Team, 2026b). Chapters 2 to 4 present the literature review, system analysis and target system design for these three assigned modules in Capstone Project I, in preparation for full implementation and empirical evaluation in Capstone Project II."*

- [ ] **3. 删除第 2.2 节凭空出现的幽灵引用 `Figure 2.1.`**
  - **位置**：Section `2.2 Digital Labour Platforms and Job Discovery` 第一段倒数第二句前。
  - **问题原文**：`...source of incomplete or difficult-to-compare job information. Figure 2.1. Research on platforms suggests...`
  - **原因**：整篇报告根本不存在 `Figure 2.1`（图表目录直接从 `Figure 1.2` 跳到 `Figure 3.1`），直接删掉 `Figure 2.1.` 即可。

- [ ] **4. 消灭“全文零图表引用”与“光头表格”（全部 22 张图 + 40 张表）**
  - **问题**：目前从 `Figure 1.1` 到 `Figure 4.14`、从 `Table 1.1` 到 `Table A.1`，**没有任何一张图或表在正文中被引用过**（没有一句 *"as illustrated in Figure 4.1"* 或 *"Table 3.2 summarises..."*）。此外以下小节标题下方**只有一张裸表，连一句正文都没有**：
    - `3.3 Stakeholder Analysis`（只有 `Table 3.1`）
    - `3.5 Non-Functional Requirements Analysis`（只有 `Table 3.3`）
    - `3.8 Feasibility Study`（只有 `Table 3.10`）
    - `3.10 SWOT Analysis`（只有 `Table 3.11` 和 `Table 3.12`）
    - `4.8 Implementation Preparation and Outstanding Decisions`（标题下直接顶着 `Table 4.16`）
  - **整改动作**：
    1. 为上述“光头表格”小节各补上 1 段 3–5 句的引导与关键结论分析；
    2. 确保第 2–4 章每一张图（`Figure 3.1`–`4.14`）和每一张表（`Table 2.1`–`4.17`、`Table A.1`）都在紧邻它的上文正文中被明确点名引用至少一次。

- [ ] **5. 规避组内 `D-05` / `Decision Register §12` 图表撞车风险，并修正 `Figure 4.2` 与 `Table A.1` 的自相矛盾**
  - **背景**：仓库 `architecture/00-decision-register.md` §12 与 `D-05` 规定数据库 ERD、类图、全局状态机归系统架构师（Abdullah）的第 3–4 章。你在 Risk `R10` 中也写明不与队友的物理 ERD 重叠。
  - **具体问题**：
    1. `Figure 4.2` 直接叫 `"Role-specific logical ERD"`，且 C 区照搬了 `verification.prisma` 的表结构与 `PK/FK` 标注；
    2. **前后矛盾**：`Table A.1` 最后一行写 *"planned entities are shown as **dashed**"*（虚线），但 `Figure 4.2` 实际画的是**实线黄底框**（图注写 *"Yellow entities are planned or proposed"*）。
  - **整改动作**：
    1. 保留 `Figure 4.2`（个人设计章必须有数据视图），但建议改名为 **"AI-Scope Conceptual Domain Data View and Cross-Module Dependencies"**，去掉非本模块表的物理 `PK/FK` 字样，强调是通过所属模块的 Application Service 读取的逻辑数据契约；
    2. 把 `Table A.1` 最后一行的 `"shown as dashed"` 改为 `"highlighted in yellow"`（或给图 4.2 黄色框加上虚线边框），消除图文矛盾；
    3. 把 `Figure 4.11` 的标题与正文聚焦在 **"eKYC Adapter Outcome Routing and Verification Case Lifecycle"**，强调你的置信度路由与重试策略，避免像是在照抄全局状态机。

---

## P1：第 2–4 章核心技术与算法逻辑漏洞（答辩与评分重点）

### 模块 1：Rule-Based Top Matches Ranking（Section 4.4）

- [ ] **6. 修正 Section 4.4.5 & Table 4.5 过于脆弱的“一票否决式”技能缺失规则**
  - **位置**：Section `4.4.5`（`remove K when the student skill context or complete canonical mapping is unavailable for any candidate`）及 `Table 4.5` 第 3 行（`Unmapped requirements for one job -> Disable skill criterion across the request`）。
  - **逻辑漏洞**：仓库 `api/prisma/schema/jobs.prisma` 中 `Job.requirements` 是雇主自由填写的 `String[]`（代码注释示例正是 `"Closed-toe shoes"`）。在真实 200 个候选岗位里，**几乎必然存在至少 1 个岗位**只填了着装/交通条件（映射出 0 个标准技能）或包含未收录词条。按你现在的规则，只要 200 个岗位里有 1 个无法映射，`K`（占 40% 权重的首要特征）就会在**整次请求中对全部 200 个岗位失效**；一旦学生没设软偏好 `G` 和目标薪资 `P`，Top Matches 在 99% 的真实请求下都会直接退化成默认距离排序！
  - **整改建议**：修改缺失值规则为两层区分：
    1. **请求级禁用 `K`**：仅当**学生本人的 Profile 未填写任何技能**时，才对整次请求移除 `K` 并对剩余权重归一化；
    2. **单岗位级处理**：若某岗位的 `requirements` 经 `SkillMapper` 识别后**不含任何技能类要求**（例如仅含着装说明或为空），不应废掉其他岗位的 `K`，可赋予该岗位中性技能分（如 `K = 0.5` 或因无技能门槛记 `K = 1.0`，并在理由模板中不输出技能匹配标签；需在文中明确你选哪一种并解释原因）。

- [ ] **7. 明确软性类别偏好 `G` 和目标时薪 `P` 的数据来源**
  - **位置**：Section `4.4.2`（`Table 4.1`）、`4.4.4`、`4.4.9`。
  - **问题**：现有仓库 `BrowseJobsQueryDto` 和 `StudentProfile` 中只有硬过滤条件（`category`、`minPayRateSen`），并没有 `preferredCategory` 或 `targetHourlyRateSen` 字段，且 `Figure 4.12` 原型图中也没有设置入口。
  - **整改建议**：在 `4.4.2` 和 `4.4.9` 明确提出接口扩展方案——例如在 `BrowseJobsQueryDto`（或 `StudentProfile`）中新增可选参数 `preferredCategory?: JobCategory` 与 `targetPayRateSen?: number`，并说明其与硬过滤条件 `category` / `minPayRateSen` 的互斥或分层关系。

- [ ] **8. 修正 `Figure 4.4` 与 Top Matches 章节脱节的问题**
  - **位置**：Section `4.4.3` 中的 `Figure 4.4`。
  - **问题**：图 4.4 倒数第二个框写的是 `"Rank candidate using distance / No exact coordinates"`，只提了距离排序，漏掉了 Top Matches 的多准则评分（`K, D, G, P`）。请把该框文字改为 `"Filter & rank candidates using approximate distance + profile/preference criteria (no exact coordinates)"`。

### 模块 2：Reliability Score（Section 4.5）

- [ ] **9. 解决“完成满 3 单但雇主未留星级评价时，分数永久 Pending”的边缘死锁**
  - **位置**：Section `4.5.2`、`Table 4.10` 第 2 行、`Table 4.11` Step 5。
  - **逻辑漏洞**：`BR-12` 规定完成 3 单后展示可靠性分 $R = 0.4C + 0.3P + 0.3(S/5)$。但由于评价（`FR-18`）非强制，学生可能准时完成了 5 单（`C = 100%`, `P = 100%`），却因雇主没打星导致 `stars` 为空，按你现在的规则该学生的可靠性分将一直被隐藏为 `Score pending`（同理，若按 `Table 4.9` 最后一行出现 3 单均无有效 `CheckIn` 但已完单，`P` 分母也为 0）。
  - **整改建议**：在 `4.5.2` 增加几句权衡说明：
    1. 明确即使总分 `R` 因缺少星级评价处于 `Pending`，雇主端申请人卡片（`FR-11`）**仍须照常展示客观完单数（Completed jobs）与准时率（On-time %）**，不让靠谱学生吃亏；
    2. 对比备选方案（对已有客观项 `0.4C + 0.3P` 按权重和 `0.7` 归一化并标注 *"No star ratings yet"*），解释为何维持 `BR-12` 固定权重或提交团队决策确认（`Table 4.16`）。

- [ ] **10. 补齐 `Figure 3.5`（DFD Level 1）图注遗漏的模块节点**
  - **位置**：Section `3.9` 中 `Figure 3.5` 图注。
  - **问题**：图注写 *"Processes 2.0 Verify users, 3.0 Manage jobs and 7.0 Manage reviews are directly relevant"*，漏掉了真正承载 `M8 Trust & Safety`（计算 `BR-12`）的 **`8.0 Handle reports and safety rules`**（以及提供预订和考勤数据源的 `4.0` 与 `5.0`）。请把 `8.0`（及作为上游数据源的 `4.0`、`5.0`）补进图注和正文中。

### 模块 3：eKYC Provider Integration（Section 4.6）

- [ ] **11. 补充现有代码中“学生一次提交生成 `STUDENT_ID` + `IDENTITY` 两个独立 Case”的真实机制**
  - **位置**：Section `4.6.2` 与 `Figure 4.9`。
  - **问题**：仓库 `api/src/modules/verification/verification.service.ts`（第 159–168 行）在学生提交学生证 + 自拍时，会在同一事务内创建 **2 个独立的 `VerificationCase`**（`STUDENT_ID` 调 `checkStudentId` 有效期 12 个月；`IDENTITY` 调 `checkIdentity` 不过期，两者通过 `VerificationCaseDocument` 共用学生证文件）。而 `4.6.2` 只写了 *"creates a VerificationCase"*。
  - **整改亮点**：结合你在 `3.7.2` 发现的“Sumsub 标准流程不支持大学签发的学生证”，在 `4.6.2` / `4.6.4` 点明这一**双 Case 解耦优势**——例如国民身份证/护照/自拍比对（`IDENTITY`）可由 eKYC 厂商自动审结，而大学学生证（`STUDENT_ID`）若厂商不支持或置信度不足，可独立返回 `UNCLEAR` 路由至 Light Admin 人工队列，互不阻塞。这会非常体现你读懂了真实代码！

- [ ] **12. 点破“静态图片直传存储桶”与“活体检测（Liveness / PAD）”的架构约束**
  - **位置**：Section `4.6.5.1` 末尾或新增一段放在 `4.6.3` / `4.6.7`。
  - **问题**：第 2.5.3 节强调了 `ISO/IEC 30107-3:2023` 活体检测，但目前后端 `createDocumentUpload` 只接收单张静态 `image/jpeg` 或 `image/png` 上传到私有桶，且 `EkycProvider` 的 `VERIFICATION_CHECKS` 枚举里只有 `PHOTO_CLEAR`、`NAME_MATCHES`、`ID_CURRENT`、`FACE_MATCHES`（没有 `LIVENESS`）。
  - **整改建议**：明确指出当前基于静态图片直传的架构**仅支持厂商侧被动式单帧活体检测（Passive single-image PAD）**；若 Capstone 2 所选厂商要求主动式活体（眨眼/转头视频流），则需引入厂商前端采集 SDK 并扩展 `VERIFICATION_CHECKS` 契约。

### 第 2–3 章文献与厂商对比补强

- [ ] **13. 增强第 2 章学术对比与第 3.7.2 节马来西亚本地 eKYC 厂商选型**
  - **Section 2.3.4 / 2.6**：`Table 2.1` 目前只是复述立项书里的 GoGet、StaffAny 等商业网站（偏竞品分析）。建议在 `2.3.4` 补 1 小段简要对比 **SAW 与 TOPSIS / AHP**（解释为何在候选集动态变化、需向学生直观解释分项贡献时，线性可加且无须依赖候选集极值重算的 SAW 比 TOPSIS 更稳定透明）。
  - **Section 3.7.2（`Table 3.9`）**：目前只对比了欧美厂商 Sumsub 和 Entrust。项目面向马来西亚且有 `ADR-12` 数据驻留与 PDPA 合规要求，建议在 `Table 3.9` 增加 1 列马来西亚本地代表性 eKYC 厂商（如 **Innov8tif EMAS eKYC** 或 **CTOS eKYC**，对大马 MyKad 识别与本地数据驻留支持更直接），形成三方对比。

---

## P2：图表与 UI 原型重绘清单（共 7 处视觉硬伤）

- [ ] **14. `Figure 4.9`（eKYC 时序图）——修正画反的客户端/服务端调用箭头（必改！）**
  - **错误**：第 `10. UNCLEAR: authorised review` 画成了后端 `Verification service` 向浏览器前端 `Admin app` 发起同步实线调用，等 `11. Review decision` 返回后才走 `12. Status / next action` 返回给用户 `Public app`。后端不可能主动调用前端网页，用户请求也不可能卡着等人工审核几小时！
  - **正确画法**：
    1. 厂商返回 `UNCLEAR` 后，`Verification service` 将状态存为 `IN_REVIEW (waitingOn = ADMIN)`，**立刻返回**当前状态（`IN_REVIEW`）给 `Public app`；
    2. 下方用水平分隔框（如 `opt / Asynchronous human review [outcome == UNCLEAR]`）画出 `Admin` 通过 `Admin app` **主动向 `Verification service` 发起**“查看待审队列”和“提交审核决定（Approve/Reject + reason）”的请求。

- [ ] **15. `Figure 4.8`（Reliability 时序图）——修复文字穿框与标题风格不统一**
  - **错误**：右上角第四个参与者方框 `"Booking / attendance / review services"` 的第一行文字超出了方框左右边界；且图 4.8 图片内部自带大标题 `"Reliability score — proposed sequence"` 和底部小字，而同系列的 `Figure 4.6`、`Figure 4.9` 均无内置标题。请调宽方框并去掉图片内部标题（统一由 Word 图注承载）。

- [ ] **16. `Figure 4.2`（数据关系图）——修复线条穿过文字 `"1 : N"`**
  - **错误**：底部 `C. eKYC` 区块最上方，从 `User` 指向 `Document` 的折线直接横穿 `"1 : N"` 文字中间（变成 `1-:-N`）。重排标签偏移量，并按第 5 条建议调整图名与图例。

- [ ] **17. `Figure 4.3`（组件/接口图）——改善比例与 UML 规范性**
  - **错误**：图片宽瘦比过大（`2045 × 423`，在 Word 中高度仅 `1.26 in`，字偏小），且用的是圆角流程图框而非 `Decision Register §11` 规定的 **UML 2.5 类图/组件图分栏框**（类名栏 + 属性栏 + 方法栏，`«interface»` 用虚线空心三角箭头实现）。建议改成双行排布的标准 UML 2.5 接口/类图。

- [ ] **18. `Figure 4.13`（Applicant Reliability 概念 UI）——拆分同屏互斥状态 + 修复文字贴边**
  - **错误**：同一张手机界面上方显示该申请人 `"89.7 / 100 — 9 completed bookings"`，最下方却又叠了一张 `"New worker — Fewer than 3 completions: Not enough history yet."` 卡片（同一个人不可能既满 9 单又不足 3 单！），且 `"Not enough history yet."` 紧贴卡片底边。
  - **改法**：画成左右并排的两张手机卡片状态对比：左图 `(a) Eligible worker (≥ 3 completed bookings)`，右图 `(b) New worker (< 3 completed bookings)`，并留足卡片底部内边距（padding）。

- [ ] **19. `Figure 4.12` & `Figure 4.14`（概念 UI）——修复文字贴边并补齐基本交互元素**
  - **错误**：`Figure 4.12` 第一张卡片底部的 `"Change filters"` 紧贴下边框几乎被裁切；三张 UI 图（`4.12`–`4.14`）顶部缺少返回箭头/状态栏，岗位卡片缺少可点击指示或操作按钮。建议对照仓库 `design/ui-reference/screens/` 的 Direction A 视觉规范微调间距和顶部导航栏。

- [ ] **20. `Figures 3.1–3.6`（团队共享架构图）——替换为仓库原版高清 PNG**
  - **错误**：你插入 Word 的 `Figures 3.1–3.6` 都被压缩到了最大边 `2047 px`，导致 `Figure 3.6`（`03-system-flow-activity--02-system-flow-onboarding-and-verification.png`）泳道里的文字模糊不清。
  - **改法**：仓库 `architecture/png/` 目录下的原图分辨率高达 `3984 × 4412 px`，非常清晰。先在 Word 设置中勾选 **“不压缩文件中的图像（Do not compress images in file）”**，再用 `architecture/png/` 下的原图重新替换 `Figures 3.1–3.6`。

---

## P3：学术英语语法、口语化、拼写与标点逐句修正

- [ ] **21. 重写 Section `4.5.3 Worked example` 的严重口语与语序错乱段（必改！）**
  - **原病句**：
    > *"Let's say a student has 10 eligible resolved bookings, and 9 are completed. **C = 9/10 = 0.90 Completion rate is.** Say eight out of nine attended bookings have an on-time check-in. So P = 8/9 = 0.8889. Let's say the average valid rating is 4.5 stars. Then S / 5 = 0.90 . Score = R = 0.4(0.90) + 0.3(0.8889) + 0.3(0.90) = 0.8967 or about 89.7 out of 100. This is an illustrative calculation and not a real user result."*
  - **可直接替换的规范学术英文**：
    > *"Consider an illustrative scenario in which a student has 10 eligible resolved bookings, of which 9 are completed, yielding a completion rate of C = 9/10 = 0.90. Suppose 8 of the 9 attended bookings have a valid on-time check-in, giving an on-time rate of P = 8/9 ≈ 0.8889, and the mean across valid received reviews is S = 4.5 stars, so S / 5 = 0.90. Applying BR-12 produces R = 0.4(0.90) + 0.3(0.8889) + 0.3(0.90) = 0.8967, or 89.7 on a 0–100 display scale (Table 4.8). These values are synthetic and are used solely to verify the arithmetic design."*

- [ ] **22. 消除缩写（Contractions）与第一/第二人称混用（`you` / `don't` / `Our findings`）**
  - **Section `2.4.2` 第一段**：`"This requires that you have reliable attendance data..."` → 改为 `"This requires reliable attendance data..."`
  - **Section `2.4.3` 第一段末句**：`"**Our findings** imply that a marketplace should consider review timing..."`（误把前人文献结论说成你自己的实验发现！）→ 改为 `"These studies imply that a marketplace should consider review timing..."`
  - **Section `4.5.2` 第二段**：`"...but that's not the same as a grace period..."` → 改为 `"...but that threshold is distinct from a punctuality grace period..."`
  - **Section `4.5.2` 第三段**：`"A lack of review doesn't mean a bad one so don't assume a zero star rating if there's no review."` → 改为 `"The absence of a review does not indicate poor performance; therefore, missing reviews must not be imputed as zero-star ratings."`

- [ ] **23. 修正其余语法病句、用词不当与残句**
  - **Section `2.1` 第一段**：
    - `"The group allocation D-06 stores these functions..."` → `stores` 改为 `assigns`；
    - `"...trustworthy onboarding correspondingly."` → `correspondingly` 改为 `respectively`。
  - **Section `2.1` 第二段**：`"The current register does not also include ML matching..."` → 改为 `"The current register excludes ML matching..."`
  - **Section `2.4.1` 第一段**：
    - `"...proof that a candidate does job acceptable and is on time."` → 改为 `"...evidence that a candidate performs work acceptably and arrives on time."`
    - `"A structured reliability measure can summarize past activity but that it is not a complete measure..."` → 删掉多余的 `that`（改为 `"can summarise past activity, although it is not a complete measure..."`）。
  - **Section `4.3.1` 正文**：`"ReliabilityCalculator operates on resolved history and produces a ReliabilitySummary, it is not concerned with bookings."`（逗号粘连）→ 改为 `"ReliabilityCalculator operates on resolved work history to produce a ReliabilitySummary and does not mutate booking records."`
  - **Section `4.6.4` 表 4.12 下方第一段**：`"D-06 Integration of eKYC provider – student and poster identity checks."`（无谓语残句）→ 改为 `"Under D-06, the eKYC provider integration covers student and poster identity checks (FR-03 and FR-04)."`

- [ ] **24. 统一全篇英式拼写（British English）并清理标点空格错误**
  - **美式拼写改为英式拼写**（全文其余处均为英式 `labour` / `behaviour` / `normalisation` / `authorised`）：
    - `2.3.3`：`behavioral` → `behavioural`
    - `2.3.5`：`organizational` → `organisational`
    - `2.4.1`：`labor`（2 处）→ `labour`；`summarize` → `summarise`；`behavior`（2 处）→ `behaviour`
    - `4.7` 第二段：`authorization` → `authorisation`
  - **清理多余空格与漏空格**（可在 Word 中用查找替换全局检查 ` .`、` ,`、` ;`）：
    - `2.1` 第二段末：`behind an adapter ;` → `behind an adapter;`；`biometric model . (GigConnect Team, 2026a).` → `biometric model (GigConnect Team, 2026a).`
    - `2.4.1` 第二段：`marketplace behavior ,` → `marketplace behaviour,`
    - `2.4.2` 第一段：`average stars .` → `average stars.`
    - `2.5.5` 第一段：`2024b).This` → `2024b). This`（句号后补空格）
    - `3.7.2` 正文：`not assumed.Sumsub's` → `not assumed. Sumsub's`（句号后补空格）
    - `4.5.3` 正文：`S / 5 = 0.90 .` → `S / 5 = 0.90.`

---

## P4：参考文献（References）与 Word 排版收尾

- [ ] **25. 修正 `REFERENCES` 列表的 2 处字母顺序错误**
  - `Davis, A.M.D. (2025)`（`Da...`）必须排在 `Department of Statistics Malaysia (2026)`（`De...`）**之前**（目前排反了）。
  - `Temoshok, D. et al. (2025)`（`T...`）目前夹在 `Mashayekhi`（`M`）与 `Nielsen`（`N`）之间，必须移到字母 **`T`** 区间（排在 `Tan, T.S.` 与 `Tofallis, C.` 之间）。

- [ ] **26. 处理“只列在 References 但正文从未引用”的条目，并对齐 ISO 标准引用**
  - 以下两条在 `REFERENCES` 中存在，但正文一次未引（二选一：在正文中补引用，或从 References 删除）：
    1. `Malaysia (2010) Personal Data Protection Act 2010 (Act 709)`（可在 `2.5.5` 提及原法案时补引 `(Malaysia, 2010)`）；
    2. `Taylor's University (2026) Capstone Project I: Chapters 1–4 report information and guidance slides`（可在 `3.1` 或删除）。
  - **ISO 引用对齐**：正文 `2.5.3` 和 `Table 4.14` 写了 `ISO/IEC 30107-3:2023`，请补上与参考文献匹配的作者年份引用 `(International Organization for Standardization, 2023)`。
  - **Table 2.1**：表中提到的 `JobStreet` 和 `Glints` 若保留，建议与 `GoGet (n.d.)` 一样补齐年份与参考文献条目。

- [ ] **27. 修复封面页眉页脚（去掉封面上的页眉和 `Page 1`）**
  - **问题**：封面顶部显示了 `GIGCONNECT | INDIVIDUAL CAPSTONE PROJECT REPORT` 页眉，底部显示了 `Ai Wei Han | PRJ63504 | Page 1` 页脚。
  - **操作**：双击封面页眉进入“页眉和页脚”工具栏，勾选 **“首页不同（Different First Page）”**，让封面保持干净无页眉页脚（若学院模板要求摘要/目录前置页用罗马数字 `i, ii, iii...`，第一章从阿拉伯数字 `1` 开始，也请按学院模板设分节符起始页码）。

- [ ] **28. 统一 17 处未加粗的三级/四级标题样式，并把目录（TOC / LOF / LOT）改为 Word 自动更新域**
  - **标题样式问题**：以下小节标题在 Word 中漏掉了**加粗（Bold）**，且 `4.6.5.1`、`4.6.6.1`、`4.7.1.1`–`4.7.1.3` 被错设成了 `Heading 3`（应为 `Heading 4`）：
    - 未加粗的标题清单：`2.7.1`、`3.6.1`、`3.6.2`、`3.7.1`、`3.7.2`、`3.11.1`、`4.3.1`、`4.4.10`、`4.5.6`、`4.5.7`、`4.6.5.1`、`4.6.6.1`、`4.7.1`、`4.7.1.1`、`4.7.1.2`、`4.7.1.3`、`4.7.2`、`4.8.1`。
  - **目录问题**：目前的 `TABLE OF CONTENTS`、`LIST OF FIGURES`、`LIST OF TABLES` 全部是纯手动敲的普通文本（没有自动更新域），且 **`LIST OF FIGURES` 和 `LIST OF TABLES` 完全没有页码**，`LIST OF FIGURES` 还把长达两三句的完整图注解释全拷进了目录。
  - **操作**：
    1. 图注只保留**第一句简短图名**设入图表目录（解释性文字放回正文或分段落）；
    2. 用 Word `引用 (References) -> 目录 (Table of Contents) / 插入表目录 (Insert Table of Figures)` 自动生成带虚线引导符和右对齐页码的 `TOC`、`LIST OF FIGURES` 和 `LIST OF TABLES`，并在定稿导出 PDF 前全选按 `F9` 更新全部域。
