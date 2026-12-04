# Called by rtk-maintain.sh on Windows. `rtk init` hooks only Claude Code's Bash tool, but on Windows Claude
# also runs commands through its PowerShell tool. This adds the same rtk rewrite hook for PowerShell.
param([string]$p = (Join-Path $HOME ".claude\settings.json"))
if (-not (Test-Path $p)) { exit 0 }
$s = Get-Content $p -Raw | ConvertFrom-Json
if (-not $s.PSObject.Properties["hooks"]) { $s | Add-Member -NotePropertyName hooks -NotePropertyValue ([pscustomobject]@{}) }
$pre = @()
if ($s.hooks.PSObject.Properties["PreToolUse"]) { $pre = @($s.hooks.PreToolUse) }
$has = $pre | Where-Object { $_.matcher -match "PowerShell" -and (@($_.hooks.command) -contains "rtk hook claude") }
if ($has) { exit 0 }
Copy-Item $p "$p.bak-agent-book-rtk" -Force
$entry = [pscustomobject]@{ matcher = "PowerShell"; hooks = @([pscustomobject]@{ type = "command"; command = "rtk hook claude" }) }
$s.hooks | Add-Member -NotePropertyName PreToolUse -NotePropertyValue (@($pre) + $entry) -Force
[IO.File]::WriteAllText($p, ($s | ConvertTo-Json -Depth 32), (New-Object System.Text.UTF8Encoding($false)))
