# Offline checks for Windows PowerShell 5.1 / PowerShell 7. No test framework needed.
param([Parameter(Mandatory = $true)][string]$OutDir)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$render = Join-Path $root 'scripts\render_resume.ps1'
$sample = Join-Path $root 'resources\example.json'
$work = Join-Path $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutDir) ([guid]::NewGuid().ToString('N'))
[IO.Directory]::CreateDirectory($work) | Out-Null
$fixture = Join-Path $work 'input.json'
$utf8 = [Text.UTF8Encoding]::new($false)
function Save-Fixture($obj) {
    [IO.File]::WriteAllText($fixture, ($obj | ConvertTo-Json -Depth 15), $utf8)
}
function Expect-Failure([scriptblock]$Run, [string]$Message) {
    try { & $Run } catch {
        if ($_.Exception.Message -match $Message) { return }
        throw
    }
    throw "Expected failure: $Message"
}
function Get-PageCount([string]$File) {
    $raw = [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($File))
    return [regex]::Matches($raw, '/Type\s*/Page\b').Count
}
$hash = (Get-FileHash -LiteralPath $sample).Hash
& $render -DataPath $sample -OutDir $work -Template all | Out-Null
if (@(Get-ChildItem -LiteralPath $work -Filter '*.pdf').Count -ne 6) { throw 'Missing template PDF' }
if ((Get-FileHash -LiteralPath $sample).Hash -ne $hash) { throw 'Source changed' }

for ($i = 1; $i -le 24; $i++) {
    & $render -DataPath $sample -OutDir $work -BaseName 'batch' -BatchIndex $i -HtmlOnly | Out-Null
}
if (@(Get-ChildItem -LiteralPath $work -Filter 'batch-*.html').Count -ne 24) { throw 'Duplicate template/palette pair' }
$long = ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($sample))
$long.projects = @($long.projects) * 3
Save-Fixture $long
& $render -DataPath $fixture -Template all -BaseName 'long' | Out-Null
$exports = @(Get-ChildItem -LiteralPath $work -Filter 'long-*.pdf')
if ($exports.Count -ne 6) { throw 'Missing multi-page PDF' }
foreach ($file in $exports) {
    if ((Get-PageCount $file.FullName) -lt 3) { throw "Expected automatic multi-page PDF: $file" }
}
Expect-Failure { & $render -DataPath $fixture -Template 01 -Pages 2 -BaseName 'too-short' } '排版未通过'
& $render -DataPath $sample -OutDir $work -Template 01 -Pages 3 -BaseName 'fixed' | Out-Null
if ((Get-PageCount (Join-Path $work 'fixed-01-classic-slate.pdf')) -ne 3) { throw 'Expected three pages' }
$doc = @{ meta=@{name='示例';role='全栈开发'}; summary='C++ & C# </ScRiPt><b>plain text</b>'; skills=@('SQL','Python')}
Save-Fixture $doc
& $render -DataPath $fixture -BaseName 'one' | Out-Null
$one = Join-Path $work 'one-03-sidebar-modern'
if ([IO.File]::ReadAllText("$one.html").Contains('</ScRiPt>')) { throw 'Unescaped data' }
if ((Get-PageCount "$one.pdf") -ne 1) { throw 'Expected one automatic page' }
$doc.pages = 2
Save-Fixture $doc
& $render -DataPath $fixture -BaseName 'one' -Pages 0 | Out-Null
if ((Get-PageCount "$one.pdf") -ne 1) { throw 'Failed to override legacy pages' }
$doc.pages = -1
Save-Fixture $doc
Expect-Failure { & $render -DataPath $fixture } 'pages must be'
$doc.pages = 0
$before = (Get-FileHash -LiteralPath "$one.pdf").Hash
$doc.summary = '超长内容' * 4000
Save-Fixture $doc
Expect-Failure { & $render -DataPath $fixture -BaseName 'one' } '排版未通过'
if ((Get-FileHash -LiteralPath "$one.pdf").Hash -ne $before) { throw 'Previous PDF changed' }
$doc.skills = @(@{title='Wrong'; details='bad key'})
Save-Fixture $doc
Expect-Failure { & $render -DataPath $fixture } 'Unknown field'
Expect-Failure { & $render -DataPath $sample -OutDir $work -Template '../invalid' } 'Unknown template'
Write-Output "PASS: six templates, 24 combinations, automatic selection and pagination, fixed pages, escaping, overflow, invalid data. Artifacts: $work"
