$proof = Join-Path $env:LOCALAPPDATA "agent-proof.txt"
$line  = "{0} | PC={1} | PID={2}" -f `
         ([DateTimeOffset]::UtcNow.ToString("yyyy-MM-ddTHH:mm:ssZ")), `
         $env:COMPUTERNAME, $PID
Add-Content -Path $proof -Value $line -Encoding UTF8