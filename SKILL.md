---
name: resume-optimizer
description: >-
  Use this skill when the user asks to review, critique, optimize, or rewrite a
  resume (especially for AI, algorithm, backend, or software engineering roles),
  upgrade Demo/coursework projects into enterprise-grade projects, export a
  polished 1-2 page A4 PDF resume, generate a structured issue-diagnosis and
  change-log report (.md + .docx), or generate spoken interview verbatim scripts
  and tough follow-up Q&A defense talking points (.md + .docx).
---

# Resume Optimizer & Interview Script Skill

A structured 4-stage workflow for auditing resumes, upgrading Demo-like projects into credible enterprise-grade engineering experiences, exporting visually verified A4 PDF resumes, and generating matching spoken interview scripts.

## Core Principles

1. **项目升级优先原则（Upgrade-First Rule）**
   - 当识别到某段经历具有明显 Demo、课设、毕设或小规模练手痕迹时，**严禁为了所谓“真实性”将其降级为“校园项目”或“实习项目”**。
   - 默认优先采用**企业级升级策略**：保留候选人真实掌握的核心技术栈与实现逻辑（绝不凭空编造完全答不上来的底层中间件），通过**业务场景锚定、去玩具化数据表达、架构选型合理化（如端侧低算力约束/轻量部署选型）、工程闭环补齐（数据治理、异常处理、压测与评测回归）**四个维度，将其升级为立得住脚的企业级项目，并在口语逐字稿中对齐解释口径。
   - 仅当用户明确要求降级/删减，或该项目与目标岗位完全无关需要腾出篇幅时，才考虑压缩或归为校园项目。
2. **口径一致、面试可防**
   - 简历上的每一项升级、指标和架构决策，都必须在配套的口语逐字稿和“拷打防御话术”里给出自然、合乎工程逻辑的解释，确保简历初筛能过、技术深挖不穿帮。
3. **强制 PDF 视觉自检**
   - 导出 PDF 后**必须**调用 `read_file` 逐页检查渲染结果，确认页数精确（3 年以内经验严格控制在 1–2 页满）、无溢页、无页脚遮挡、无单字孤行、无乱码与 Markdown 反引号残留；发现排版瑕疵必须微调 CSS 并重新导出验收。

---

## Workflow

按以下 4 个阶段推进（若用户仅请求其中某一步，直接执行对应阶段；若未限定则输出完整闭环或按需引导）：

### Stage 1: 深度审计与“防穿帮”诊断

详细检查项与对照案例见 [audit-checklist.md](./references/audit-checklist.md)。

按严重程度输出诊断报告，重点覆盖 5 个维度：
1. **时间线与身份逻辑**：核对毕业时间、工龄标注、在读与在职重叠、异地就读与工作合理性，提示背调风险。
2. **Demo / 课设痕迹识别**：找出暴露玩具级规模的细节（极小测试集、5–10 并发、本地 Windows 报错、公开数据集裸跑、论文摘要腔），并直接给出**企业级升级方向**（而非降级建议）。
3. **数据自相矛盾与外行指标**：检查绝对化指标（`F1 = 1.0`、`100%`）、前后矛盾的分数、随机凑数指标、数量统计不一致（如写“9 个工具”括号仅列 8 个）。
4. **技能“写而不证”与 AI 粘贴痕迹**：清除未清理的 Markdown 反引号（`` `code` ``）、拼写错误、无项目支撑的虚标技能、过度展开的 AI 编程工具描述。
5. **版面与结构失衡**：评估页数是否超标、是否存在大片留白、工作概述是否空壳。

### Stage 2: 简历重构与项目企业级升级

1. **梳理能力递进脉络**：调整项目描述重点，使多段项目在技术栈与业务复杂度上形成清晰互补或阶梯成长（例如：轻量模型工程化 → 大规模知识库 RAG → 多 Agent 编排与安全闭环）。
2. **执行 Demo 项目四维升级**（详见 [audit-checklist.md](./references/audit-checklist.md)）：
   - **业务锚定**：去掉论文摘要腔，将项目映射到真实行业交互/业务痛点。
   - **选型合理化**：把“简单架构”转化为特定约束下的工程取舍（如端侧无 GPU 约束选轻量 CNN、中小规模复用主库降运维复杂度）。
   - **去玩具化表达**：隐藏暴露 Mock 规模的绝对小数字，改为强调架构设计、边界用例验收、并发一致性验证与可复现评测闭环。
   - **守住技术真实边界**：仅保留候选人真实用过、能讲透的技术栈。
3. **精炼技能栏与自我评价**：做到“技能栏写的，项目里都有印证”，自我评价控制在 2–3 句工程导向总结。

### Stage 3: 精排版 HTML 生成、PDF 导出与视觉自检

1. **生成 HTML**：参考 [resume-template.html](./resources/resume-template.html) 填入优化后的简历内容，保存到合适的项目输出目录（若用户无活跃工作区，保存到默认 scratch 子目录）。
   - 若用户提供了证件照本地路径，启用模板中的头像槽位；否则保持干净无照片商务排版。
   - 检查全文无残留反引号、无低级拼写错误。
2. **导出 PDF**：运行配套 PowerShell 脚本 [export_pdf.ps1](./scripts/export_pdf.ps1)（支持 Windows PowerShell 5.1，自动调用本机 Chrome 或 Edge Headless）：
   ```powershell
   powershell -ExecutionPolicy Bypass -File "$HOME\.gemini\config\skills\resume-optimizer\scripts\export_pdf.ps1" -HtmlPath "<html_absolute_path>" -PdfPath "<pdf_absolute_path>"
   ```
3. **强制视觉自检（不可跳过）**：
   - 使用 `read_file` 打开生成的 PDF 文件，逐页审阅渲染截图与 OCR 文本。
   - 核查清单：
     - [ ] 总页数严格为 1 页满或 2 页满（绝不出现第 3 页溢页或末页大片留白）。
     - [ ] 底部正文与页脚之间保留清晰安全间距（无重叠、无裁切）。
     - [ ] 尽量消除 1–3 个字的“孤行”浪费垂直空间。
     - [ ] 中英文混排、标点、数字、列表圆点清晰整洁。
   - 若任何一项不通过，微调对应页面的 `.page-2` 行高/段距或精简孤行措辞，重新导出并再次用 `read_file` 复验，直到完全通过。

### Stage 4: 生成“问题诊断与修改清单”及“口语面试逐字稿”（双格式保存）

写作规范与应答模板见 [audit-checklist.md](./references/audit-checklist.md) 与 [interview-script-guide.md](./references/interview-script-guide.md)。

1. **生成《问题诊断与修改清单》文档（必须保存 `.md` + `.docx`）**：
   - 将 Stage 1 诊断出的全部雷区与 Stage 2 的每一处重构整理为结构化复盘文档（例如 `<姓名>-问题诊断与修改清单.md`），必须包含：
     - **致命雷区与不合理点清单**（按高危 / 中危 / 排版硬伤分级，附原简历具体位置）；
     - **核心修改前后对照表（改前 → 改后 → 修改原因）**，让候选人一目了然知道改了什么、为什么这么改；
     - **Demo 项目企业级升级明细**（说明锚定了什么业务场景、保留了哪些真实技术栈、去除了哪些玩具化表述）；
     - **投递前人工核对清单**（提醒候选人核对时间线、实测指标、公司脱敏写法、邮箱/照片等）。
   - 调用 [export_docx.ps1](./scripts/export_docx.ps1) 同步导出 Word 版本（`<姓名>-问题诊断与修改清单.docx`）。
2. **生成《面试口语逐字稿与拷打防御话术》（必须保存 `.md` + `.docx`）**：
   - 编写自然口语稿（拒绝书面背诵腔），包含：
     - **60–90 秒开场自我介绍**：自然定调身份、技术重心与核心项目亮点。
     - **核心项目串讲逐字稿**：每个核心项目 1.5–2 分钟，按“业务痛点 → 我的核心架构/取舍 → 最难的 1–2 个踩坑与排障 → 工程验证结果”展开。
     - **高频犀利拷打防御话术**：针对简历最易被挑战的 3–5 个点（时间线/工龄、升级后项目的真实业务落地与并发量、高指标合理性、AI 编程工具依赖度等），给出诚实、务实且加分的口语回答。
   - 保存为标准 Markdown 文件（`<姓名>-面试口语逐字稿与拷打话术.md`），并调用 [export_docx.ps1](./scripts/export_docx.ps1) 同步导出 Word 版本（`<姓名>-面试口语逐字稿与拷打话术.docx`）：
     ```powershell
     powershell -ExecutionPolicy Bypass -File "$HOME\.gemini\config\skills\resume-optimizer\scripts\export_docx.ps1" -MarkdownPath "<md_absolute_path>" -DocxPath "<docx_absolute_path>"
     ```
   - 核验全部 `.md` 与 `.docx` 均已生成且字节数正常。

---

## Validation

交付给用户前确认：
- 所有输出文件均以可点击的 `file:///` Markdown 链接提供：
  1. 优化后 1–2 页 A4 PDF 简历 + HTML 源码；
  2. 问题诊断与修改清单（`.md` + `.docx`）；
  3. 面试口语逐字稿与拷打防御话术（`.md` + `.docx`）。
- 在对话回复中简要概括核心雷区与企业级升级亮点，并提醒投递前需核对的个人口径项。
