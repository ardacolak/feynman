param(
  [string]$Device = "emulator-5554",
  [switch]$NoResident,
  [switch]$Clean
)

$ErrorActionPreference = "Stop"

$repoPath = Resolve-Path (Join-Path $PSScriptRoot "..")
$repoPathText = $repoPath.Path
$drive = "X:"
$localPropertiesPath = Join-Path $repoPathText "android\local.properties"

function Get-LocalProperty {
  param(
    [string]$Path,
    [string]$Key
  )

  if (-not (Test-Path $Path)) {
    return $null
  }

  $match = Get-Content $Path | Select-String -Pattern "^$([regex]::Escape($Key))=(.+)$" | Select-Object -First 1
  if (-not $match) {
    return $null
  }

  return $match.Matches[0].Groups[1].Value.Trim().Replace("\\", "\")
}

function Ensure-ToolingOnPath {
  param([string]$PropertiesPath)

  $flutterSdk = Get-LocalProperty -Path $PropertiesPath -Key "flutter.sdk"
  if ($flutterSdk) {
    $flutterBin = Join-Path $flutterSdk "bin"
    if ((Test-Path (Join-Path $flutterBin "flutter.bat")) -and -not (($env:Path -split ";") -contains $flutterBin)) {
      $env:Path = "$flutterBin;$env:Path"
    }
  }

  $androidSdk = Get-LocalProperty -Path $PropertiesPath -Key "sdk.dir"
  if ($androidSdk) {
    foreach ($toolPath in @(
      (Join-Path $androidSdk "platform-tools"),
      (Join-Path $androidSdk "emulator")
    )) {
      if ((Test-Path $toolPath) -and -not (($env:Path -split ";") -contains $toolPath)) {
        $env:Path = "$toolPath;$env:Path"
      }
    }
  }

  if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "Flutter SDK not found. Add flutter to PATH or set flutter.sdk in android/local.properties."
  }
}

function Test-RequiresShortPath {
  param([string]$Path)

  return $Path.Length -gt 90 -or $Path -cmatch "[^\u0000-\u007F]"
}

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

Ensure-ToolingOnPath -PropertiesPath $localPropertiesPath

$workingPath = $repoPathText
$usesSubstDrive = Test-RequiresShortPath -Path $repoPathText
if ($usesSubstDrive) {
  Ensure-SubstDrive -Letter $drive -TargetPath $repoPathText
  $workingPath = "$drive\"
}

Set-Location $workingPath

if ($Clean -or $usesSubstDrive) {
  if ($usesSubstDrive -and -not $Clean) {
    Write-Host "Using a subst drive for this path; running flutter clean to avoid mixed-root cache issues."
  }
  flutter clean
}

flutter pub get

$runArgs = @("run", "-d", $Device, "--target", "lib/main.dart")
if ($NoResident) {
  $runArgs += "--no-resident"
}

flutter @runArgs
