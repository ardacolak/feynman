[CmdletBinding()]
param(
    [string]$EnvFile = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
if ([string]::IsNullOrWhiteSpace($EnvFile)) {
    $EnvFile = Join-Path $scriptRoot 'release.env'
}

$projectRoot = (Resolve-Path (Join-Path $scriptRoot '..')).Path
$androidDir = Join-Path $projectRoot 'android'
$androidAppDir = Join-Path $androidDir 'app'
$keyPropertiesPath = Join-Path $androidDir 'key.properties'
$googleServicesPath = Join-Path $androidAppDir 'google-services.json'
$bundleOutputPath = Join-Path $projectRoot 'build\app\outputs\bundle\release\app-release.aab'
$expectedPackageId = 'ai.feynman.mobile'

$requiredKeys = @(
    'FIREBASE_AI_ENABLED',
    'FEYNMAN_PUBLIC_BASE_URL',
    'FEYNMAN_ACCOUNT_DELETION_URL',
    'FEYNMAN_PLAY_STORE_PACKAGE_ID',
    'FEYNMAN_RELEASE_CHANNEL'
)

$optionalKeys = @(
    'ADAPTY_PUBLIC_SDK_KEY',
    'ADAPTY_PAYWALL_PLACEMENT_ID',
    'ADAPTY_ACCESS_LEVEL_PREMIUM',
    'FIREBASE_AI_MODEL',
    'FIREBASE_AI_BACKEND',
    'FIREBASE_AI_LOCATION',
    'FEYNMAN_REMOTE_GENERATION_ENDPOINT',
    'FEYNMAN_ENABLE_UPLOADED_AUDIO_FLOW',
    'FEYNMAN_ENABLE_RECORDED_AUDIO_FLOW',
    'FEYNMAN_PREMIUM_LOCKS_ENABLED',
    'FEYNMAN_PREMIUM_ENTRY_POINTS_ENABLED',
    'FIREBASE_APP_CHECK_ENABLED',
    'FIREBASE_APP_CHECK_ANDROID_PROVIDER'
)

function Fail {
    param([string]$Message)
    throw $Message
}

function Test-AsciiPath {
    param([string]$Value)

    foreach ($character in $Value.ToCharArray()) {
        if ([int][char]$character -gt 127) {
            return $false
        }
    }

    return $true
}

function Assert-SafeProjectPath {
    param([string]$Path)

    if ($Path -match 'OneDrive') {
        Fail "Release build must run outside OneDrive. Move the project to an ASCII path such as C:\dev\Faymen_AI and retry."
    }

    if (-not (Test-AsciiPath -Value $Path)) {
        Fail "Release build path must contain ASCII characters only. Current path: $Path"
    }
}

function Read-KeyValueFile {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        Fail "Missing release env file: $Path. Copy scripts/release.env.example to scripts/release.env first."
    }

    $values = [ordered]@{}
    $lineNumber = 0
    foreach ($rawLine in Get-Content $Path) {
        $lineNumber += 1
        $line = $rawLine.Trim()
        if ([string]::IsNullOrWhiteSpace($line) -or $line.StartsWith('#')) {
            continue
        }

        $separatorIndex = $line.IndexOf('=')
        if ($separatorIndex -lt 1) {
            Fail "Invalid line in $Path at $lineNumber. Expected KEY=VALUE format."
        }

        $key = $line.Substring(0, $separatorIndex).Trim()
        $value = $line.Substring($separatorIndex + 1).Trim()

        if (($value.StartsWith('"') -and $value.EndsWith('"')) -or
            ($value.StartsWith("'") -and $value.EndsWith("'"))) {
            $value = $value.Substring(1, $value.Length - 2)
        }

        $values[$key] = $value
    }

    return $values
}

function Read-JavaPropertiesFile {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        Fail "Missing Android signing config: $Path"
    }

    $values = [ordered]@{}
    foreach ($rawLine in Get-Content $Path) {
        $line = $rawLine.Trim()
        if ([string]::IsNullOrWhiteSpace($line) -or $line.StartsWith('#')) {
            continue
        }

        $separatorIndex = $line.IndexOf('=')
        if ($separatorIndex -lt 1) {
            continue
        }

        $key = $line.Substring(0, $separatorIndex).Trim()
        $value = $line.Substring($separatorIndex + 1).Trim()
        $values[$key] = $value
    }

    return $values
}

function Get-RequiredValue {
    param(
        [System.Collections.IDictionary]$Values,
        [string]$Key
    )

    if (-not $Values.Contains($Key)) {
        Fail "Missing required release setting '$Key' in $EnvFile."
    }

    return [string]$Values[$Key]
}

function Parse-Bool {
    param(
        [string]$Key,
        [string]$Value
    )

    $normalized = $Value.Trim().ToLowerInvariant()
    switch ($normalized) {
        'true' { return $true }
        'false' { return $false }
        default {
            Fail "$Key must be 'true' or 'false'."
        }
    }
}

function Assert-NonEmpty {
    param(
        [string]$Key,
        [string]$Value
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        Fail "$Key cannot be empty in release env."
    }
}

function Assert-AllOrNone {
    param(
        [System.Collections.IDictionary]$Values,
        [string[]]$Keys,
        [string]$Label
    )

    $filled = @()
    foreach ($key in $Keys) {
        if ($Values.Contains($key) -and -not [string]::IsNullOrWhiteSpace([string]$Values[$key])) {
            $filled += $key
        }
    }

    if ($filled.Count -eq 0 -or $filled.Count -eq $Keys.Count) {
        return
    }

    Fail "$Label settings must be provided together or left blank together: $($Keys -join ', ')"
}

function Assert-HttpsUrl {
    param(
        [string]$Key,
        [string]$Value,
        [bool]$AllowEmpty = $false
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        if ($AllowEmpty) {
            return
        }

        Fail "$Key cannot be empty in release env."
    }

    $uri = $null
    if (-not [Uri]::TryCreate($Value, [UriKind]::Absolute, [ref]$uri)) {
        Fail "$Key must be a valid absolute HTTPS URL."
    }

    if ($uri.Scheme -ne 'https') {
        Fail "$Key must use HTTPS."
    }

    $uriHost = $uri.Host.ToLowerInvariant()
    if ([string]::IsNullOrWhiteSpace($uriHost)) {
        Fail "$Key must include a public host."
    }

    if ($uriHost -in @('localhost', '127.0.0.1', '10.0.2.2', 'example.com') -or
        $uriHost.EndsWith('.example.com')) {
        Fail "$Key must point to a public production host, not $uriHost."
    }
}

function Assert-ConfiguredGoogleServices {
    param(
        [string]$Path,
        [string]$PackageId
    )

    if (-not (Test-Path $Path)) {
        Fail "Missing Firebase config: $Path"
    }

    $json = Get-Content $Path -Raw | ConvertFrom-Json
    $matchedClient = $null
    foreach ($client in $json.client) {
        if ($client.client_info.android_client_info.package_name -eq $PackageId) {
            $matchedClient = $client
            break
        }
    }

    if ($null -eq $matchedClient) {
        Fail "google-services.json does not contain package $PackageId."
    }

    if ($null -eq $matchedClient.oauth_client -or $matchedClient.oauth_client.Count -lt 1) {
        Fail "google-services.json has no oauth_client entries for $PackageId. Re-download it from Firebase after adding the release SHA fingerprints."
    }
}

function Assert-SigningReady {
    param([string]$Path)

    $properties = Read-JavaPropertiesFile -Path $Path
    foreach ($key in @('storePassword', 'keyPassword', 'keyAlias', 'storeFile')) {
        if (-not $properties.Contains($key) -or [string]::IsNullOrWhiteSpace($properties[$key])) {
            Fail "android/key.properties is missing '$key'."
        }
    }

    $storeFileValue = [string]$properties['storeFile']
    $keystorePath = if ([System.IO.Path]::IsPathRooted($storeFileValue)) {
        $storeFileValue
    } else {
        [System.IO.Path]::GetFullPath((Join-Path $androidAppDir $storeFileValue))
    }

    if (-not (Test-Path $keystorePath)) {
        Fail "Release keystore not found: $keystorePath"
    }
}

function Build-DartDefineArgs {
    param(
        [System.Collections.IDictionary]$Values,
        [string[]]$Keys
    )

    $args = New-Object System.Collections.Generic.List[string]
    foreach ($key in $Keys) {
        if (-not $Values.Contains($key)) {
            continue
        }

        $value = [string]$Values[$key]
        if ([string]::IsNullOrWhiteSpace($value)) {
            continue
        }

        $args.Add("--dart-define=$key=$value")
    }

    return $args
}

Assert-SafeProjectPath -Path $projectRoot

$envValues = Read-KeyValueFile -Path $EnvFile
foreach ($key in $requiredKeys) {
    [void](Get-RequiredValue -Values $envValues -Key $key)
}

$firebaseAiEnabled = Parse-Bool -Key 'FIREBASE_AI_ENABLED' -Value (Get-RequiredValue -Values $envValues -Key 'FIREBASE_AI_ENABLED')
$uploadedAudioEnabled = $false
if ($envValues.Contains('FEYNMAN_ENABLE_UPLOADED_AUDIO_FLOW')) {
    $uploadedAudioEnabled = Parse-Bool -Key 'FEYNMAN_ENABLE_UPLOADED_AUDIO_FLOW' -Value ([string]$envValues['FEYNMAN_ENABLE_UPLOADED_AUDIO_FLOW'])
}

$recordedAudioEnabled = $true
if ($envValues.Contains('FEYNMAN_ENABLE_RECORDED_AUDIO_FLOW')) {
    $recordedAudioEnabled = Parse-Bool -Key 'FEYNMAN_ENABLE_RECORDED_AUDIO_FLOW' -Value ([string]$envValues['FEYNMAN_ENABLE_RECORDED_AUDIO_FLOW'])
}
if ($envValues.Contains('FEYNMAN_PREMIUM_LOCKS_ENABLED')) {
    [void](Parse-Bool -Key 'FEYNMAN_PREMIUM_LOCKS_ENABLED' -Value ([string]$envValues['FEYNMAN_PREMIUM_LOCKS_ENABLED']))
}
if ($envValues.Contains('FEYNMAN_PREMIUM_ENTRY_POINTS_ENABLED')) {
    [void](Parse-Bool -Key 'FEYNMAN_PREMIUM_ENTRY_POINTS_ENABLED' -Value ([string]$envValues['FEYNMAN_PREMIUM_ENTRY_POINTS_ENABLED']))
}

Assert-NonEmpty -Key 'FEYNMAN_RELEASE_CHANNEL' -Value $envValues['FEYNMAN_RELEASE_CHANNEL']
Assert-HttpsUrl -Key 'FEYNMAN_PUBLIC_BASE_URL' -Value $envValues['FEYNMAN_PUBLIC_BASE_URL']
Assert-HttpsUrl -Key 'FEYNMAN_ACCOUNT_DELETION_URL' -Value $envValues['FEYNMAN_ACCOUNT_DELETION_URL']
Assert-AllOrNone -Values $envValues -Keys @(
    'ADAPTY_PUBLIC_SDK_KEY',
    'ADAPTY_PAYWALL_PLACEMENT_ID',
    'ADAPTY_ACCESS_LEVEL_PREMIUM'
) -Label 'Adapty'

$packageId = [string]$envValues['FEYNMAN_PLAY_STORE_PACKAGE_ID']
if ($packageId -ne $expectedPackageId) {
    Fail "FEYNMAN_PLAY_STORE_PACKAGE_ID must equal $expectedPackageId."
}

$remoteEndpoint = ''
if ($envValues.Contains('FEYNMAN_REMOTE_GENERATION_ENDPOINT')) {
    $remoteEndpoint = [string]$envValues['FEYNMAN_REMOTE_GENERATION_ENDPOINT']
}
if ($firebaseAiEnabled) {
    Assert-NonEmpty -Key 'FIREBASE_AI_MODEL' -Value ([string]$envValues['FIREBASE_AI_MODEL'])
    Assert-NonEmpty -Key 'FIREBASE_AI_BACKEND' -Value ([string]$envValues['FIREBASE_AI_BACKEND'])
    Assert-NonEmpty -Key 'FIREBASE_AI_LOCATION' -Value ([string]$envValues['FIREBASE_AI_LOCATION'])
    Assert-HttpsUrl -Key 'FEYNMAN_REMOTE_GENERATION_ENDPOINT' -Value $remoteEndpoint -AllowEmpty $true
} else {
    Assert-HttpsUrl -Key 'FEYNMAN_REMOTE_GENERATION_ENDPOINT' -Value $remoteEndpoint
}

if ($envValues.Contains('FIREBASE_APP_CHECK_ENABLED')) {
    $appCheckEnabled = Parse-Bool -Key 'FIREBASE_APP_CHECK_ENABLED' -Value ([string]$envValues['FIREBASE_APP_CHECK_ENABLED'])
    if ($appCheckEnabled) {
        $provider = ''
        if ($envValues.Contains('FIREBASE_APP_CHECK_ANDROID_PROVIDER')) {
            $provider = [string]$envValues['FIREBASE_APP_CHECK_ANDROID_PROVIDER']
        }

        if ($provider.Trim().ToLowerInvariant() -ne 'play_integrity') {
            Fail "FIREBASE_APP_CHECK_ANDROID_PROVIDER must be play_integrity when FIREBASE_APP_CHECK_ENABLED=true."
        }
    }
}

if ($uploadedAudioEnabled -or $recordedAudioEnabled) {
    Write-Host "Audio flows are enabled for release. Make sure their production transcription path is validated before uploading." -ForegroundColor Yellow
}

Assert-SigningReady -Path $keyPropertiesPath
Assert-ConfiguredGoogleServices -Path $googleServicesPath -PackageId $expectedPackageId

$dartDefineArgs = Build-DartDefineArgs -Values $envValues -Keys ($requiredKeys + $optionalKeys)
$flutterArgs = @('build', 'appbundle', '--release')
$flutterArgs += $dartDefineArgs

Push-Location $projectRoot
try {
    & flutter @flutterArgs
    if ($LASTEXITCODE -ne 0) {
        Fail "flutter build appbundle failed with exit code $LASTEXITCODE."
    }
} finally {
    Pop-Location
}

if (-not (Test-Path $bundleOutputPath)) {
    Fail "Expected release bundle was not created: $bundleOutputPath"
}

Write-Host "Release app bundle ready:" -ForegroundColor Green
Write-Host $bundleOutputPath
