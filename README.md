# lly-resume-optimizer · AI 简历排雷、Demo 企业级升级与面试逐字稿 Skill

一个面向 **Antigravity / AI Coding Agent** 的开箱即用 Skill，提供从 **简历“防穿帮”深度审计 → Demo 项目企业级升级 → 1–2 页精排版 A4 PDF 导出与视觉自检 → 口语化面试逐字稿（Markdown + Word `.docx` 双格式）** 的全流程闭环。

---

## 核心特性

1. **5 维度“防穿帮”深度审计**
   - 自动揪出时间线/工龄冲突、A2A/MCP 等技术发布时间穿越、模板占位符未删、数据自相矛盾、绝对化满分指标（如 `F1 = 1.0`）、AI 粘贴残留（Markdown 反引号、低级拼写错误）及页数留白失衡。
2. **项目升级优先原则（Upgrade-First Rule）**
   - 识别到 Demo、课设或小规模练手项目时，**绝不为了所谓“真实性”默认降级为校园/实习项目**。
   - 保留候选人真实掌握的核心技术栈，通过 **业务场景锚定 → 架构选型合理化 → 去玩具化数据表达 → 工程闭环补齐** 四维方法论，将其升级为可落地的企业级项目，并同步提供自洽的面试解释口径。
3. **精排版 1–2 页 A4 PDF 自动导出 + 强制视觉验收**
   - 内置深蓝灰 + 暖金双色 ATS 友好 HTML/CSS 模板与零依赖 Windows PowerShell 导出脚本（自动调用本机 Chrome / Edge Headless）。
   - 强制 Agent 逐页视觉核验 PDF，杜绝第 3 页溢页、正文遮挡页脚与单字孤行。
4. **配套口语逐字稿 & 拷打防御话术（`.md` + `.docx` 双格式）**
   - 自动生成 60–90 秒开场自我介绍、各核心项目四段式串讲稿，以及针对升级点与薄弱点的高频犀利追问应答话术。
   - 内置纯 PowerShell + .NET 零依赖 OOXML 导出脚本，一键同时保存 **Markdown (`.md`)** 与排版美观的 **Word (`.docx`)** 文档。

---

## 目录结构

```text
resume-optimizer/
├── SKILL.md                              # Skill 主指令（核心原则与 4 步闭环流程）
├── references/
│   ├── audit-checklist.md                # 5 维度排雷清单 & Demo 企业级升级对照手册
│   └── interview-script-guide.md         # 口语逐字稿结构与高频拷打防御模板
├── resources/
│   └── resume-template.html              # 1-2 页 A4 精排版商务简历 HTML/CSS 模板
├── scripts/
│   ├── export_pdf.ps1                    # Windows PowerShell 无头浏览器 PDF 导出脚本
│   └── export_docx.ps1                   # 零依赖 Markdown -> Word (.docx) 导出脚本
├── LICENSE
└── README.md
```

---

## 快速安装（Antigravity）

将本仓库克隆到 Antigravity 全局自定义技能目录 `~/.gemini/config/skills/resume-optimizer` 即可在所有对话中自动生效：

### Windows (PowerShell)
```powershell
git clone https://github.com/hszy6/lly-resume-optimizer.git "$HOME\.gemini\config\skills\resume-optimizer"
```

### macOS / Linux
```bash
git clone https://github.com/hszy6/lly-resume-optimizer.git ~/.gemini/config/skills/resume-optimizer
```

> **前置条件（Windows 导出 PDF / Word）**：
> - PDF 导出：本机已安装 Google Chrome 或 Microsoft Edge（无需额外安装 Python/Pandoc）。
> - Word (`.docx`) 导出：Windows PowerShell 5.1+ 原生内置 .NET 支持，零外部依赖。

---

## 用户可直接复制使用的提示词

安装好本 Skill 后，在对话框附上你的简历（PDF / 图片 / 文本），直接发送下面这段提示词即可一键跑完全流程：

```text
请使用 resume-optimizer 技能帮我完整优化这份简历，具体要求如下：
1. 先按面试官与背调视角，一针见血地指出简历中所有不合理、时间线冲突、穿帮、Demo 痕迹和排版硬伤；
2. 对看起来像 Demo 或课设的项目，不要降级成校园/实习项目，请保留我真实会的技术栈，优先升级包装成可落地、可辩护的企业级项目；
3. 生成优化后的 1-2 页饱满 A4 精排版 PDF 简历，并务必逐页视觉自检，确保无溢页、无页脚遮挡、无错别字和反引号残留；
4. 生成配套的面试口语表达逐字稿（包含 90 秒自我介绍、各核心项目串讲，以及针对简历升级点与薄弱点的高频犀利拷打应答话术），并同时保存为 Markdown（.md）和 Word（.docx）文档发给我。
```

---

## License

MIT License
