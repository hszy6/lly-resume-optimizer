param(
    [Parameter(Mandatory = $true)]
    [string]$MarkdownPath,

    [Parameter(Mandatory = $true)]
    [string]$DocxPath
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $MarkdownPath)) {
    Write-Error "Markdown file not found: $MarkdownPath"
    exit 1
}

$resolvedMd = (Resolve-Path -LiteralPath $MarkdownPath).Path
$docxDir = Split-Path -Parent $DocxPath
if ($docxDir -and -not (Test-Path -LiteralPath $docxDir)) {
    New-Item -ItemType Directory -Path $docxDir -Force | Out-Null
}

function Escape-Xml([string]$text) {
    if ($null -eq $text) { return "" }
    return $text.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;").Replace('"', "&quot;").Replace("'", "&apos;")
}

function Build-Runs([string]$text, [bool]$defaultBold = $false, [string]$defaultColor = "24292F", [int]$halfPtSize = 21) {
    $sb = New-Object System.Text.StringBuilder
    # Parse **bold** and `code` inline tokens
    $pattern = '(\*\*[^*]+\*\*|`[^`]+`)'
    $parts = [regex]::Split($text, $pattern)
    foreach ($part in $parts) {
        if ([string]::IsNullOrEmpty($part)) { continue }
        $isBold = $defaultBold
        $color = $defaultColor
        $font = "Microsoft YaHei"
        $val = $part
        $shading = ""

        if ($part.StartsWith("**") -and $part.EndsWith("**") -and $part.Length -gt 4) {
            $isBold = $true
            $val = $part.Substring(2, $part.Length - 4)
        } elseif ($part.StartsWith('`') -and $part.EndsWith('`') -and $part.Length -gt 2) {
            $font = "Consolas"
            $color = "1B324A"
            $val = $part.Substring(1, $part.Length - 2)
            $shading = '<w:shd w:val="clear" w:color="auto" w:fill="F1F5F9"/>'
        }

        $escaped = Escape-Xml $val
        $boldXml = if ($isBold) { "<w:b/><w:bCs/>" } else { "" }
        $rPr = "<w:rPr><w:rFonts w:ascii=`"$font`" w:hAnsi=`"$font`" w:eastAsia=`"Microsoft YaHei`" w:cs=`"$font`"/>$boldXml<w:color w:val=`"$color`"/><w:sz w:val=`"$halfPtSize`"/><w:szCs w:val=`"$halfPtSize`"/>$shading</w:rPr>"
        [void]$sb.Append("<w:r>$rPr<w:t xml:space=`"preserve`">$escaped</w:t></w:r>")
    }
    return $sb.ToString()
}

$lines = Get-Content -LiteralPath $resolvedMd -Encoding UTF8
$bodySb = New-Object System.Text.StringBuilder

foreach ($rawLine in $lines) {
    $line = $rawLine.TrimEnd()

    if ([string]::IsNullOrWhiteSpace($line)) {
        continue
    }

    # Horizontal rule
    if ($line -match '^\s*(-{3,}|\*{3,}|_{3,})\s*$') {
        [void]$bodySb.Append('<w:p><w:pPr><w:pBdr><w:bottom w:val="single" w:sz="6" w:space="4" w:color="D9E1E8"/></w:pBdr><w:spacing w:before="80" w:after="120"/></w:pPr></w:p>')
        continue
    }

    # Heading 1
    if ($line -match '^#\s+(.+)$') {
        $runs = Build-Runs $Matches[1] $true "1B324A" 34
        [void]$bodySb.Append("<w:p><w:pPr><w:pBdr><w:bottom w:val=`"single`" w:sz=`"12`" w:space=`"6`" w:color=`"24405C`"/></w:pBdr><w:spacing w:before=`"120`" w:after=`"180`" w:line=`"320`" w:lineRule=`"auto`"/></w:pPr>$runs</w:p>")
        continue
    }

    # Heading 2
    if ($line -match '^##\s+(.+)$') {
        $runs = Build-Runs $Matches[1] $true "24405C" 26
        [void]$bodySb.Append("<w:p><w:pPr><w:pBdr><w:left w:val=`"single`" w:sz=`"18`" w:space=`"8`" w:color=`"B78D4B`"/></w:pBdr><w:shd w:val=`"clear`" w:color=`"auto`" w:fill=`"F4F7FA`"/><w:spacing w:before=`"220`" w:after=`"110`" w:line=`"300`" w:lineRule=`"auto`"/><w:ind w:left=`"80`"/></w:pPr>$runs</w:p>")
        continue
    }

    # Heading 3
    if ($line -match '^###\s+(.+)$') {
        $runs = Build-Runs $Matches[1] $true "1B324A" 23
        [void]$bodySb.Append("<w:p><w:pPr><w:spacing w:before=`"160`" w:after=`"80`" w:line=`"290`" w:lineRule=`"auto`"/></w:pPr>$runs</w:p>")
        continue
    }

    # Heading 4
    if ($line -match '^####\s+(.+)$') {
        $runs = Build-Runs $Matches[1] $true "2C4A68" 21
        [void]$bodySb.Append("<w:p><w:pPr><w:spacing w:before=`"120`" w:after=`"60`" w:line=`"280`" w:lineRule=`"auto`"/></w:pPr>$runs</w:p>")
        continue
    }

    # Blockquote (spoken verbatim script block)
    if ($line -match '^>\s*(.*)$') {
        $quoteText = $Matches[1]
        if ([string]::IsNullOrWhiteSpace($quoteText)) { continue }
        $runs = Build-Runs $quoteText $false "2B343D" 21
        [void]$bodySb.Append("<w:p><w:pPr><w:pBdr><w:left w:val=`"single`" w:sz=`"18`" w:space=`"10`" w:color=`"B78D4B`"/></w:pBdr><w:shd w:val=`"clear`" w:color=`"auto`" w:fill=`"FAF8F4`"/><w:spacing w:before=`"60`" w:after=`"80`" w:line=`"330`" w:lineRule=`"auto`"/><w:ind w:left=`"240`" w:right=`"120`"/></w:pPr>$runs</w:p>")
        continue
    }

    # Bullet list item
    if ($line -match '^\s*[-*]\s+(.+)$') {
        $itemText = $Matches[1]
        $bulletRun = '<w:r><w:rPr><w:rFonts w:ascii="Microsoft YaHei" w:hAnsi="Microsoft YaHei" w:eastAsia="Microsoft YaHei"/><w:color w:val="B78D4B"/><w:sz w:val="21"/></w:rPr><w:t xml:space="preserve">•  </w:t></w:r>'
        $runs = Build-Runs $itemText $false "24292F" 21
        [void]$bodySb.Append("<w:p><w:pPr><w:spacing w:before=`"40`" w:after=`"70`" w:line=`"320`" w:lineRule=`"auto`"/><w:ind w:left=`"320`" w:hanging=`"180`"/></w:pPr>$bulletRun$runs</w:p>")
        continue
    }

    # Numbered list item
    if ($line -match '^\s*(\d+\.)\s+(.+)$') {
        $num = $Matches[1]
        $itemText = $Matches[2]
        $numRun = "<w:r><w:rPr><w:rFonts w:ascii=`"Microsoft YaHei`" w:hAnsi=`"Microsoft YaHei`" w:eastAsia=`"Microsoft YaHei`"/><w:b/><w:color w:val=`"24405C`"/><w:sz w:val=`"21`"/></w:rPr><w:t xml:space=`"preserve`">$num </w:t></w:r>"
        $runs = Build-Runs $itemText $false "24292F" 21
        [void]$bodySb.Append("<w:p><w:pPr><w:spacing w:before=`"40`" w:after=`"70`" w:line=`"320`" w:lineRule=`"auto`"/><w:ind w:left=`"340`" w:hanging=`"220`"/></w:pPr>$numRun$runs</w:p>")
        continue
    }

    # Normal paragraph
    $runs = Build-Runs $line $false "24292F" 21
    [void]$bodySb.Append("<w:p><w:pPr><w:spacing w:before=`"40`" w:after=`"90`" w:line=`"320`" w:lineRule=`"auto`"/></w:pPr>$runs</w:p>")
}

$contentTypesXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
  <Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>
</Types>
'@

$relsXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>
'@

$docRelsXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>
'@

$stylesXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:docDefaults>
    <w:rPrDefault>
      <w:rPr>
        <w:rFonts w:ascii="Microsoft YaHei" w:hAnsi="Microsoft YaHei" w:eastAsia="Microsoft YaHei" w:cs="Microsoft YaHei"/>
        <w:sz w:val="21"/>
        <w:szCs w:val="21"/>
      </w:rPr>
    </w:rPrDefault>
  </w:docDefaults>
</w:styles>
'@

$documentXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:body>
$($bodySb.ToString())
    <w:sectPr>
      <w:pgSz w:w="11906" w:h="16838"/>
      <w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134" w:header="708" w:footer="708" w:gutter="0"/>
    </w:sectPr>
  </w:body>
</w:document>
"@

# Build .docx ZIP archive cleanly with forward-slash OPC entry names (ECMA-376 compliant)
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

if (Test-Path -LiteralPath $DocxPath) {
    Remove-Item -LiteralPath $DocxPath -Force
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$entries = [ordered]@{
    "[Content_Types].xml"          = $contentTypesXml
    "_rels/.rels"                  = $relsXml
    "word/document.xml"            = $documentXml
    "word/styles.xml"              = $stylesXml
    "word/_rels/document.xml.rels" = $docRelsXml
}

$fs = [System.IO.File]::Open($DocxPath, [System.IO.FileMode]::Create)
try {
    $archive = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create, $false)
    try {
        foreach ($key in $entries.Keys) {
            $entry = $archive.CreateEntry($key, [System.IO.Compression.CompressionLevel]::Optimal)
            $writer = New-Object System.IO.StreamWriter($entry.Open(), $utf8NoBom)
            try {
                $writer.Write($entries[$key])
            } finally {
                $writer.Dispose()
            }
        }
    } finally {
        $archive.Dispose()
    }
} finally {
    $fs.Dispose()
}

$outItem = Get-Item -LiteralPath $DocxPath
if (-not $outItem -or $outItem.Length -le 0) {
    Write-Error "DOCX export failed: $DocxPath"
    exit 1
}

Write-Output "Exported DOCX successfully"
Write-Output ("File: {0} ({1} bytes)" -f $outItem.FullName, $outItem.Length)
