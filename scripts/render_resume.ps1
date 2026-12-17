param(
    [Parameter(Mandatory = $true)][string]$DataPath,
    [string]$Template = 'auto',
    [string]$OutDir,
    [string]$BaseName,
    [ValidateRange(0,2)][int]$Pages = 0,
    [ValidateRange(0,24)][int]$BatchIndex = 0,
    [ValidateRange(0,3)][int]$Palette = 0,
    [switch]$HtmlOnly
)
$ErrorActionPreference = 'Stop'
$dir = Join-Path (Split-Path -Parent $PSScriptRoot) 'resources\templates'
$ids = @('01-classic-slate','02-minimal-silicon','03-sidebar-modern',
         '04-timeline-editorial','05-banner-emerald','06-executive-charcoal')
$source = (Get-Item -LiteralPath $DataPath -ErrorAction Stop).FullName
$json = [IO.File]::ReadAllText($source,[Text.Encoding]::UTF8)
$data = ConvertFrom-Json -InputObject $json
& (Join-Path $PSScriptRoot 'validate_resume.ps1') -Data $data
if (!$Pages) {
    if ($null -eq $data.pages) { $Pages = 2 }
    elseif (([string]$data.pages) -match '^[12]$') { $Pages = $data.pages }
    else { throw 'pages must be 1 or 2.' }
}
if (!$OutDir) { $OutDir = Split-Path -Parent $source }
$out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutDir)
[IO.Directory]::CreateDirectory($out) | Out-Null
if (!$BaseName) { $BaseName = ($data.meta.name + '-简历') -replace '[\\/:*?"<>|\x00-\x1F]', '_' }
if ($BaseName.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0 -or $BaseName -match '^\s*$|[. ]$') {
    throw 'BaseName must be a file name, without directory or extension.'
}
if ($Template -eq 'auto') {
    $role = [string]$data.meta.role
    $years = [double]$data.meta.years
    $index = if ($BatchIndex) { ($BatchIndex - 1) % 6 }
        elseif ($years -ge 6 -or $role -match '资深|架构师|负责人|总监|Lead|Principal') { 5 }
        elseif ($years -ge 3 -or @($data.work).Count -ge 3) { 3 }
        elseif ($role -match '前端|全栈|Full.?Stack|交互') { 2 }
        elseif ($role -match '算法|研究|数据科学|机器学习|Research') { 1 }
        elseif ($role -match '应用开发|产品|SaaS|Agent') { 4 }
        else { 0 }
    $Template = $ids[$index]
}
if ($BatchIndex -and !$PSBoundParameters.ContainsKey('Palette')) {
    $Palette = [math]::Floor(($BatchIndex - 1) / 6)
}
if ($Template -match '^0?[1-6]$') { $Template = $ids[([int]$Template - 1)] }
if ($Template -eq 'all') { $targets = $ids }
elseif ($ids -contains $Template) { $targets = @($Template.ToLowerInvariant()) }
else { throw "Unknown template. Choose auto, all, 01..06, or: $($ids -join ', ')" }

$css = [IO.File]::ReadAllText((Join-Path $dir 'base.css'))
$engine = [IO.File]::ReadAllText((Join-Path $dir 'engine.js'))
# Escape even case-insensitive </script> and HTML comment openings in untrusted JSON.
$safe = $json.Replace('<','\u003c').Replace('>','\u003e').Replace('&','\u0026')
$title = [Net.WebUtility]::HtmlEncode($BaseName)
foreach ($id in $targets) {
    $layout = [IO.File]::ReadAllText((Join-Path $dir "$id.html"))
    $name = "$BaseName-$id"
    if ($Palette) { $name += "-p$Palette" }
    $htmlPath = Join-Path $out "$name.html"
    $pdfPath = Join-Path $out "$name.pdf"
    if ($source -eq $htmlPath -or $source -eq $pdfPath) { throw 'Choose a separate input file.' }
    # The three-page error fallback cannot pass the one/two-page export check.
    $html = @"
<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src data:; style-src 'unsafe-inline'; script-src 'unsafe-inline'">
<title>$title</title>
<style>$css</style>
</head>
<body>
$layout
<div id="root" data-pages="$Pages" data-palette="$Palette"></div>
<div id="failure"><p>渲染失败，请检查 resume.json 和浏览器兼容性。</p><div>排版失败</div><div>请勿投递</div></div>
<script id="resume-data" type="application/json">$safe</script>
<script>$engine</script>
</body>
</html>
"@
    $staging = Join-Path $out ('.render-' + [guid]::NewGuid().ToString('N') + '.html')
    [IO.File]::WriteAllText($staging,$html,[Text.UTF8Encoding]::new($false))
    if (!$HtmlOnly) {
        & (Join-Path $PSScriptRoot 'export_pdf.ps1') -HtmlPath $staging -PdfPath $pdfPath -ExpectedPages $Pages
    }
    [IO.File]::Copy($staging,$htmlPath,$true)
    [IO.File]::Delete($staging)
    Write-Output "Rendered $id (palette $Palette): $htmlPath"
}
