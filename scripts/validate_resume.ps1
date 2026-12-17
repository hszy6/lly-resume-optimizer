# Validate before rendering. Fail on misspelled fields instead of losing resume content.
param([Parameter(Mandatory = $true)]$Data)
$ErrorActionPreference = 'Stop'
function Assert-Text($Value, $Field) {
    if ($Value -isnot [string] -or [string]::IsNullOrWhiteSpace($Value)) {
        throw "$Field must be a non-empty string."
    }
}
function Assert-Fields($Object, $Allowed, $Path) {
    if ($Object -isnot [PSCustomObject]) { throw "$Path must be an object." }
    foreach ($key in $Object.PSObject.Properties.Name) {
        if ($key -and $key -cnotin $Allowed) { throw "Unknown field $Path.$key" }
    }
}
function Assert-List($List, $Path) {
    if ($List -isnot [array]) { throw "$Path must be an array." }
    foreach ($line in $List) {
        if ($line -is [string]) { Assert-Text $line $Path }
        else {
            Assert-Fields $line @('title','desc') $Path
            Assert-Text $line.desc "$Path.desc"
            if ($null -ne $line.title) { Assert-Text $line.title "$Path.title" }
        }
    }
}
$sections = @('summary','skills','work','projects','education','evaluation')
if ($null -ne $Data.pages -and ($Data.pages -is [array] -or
    ([string]$Data.pages) -notmatch '^(0|[1-9][0-9]*)$' -or $null -eq ($Data.pages -as [int]))) {
    throw 'pages must be 0 (automatic) or a positive integer.'
}
Assert-Fields $Data ($sections + @('meta','pages','theme','labels','sectionOrder')) 'resume'
Assert-Fields $Data.meta @('name','role','years','phone','email','location','items','links','photo') 'meta'
Assert-Text $Data.meta.name 'meta.name'
foreach ($key in 'role','phone','email','location') {
    if ($null -ne $Data.meta.$key) { Assert-Text $Data.meta.$key "meta.$key" }
}
if ($null -ne $Data.meta.years -and [string]$Data.meta.years -notmatch '^\d+(\.\d+)?$') {
    throw 'meta.years must be a non-negative number.'
}
if ($null -ne $Data.meta.photo -and $Data.meta.photo -cnotmatch '^data:image/(png|jpeg|webp);base64,[A-Za-z0-9+/=]+$') {
    throw 'meta.photo requires an embedded PNG, JPEG or WebP data URI.'
}
foreach ($field in 'items','links','sectionOrder') {
    $list = if ($field -eq 'sectionOrder') { $Data } else { $Data.meta }
    if ($null -ne $list.$field -and $list.$field -isnot [array]) { throw "$field must be an array." }
}
foreach ($x in $Data.meta.items) { Assert-Text $x 'meta.items' }
foreach ($x in $Data.meta.links) {
    if ($x -is [string]) { Assert-Text $x 'meta.links' }
    else {
        Assert-Fields $x @('label','value') 'meta.links'
        Assert-Text $x.value 'meta.links.value'
        if ($null -ne $x.label) { Assert-Text $x.label 'meta.links.label' }
    }
}
foreach ($key in $Data.sectionOrder) {
    if ($key -cnotin $sections) { throw "Unknown section $key" }
}
if ($null -ne $Data.labels) {
    Assert-Fields $Data.labels $sections 'labels'
    foreach ($k in $Data.labels.PSObject.Properties.Name) {
        if ($k) { Assert-Text $Data.labels.$k "labels.$k" }
    }
}
if ($null -ne $Data.theme) {
    Assert-Fields $Data.theme @('primary','accent','tint') 'theme'
    foreach ($color in $Data.theme.PSObject.Properties.Value) {
        if ($color -notmatch '^#[a-f0-9]{6}$') { throw 'Use #RRGGBB for theme colors.' }
    }
}
if ($null -ne $Data.summary) { Assert-Text $Data.summary 'summary' }
foreach ($key in 'skills','evaluation') {
    if ($null -ne $Data.$key) { Assert-List $Data.$key $key }
}
foreach ($k in 'work','projects','education') {
    if ($null -ne $Data.$k -and $Data.$k -isnot [array]) { throw "$k must be an array." }
    foreach ($e in $Data.$k) {
        Assert-Fields $e @('title','role','date','start','end','summary','bullets','stack','result') $k
        Assert-Text $e.title "$k.title"
        if ($e.date -and ($e.start -or $e.end)) { throw "Choose date or start/end in $k." }
        foreach ($prop in 'date','start','end','role','summary','result') {
            if ($null -ne $e.$prop) { Assert-Text $e.$prop "$k.$prop" }
        }
        foreach ($tech in $e.stack) { Assert-Text $tech "$k.stack" }
        if ($null -ne $e.bullets) { Assert-List $e.bullets "$k.bullets" }
    }
}
if (!($Data.summary -or $Data.skills -or $Data.work -or $Data.projects -or $Data.education -or $Data.evaluation)) {
    throw 'Add at least one non-empty resume section.'
}
