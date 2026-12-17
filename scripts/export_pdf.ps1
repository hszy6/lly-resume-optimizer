param(
    [Parameter(Mandatory = $true)]
    [string]$HtmlPath,

    [Parameter(Mandatory = $true)]
    [string]$PdfPath
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $HtmlPath)) {
    Write-Error "HTML file not found: $HtmlPath"
    exit 1
}

$resolvedHtml = (Resolve-Path -LiteralPath $HtmlPath).Path
$fileUri = [System.Uri]::new($resolvedHtml).AbsoluteUri

$pdfDir = Split-Path -Parent $PdfPath
if ($pdfDir -and -not (Test-Path -LiteralPath $pdfDir)) {
    New-Item -ItemType Directory -Path $pdfDir -Force | Out-Null
}

$candidates = @(
    "C:\Program Files\Google\Chrome\Application\chrome.exe",
    "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
    "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    "C:\Program Files\Microsoft\Edge\Application\msedge.exe"
)

$browser = $null
foreach ($c in $candidates) {
    if (Test-Path -LiteralPath $c) {
        $browser = $c
        break
    }
}

if (-not $browser) {
    Write-Error "No Chromium browser (Chrome or Edge) found for headless PDF export."
    exit 1
}

if (Test-Path -LiteralPath $PdfPath) {
    Remove-Item -LiteralPath $PdfPath -Force
}

$argsList = @(
    "--headless=new",
    "--disable-gpu",
    "--no-pdf-header-footer",
    "--print-to-pdf=`"$PdfPath`"",
    "`"$fileUri`""
)

Start-Process -FilePath $browser -ArgumentList $argsList -Wait -NoNewWindow

$deadline = (Get-Date).AddSeconds(10)
while ((Get-Date) -lt $deadline) {
    if (Test-Path -LiteralPath $PdfPath) {
        $checkItem = Get-Item -LiteralPath $PdfPath -ErrorAction SilentlyContinue
        if ($checkItem -and $checkItem.Length -gt 0) {
            break
        }
    }
    Start-Sleep -Milliseconds 250
}

if (-not (Test-Path -LiteralPath $PdfPath)) {
    Write-Error "PDF export failed; output file was not created: $PdfPath"
    exit 1
}

$item = Get-Item -LiteralPath $PdfPath
if ($item.Length -le 0) {
    Write-Error "PDF export produced an empty file: $PdfPath"
    exit 1
}

Write-Output "Exported PDF successfully using $browser"
Write-Output ("File: {0} ({1} bytes)" -f $item.FullName, $item.Length)
