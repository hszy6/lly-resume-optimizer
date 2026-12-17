# 简历数据和排版

从 [虚构样例](../resources/example.json) 了解完整结构。Windows PowerShell 5.1 或 PowerShell 7 配合本机 Chrome 或 Edge 即可导出 PDF。HTML 内嵌样式、脚本与数据，可离线打开。原有 [静态 HTML](../resources/resume-template.html) 仍可用 `scripts/export_pdf.ps1 -HtmlPath $html -PdfPath $pdf` 直接打印。

## 内容字段

UTF-8 JSON，键名区分大小写。省略不需要的字段。文字使用普通字符串，可用 `**重点**` 加粗。`[补充…]`、`[待核对…]` 会高亮。嵌入照片时将用户提供的本地 JPEG、PNG 或 WebP 转为 data URI，保留来源文件，不使用远程地址。

| 字段 | 填写方式 |
| --- | --- |
| `meta` | 必填对象。`name` 必填。`role`、`phone`、`email`、`location`、`photo` 为字符串，`years` 为非负数字，只供选版使用 |
| `meta.items` | 字符串数组，用于展示经验、求职状态等 |
| `meta.links` | 字符串数组，或由 `label`、`value` 组成的对象数组。按文本显示 |
| `pages` | 省略或设为 0 时自动分页。正整数指定确切页数。命令行 `-Pages` 优先 |
| `summary` | 简短的个人概述字符串 |
| `skills`、`evaluation` | 条目数组。每项为字符串，或 `{"title":"小标题","desc":"正文"}` |
| `work`、`projects`、`education` | 对象数组。`title` 必填，用于公司、项目或学校名称。可选 `role`、`date`、`summary`、`stack`、`bullets`、`result`。日期也可用 `start` 和 `end` 代替 `date` |
| `stack`、`bullets` | 技术栈为字符串或字符串数组。职责为条目数组，写法同 `skills` |
| `sectionOrder` | 由以上六种内容区的英文键组成的数组。遗漏的区块会追加，双栏分别保留两列内部的顺序 |
| `labels` | 自定义分节名，例如 `{"projects":"代表项目"}` |
| `theme` | 可选的 `primary`、`accent`、`tint` 三种颜色，用 `#RRGGBB`。深色主色配浅底，确保对比度 |

至少填写一个内容区。根据内容量自动选择一页、两页或更多页，优先保持项目完整，避免单独留下标题。固定页数需要有足够的可拆分条目。单个段落过长时先拆成多个完整要点。不同页的正文高度分别测量，照片保持固定尺寸。

## 选版和调用

在技能根目录执行。真实数据放到技能目录以外，每人一个文件夹。Windows PowerShell 如无法直接运行脚本，可以在本次调用中使用 `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\render_resume.ps1` 后接相同参数。

```powershell
# 一份虚构数据预览六套，每套都有 HTML 和 PDF
.\scripts\render_resume.ps1 -DataPath .\resources\example.json -Template all -OutDir .\output

# 旧数据可能保留了固定页数。恢复自动分页时用 -Pages 0
.\scripts\render_resume.ps1 -DataPath $json -Pages 0

# 用户明确要求三页时才指定页数
.\scripts\render_resume.ps1 -DataPath $json -Pages 3

# 换版时沿用之前的内容，文件名自动附模板代号
.\scripts\render_resume.ps1 -DataPath $json -Template 03 -BaseName '求职简历'

# 每个子目录已有一份 resume.json，稳定排序后轮换
$files = Get-ChildItem -LiteralPath $batch -Filter resume.json -Recurse | Sort-Object FullName
$i = 0
foreach ($file in $files) {
    .\scripts\render_resume.ps1 -DataPath $file.FullName -BatchIndex (($i % 24) + 1)
    $i++
}
```

模板可用 `01` 到 `06`、完整文件名去掉扩展名、`all` 或 `auto`。默认按以下优先级选版。资深、负责人或满六年用 06，三年以上或至少三段任职用 04，前端或全栈用 03，算法或研究用 02，应用开发或产品用 05，其余用 01。批量序号优先于自动匹配，手动模板优先级最高。

`-BatchIndex` 取 1–24。每六份用一组配色，首组沿用模板或 JSON 的颜色，其余三组覆盖它。`-Palette 0` 可恢复原色，1–3 指定配色组。`-HtmlOnly` 只写 HTML，不验证最终 PDF。若复用相同目录、名称、模板与配色，成功生成后会更新相同文件。保留同版历史时另设 `-BaseName` 或 `-OutDir`。

渲染失败时保留原 PDF。若错误指向 `.render-*.html`，用浏览器打开查看原因，排查后清理这份含个人信息的诊断文件。只有 HTML 和 PDF 会随版式重建。若改动了事实，再同步更新相关诊断和逐字稿。
