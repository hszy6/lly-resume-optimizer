# lly-resume-optimizer

发一份简历，得到排好版的 PDF、逐项修改说明和能开口练习的面试逐字稿。支持六套中文 A4 版式，可以对同一份内容快速换版。

## 一句话使用

在 Antigravity 里附上简历，首次使用时发送

```text
帮我安装 https://github.com/hszy6/lly-resume-optimizer 这个技能，然后用它优化这份简历。
```

安装后只需说 **优化这份简历**。

| 你可以这样说 | 技能会做什么 |
| --- | --- |
| 优化这份简历，目标岗位是 AI 应用开发 | 核对经历、改写内容、自动选版，生成简历和两套配套文档 |
| 换成双栏风，保留文案 | 复用 `resume.json`，另存新版 HTML 和 PDF |
| 同一份简历给我看看六版 | 导出六套可比较的版本 |
| 批量优化这些简历 | 每人独立输出。前六人轮换结构，再按组调整颜色，共 24 种组合 |

## 六套版式

![相同虚构简历的六种实际首页](resources/overview.jpg)

| 编号 | 名称 | 版面特点 |
| --- | --- | --- |
| 01 | 经典商务 | 蓝灰与暖金细线、胶囊分节、左侧项目竖线 |
| 02 | 硅谷极简 | 居中页眉、黑白细线、钴蓝小标题 |
| 03 | 现代双栏 | 左侧放联系方式、教育和技能，右侧展示项目 |
| 04 | 时间轴 | 独立日期列和经历节点 |
| 05 | 森林绿通栏 | 深绿横向页眉和无框分节 |
| 06 | 炭灰专业 | 酒红色标、右对齐信息栏和连续项目编号 |

默认根据岗位与经验选版，不必先选模板。排版时按页测量并调整字号和间距。按内容自动分页，简短简历可用一页，项目较多时可自然排到三页或更多。需要固定页数时可指定 `-Pages 3` 等正整数。导出后由助手逐页检查。

## 完整优化会得到什么

- **简历**包含 A4 PDF、可离线打开的 HTML 和可编辑的 `resume.json`。后续换版无需重新改稿。
- **问题诊断与修改清单**提供 Markdown、Word 两版，列明风险等级、原文位置、改前改后、修改原因和投递前核对项。对偏 Demo 的项目优先给工程化升级建议，区分已完成的工作和待实现的方案。
- **面试口语逐字稿与追问应答**提供 Markdown、Word 两版，包括 60–90 秒自我介绍、核心项目讲述和针对性追问。

## Windows 手动安装和试用

准备 PowerShell 5.1 或 7，以及 Chrome 或 Edge。首次安装可运行以下命令。已安装的 Git 副本可进入原目录运行 `git pull --ff-only` 更新。

```powershell
git clone https://github.com/hszy6/lly-resume-optimizer.git "$HOME\.gemini\config\skills\resume-optimizer"
Set-Location "$HOME\.gemini\config\skills\resume-optimizer"
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\render_resume.ps1 -DataPath .\resources\example.json -Template all -OutDir .\output
```

以上命令仅渲染[虚构样例](resources/example.json)。内容优化和面试稿由加载 [SKILL.md](SKILL.md) 的助手完成。脚本在本地生成成品，无需 Python、Word 或额外的 npm 包。把真实简历保存在仓库外，HTML 也含完整个人资料。

开发者可运行 `.\tests\smoke.ps1 -OutDir .\output` 验证六版导出、批量轮换、自动分页、指定页数与异常输入。

[字段、分页和批量命令](references/rendering.md) · [简历审查清单](references/audit-checklist.md) · [面试稿指南](references/interview-script-guide.md) · [个人非商业使用许可](LICENSE)
