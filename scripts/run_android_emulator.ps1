param(
  [string]$Device = "emulator-5554",
  [switch]$NoResident,
  [switch]$Clean
)

$ErrorActionPreference = "Stop"

$repoPath = Resolve-Path (Join-Path $PSScriptRoot "..")
$repoPathText = $repoPath.Path
$drive = "X:"

function Ensure-SubstDrive {
  param(
    [string]$Letter,
    [string]$TargetPath
  )

  $current = (subst) | Select-String -Pattern "^$([regex]::Escape($Letter)):\\s*=>\\s*(.+)$"
  if ($current) {
    $mapped = $current.Matches[0].Groups[1].Value.Trim()
    if ($mapped -ieq $TargetPath) {
      return
    }
    subst $Letter /d | Out-Null
  }

  subst $Letter $TargetPath | Out-Null
}

Ensure-SubstDrive -Letter $drive -TargetPath $repoPathText
Set-Location "$drive\"

if ($Clean) {
  flutter clean
}

flutter pub get

$runArgs = @("run", "-d", $Device, "--target", "lib/main.dart")
if ($NoResident) {
  $runArgs += "--no-resident"
}

flutter @runArgs
