param(
  [string]$Version = "1.0.0",
  [int]$BuildNumber = 1,
  [string]$EnvFile = "",
  [string]$Notes = "Android release build of CatChat."
)

$ErrorActionPreference = "Stop"
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$SourceDir = Join-Path $RepoRoot "Source-Code"
$ApkDir = Join-Path $RepoRoot "apk"
$TempDir = Join-Path $env:TEMP "catchat-release-build"
$FlutterBat = if (Test-Path "C:\src\flutter\bin\flutter.bat") { "C:\src\flutter\bin\flutter.bat" } else { "flutter" }

Write-Host "1/4 Mirroring Source-Code/ to $TempDir (outside OneDrive)..."
if (Test-Path $TempDir) { Remove-Item -Recurse -Force $TempDir }
robocopy $SourceDir $TempDir /E /XD build .dart_tool .idea .gradle | Out-Null
if ($LASTEXITCODE -ge 8) { throw "Robocopy failed with exit code $LASTEXITCODE" }

Push-Location $TempDir
try {
  Write-Host "2/4 Running flutter pub get, analyze, and test..."
  & $FlutterBat pub get
  if ($LASTEXITCODE -ne 0) { throw "flutter pub get failed" }
  & $FlutterBat analyze --no-fatal-infos
  if ($LASTEXITCODE -ne 0) { throw "flutter analyze failed" }
  & $FlutterBat test
  if ($LASTEXITCODE -ne 0) { throw "flutter test failed" }

  Write-Host "3/4 Building release APK v$Version+$BuildNumber..."
  $buildArgs = @("build", "apk", "--release", "--build-name=$Version", "--build-number=$BuildNumber")
  if ($EnvFile -and (Test-Path $EnvFile)) {
    $buildArgs += "--dart-define-from-file=$EnvFile"
  }
  & $FlutterBat @buildArgs
  if ($LASTEXITCODE -ne 0) { throw "flutter build apk failed" }
} finally {
  Pop-Location
}

Write-Host "4/4 Copying APK and updating download/releases.json..."
$BuiltApk = Join-Path $TempDir "build\app\outputs\flutter-apk\app-release.apk"
if (-not (Test-Path $ApkDir)) { New-Item -ItemType Directory -Path $ApkDir -Force | Out-Null }
$TargetName = "catchat-$Version.apk"
$TargetPath = Join-Path $ApkDir $TargetName
Copy-Item -Path $BuiltApk -Destination $TargetPath -Force

$FileInfo = Get-Item $TargetPath
$SizeMiB = "{0:N2} MiB" -f ($FileInfo.Length / 1MB)
$Sha256 = (Get-FileHash -Path $TargetPath -Algorithm SHA256).Hash
$ReleaseDate = (Get-Date).ToString("yyyy-MM-dd")

$ManifestPath = Join-Path $RepoRoot "download\releases.json"
$Entry = [ordered]@{
  version     = $Version
  buildNumber = $BuildNumber
  packageId   = "com.example.catchat"
  releaseDate = $ReleaseDate
  fileName    = $TargetName
  apkUrl      = "../apk/$TargetName"
  sizeBytes   = $FileInfo.Length
  sizeLabel   = $SizeMiB
  sha256      = $Sha256
  notes       = $Notes
}

$Existing = @()
if (Test-Path $ManifestPath) {
  $Parsed = Get-Content $ManifestPath -Raw | ConvertFrom-Json
  if ($Parsed.releases) {
    $Existing = @($Parsed.releases | Where-Object { $_.version -ne $Version -or $_.buildNumber -ne $BuildNumber })
  }
}

$Manifest = [ordered]@{
  appName = "CatChat"
  latest  = $Entry
  releases = @($Entry) + $Existing
}

$Manifest | ConvertTo-Json -Depth 6 | Set-Content -Path $ManifestPath -Encoding UTF8
Write-Host "Done! Built $TargetPath ($SizeMiB) SHA-256: $Sha256"
