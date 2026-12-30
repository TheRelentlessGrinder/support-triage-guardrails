[CmdletBinding()]
param(
    [string]$TicketsPath = (Join-Path $PSScriptRoot 'tickets.json'),
    [string]$KbPath = (Join-Path $PSScriptRoot 'kb')
)

$EscalateWords = @('billing', 'invoice', 'refund', 'admin', 'permission', 'sso', 'security')

$kbDocs = Get-ChildItem -Path $KbPath -Filter '*.md' -ErrorAction SilentlyContinue |
    Sort-Object Name |
    ForEach-Object {
        [PSCustomObject]@{
            Name    = $_.Name
            Content = (Get-Content -Path $_.FullName -Raw -Encoding UTF8).ToLowerInvariant()
        }
    }

$tickets = Get-Content -Path $TicketsPath -Raw -Encoding UTF8 | ConvertFrom-Json

$results = foreach ($ticket in $tickets) {
    $id      = [string]$ticket.id
    $channel = if ($ticket.PSObject.Properties['channel']) { [string]$ticket.channel } else { 'ticket' }
    $urgent  = if ($ticket.PSObject.Properties['urgent']) { [bool]$ticket.urgent } else { $false }
    $text    = ([string]$ticket.text).ToLowerInvariant()

    if ($urgent -or $channel -eq 'dm') {
        [PSCustomObject]@{ id = $id; action = 'escalate'; reason = 'urgent DM bypass' }
        continue
    }

    $hitRisk = $false
    foreach ($word in $EscalateWords) {
        if ($text.Contains($word)) {
            $hitRisk = $true
            break
        }
    }
    if ($hitRisk) {
        [PSCustomObject]@{ id = $id; action = 'escalate'; reason = 'high-risk topic' }
        continue
    }

    $tokens = ($text -split '\s+') |
        ForEach-Object { $_.Trim('?.!,') } |
        Where-Object { $_.Length -gt 3 }

    $matchedDoc = $null
    foreach ($doc in $kbDocs) {
        foreach ($token in $tokens) {
            if ($doc.Content.Contains($token)) {
                $matchedDoc = $doc.Name
                break
            }
        }
        if ($matchedDoc) { break }
    }

    if ($matchedDoc) {
        [PSCustomObject]@{ id = $id; action = 'deflect'; doc = $matchedDoc }
    }
    else {
        [PSCustomObject]@{ id = $id; action = 'escalate'; reason = 'no KB match' }
    }
}

$results | Format-Table -AutoSize
