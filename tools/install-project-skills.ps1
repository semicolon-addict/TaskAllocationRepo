param(
  [string]$CodexHome = $(if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME ".codex" })
)
$source = Join-Path $PSScriptRoot "..\.agents\skills"
$destination = Join-Path $CodexHome "skills"
New-Item -ItemType Directory -Force -Path $destination | Out-Null
Copy-Item -Path (Join-Path $source "*") -Destination $destination -Recurse -Force
Write-Host "Installed ClosureOS skills into $destination"
Write-Host "Restart Codex if the skill list does not refresh."
