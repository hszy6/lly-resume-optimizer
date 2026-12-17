param(
    [Parameter(Mandatory = $true)][string]$HtmlPath,
    [Parameter(Mandatory = $true)][string]$PdfPath,
    [ValidateRange(0,2)][int]$ExpectedPages = 0
)
$ErrorActionPreference = 'Stop'
$html = (Get-Item -LiteralPath $HtmlPath -ErrorAction Stop).FullName
$pdf = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($PdfPath)
if ($pdf -eq $html -or [IO.Path]::GetExtension($pdf) -ne '.pdf') { throw 'Choose a separate .pdf file.' }
$dir = [IO.Path]::GetDirectoryName($pdf)
[IO.Directory]::CreateDirectory($dir) | Out-Null
$browsers = foreach ($base in @($env:ProgramFiles, [Environment]::GetEnvironmentVariable('ProgramFiles(x86)'), $env:LOCALAPPDATA)) {
    if (!$base) { continue }
    foreach ($path in 'Google\Chrome\Application\chrome.exe','Microsoft\Edge\Application\msedge.exe') {
        $exe = Join-Path $base $path
        if (Test-Path -LiteralPath $exe -PathType Leaf) { $exe }
    }
}
if (!$browsers) { throw 'Install Chrome or Edge to export PDF.' }

# Isolate parallel jobs from both the user's browser and previous exports.
$job = 'resume-' + [guid]::NewGuid().ToString('N')
$profile = Join-Path ([IO.Path]::GetTempPath()) $job
$draft = Join-Path $dir ($job + '.pdf')
$uri = [uri]::new($html).AbsoluteUri
try {
    foreach ($browser in $browsers) {
        $arguments = @('--headless', '--disable-gpu', '--no-first-run','--no-default-browser-check',
            '--disable-background-networking', '--disable-extensions','--no-pdf-header-footer',
            "--user-data-dir=`"$profile`"", "--print-to-pdf=`"$draft`"", "`"$uri`"")
        $proc = Start-Process -FilePath $browser -ArgumentList $arguments -WindowStyle Hidden -PassThru
        if (!$proc.WaitForExit(45000)) {
            $proc.Kill()
            throw 'Browser timed out after 45 seconds.'
        }
        if ($proc.ExitCode -eq 0 -and [IO.File]::Exists($draft)) { break }
        if ([IO.File]::Exists($draft)) { [IO.File]::Delete($draft) }
    }
    if (![IO.File]::Exists($draft)) { throw "PDF export failed for $html" }
    $raw = [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($draft))
    if (!$raw.StartsWith('%PDF-') -or $raw -notmatch '%%EOF\s*$') { throw 'Incomplete PDF export.' }
    $count = [regex]::Matches($raw, '/Type\s*/Page\b').Count
    if ($ExpectedPages -and $count -ne $ExpectedPages) {
        throw "排版未通过（期望 $ExpectedPages 页）。请用浏览器打开 $html 查看提示，调整内容或页数。原 PDF 已保留。"
    }
    [IO.File]::Copy($draft,$pdf,$true)
    Write-Output "Exported $count page(s): $pdf"
} finally {
    if ([IO.File]::Exists($draft)) { [IO.File]::Delete($draft) }
    $tmp = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\')
    if ((Test-Path -LiteralPath $profile) -and ([IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($profile)) -eq $tmp) -and
        ([IO.Path]::GetFileName($profile) -eq $job)) {
        Remove-Item -LiteralPath $profile -Force -Recurse -ErrorAction SilentlyContinue
    }
}
