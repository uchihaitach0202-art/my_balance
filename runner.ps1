$ErrorActionPreference = "Stop"

$owner       = "uchihaitach0202-art"
$repoScripts = "my_balance"
$repoState   = "my_balance-state"
$branch      = "main"
$issue       = 1

$token = $env:GH_TOKEN
if (-not $token) { exit }

$headers = @{
    "Authorization" = "Bearer $token"
    "Accept"        = "application/vnd.github+json"
    "User-Agent"    = "ghrunner"
}

$api = "https://api.github.com/repos/$owner/$repoScripts/commits?path=agent.ps1&sha=$branch&per_page=1"
$commit = @(Invoke-RestMethod -Uri $api -Headers $headers -TimeoutSec 10)[0]
$sha = [string]$commit.sha
if (-not $sha) { exit }

$cUri = "https://api.github.com/repos/$owner/$repoState/issues/$issue/comments?per_page=1&sort=created&direction=desc"
$comments = @(Invoke-RestMethod -Uri $cUri -Headers $headers -TimeoutSec 10)

$lastNum = 0
$lastSha = ""
if ($comments.Count -gt 0) {
    $bodyText = [string]$comments[0].body
    if ($bodyText -match '^(\d+)\|([0-9a-f]{7,40})$') {
        $lastNum = [int]$Matches[1]
        $lastSha = $Matches[2]
    }
}

if ($sha -eq $lastSha) { exit }

$raw = "https://raw.githubusercontent.com/$owner/$repoScripts/$branch/agent.ps1"
iex (Invoke-WebRequest -Uri $raw -UseBasicParsing -TimeoutSec 10).Content

$next = $lastNum + 1
$post = @{ body = "$next|$sha" } | ConvertTo-Json -Compress
$postUri = "https://api.github.com/repos/$owner/$repoState/issues/$issue/comments"
Invoke-RestMethod -Uri $postUri -Method Post -Headers $headers `
    -Body $post -ContentType "application/json" -TimeoutSec 10 | Out-Null