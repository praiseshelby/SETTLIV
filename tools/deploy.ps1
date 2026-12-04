param(
  [Parameter(Mandatory = $true)]
  [ValidateSet('stage', 'prod')]
  [string]$Target,
  [switch]$DryRun,
  [switch]$SkipTests,
  [string]$StageProject = 'settliv-stage',
  [string]$ProdProject = 'settliv'
)

$ErrorActionPreference = 'Stop'
$cwd = (Get-Location).Path

if ($cwd -match '^[Dd]:') {
  throw "Refusing to run on D: drive ($cwd)."
}
if (-not (Test-Path 'pubspec.yaml')) {
  throw "pubspec.yaml not found in $cwd. Run from project root."
}

if ($Target -eq 'prod' -and -not $DryRun) {
  $st = git status --porcelain
  if ($st) {
    throw "git status must be clean for prod deploy. Commit or stash changes first."
  }
}

Write-Host '==> flutter pub get'
flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }

Write-Host '==> flutter analyze'
flutter analyze --no-fatal-infos --no-fatal-warnings
if ($LASTEXITCODE -ne 0) { throw 'flutter analyze failed' }

if (-not $SkipTests) {
  Write-Host '==> flutter test'
  flutter test
  if ($LASTEXITCODE -ne 0) { throw 'flutter test failed' }
}

Write-Host '==> flutter build web --release --no-web-resources-cdn --base-href /app/ --pwa-strategy=none'
flutter build web --release --no-web-resources-cdn --base-href /app/ --pwa-strategy=none
if ($LASTEXITCODE -ne 0) { throw 'flutter build web failed' }

Write-Host '==> node tools/assemble.mjs'
node tools/assemble.mjs
if ($LASTEXITCODE -ne 0) { throw 'tools/assemble.mjs failed' }

if (-not $SkipTests -and (Test-Path 'tools\e2e\package.json')) {
  Write-Host '==> running e2e tests'
  Push-Location tools\e2e
  npx playwright test
  $e2eExit = $LASTEXITCODE
  Pop-Location
  if ($e2eExit -ne 0) { throw 'Playwright e2e tests failed' }
}

$ver = Get-Content dist\version.json -Raw | ConvertFrom-Json
$expectedBuild = $ver.build

if ($DryRun) {
  Write-Host "DRY RUN COMPLETE. Target=$Target Build=$expectedBuild (deploy skipped)."
  exit 0
}

$idsPath = 'deploy\vercel-ids.json'
New-Item -ItemType Directory -Force deploy | Out-Null
$ids = if (Test-Path $idsPath) { Get-Content $idsPath -Raw | ConvertFrom-Json } else { [PSCustomObject]@{} }

$projName = if ($Target -eq 'prod') { $ProdProject } else { $StageProject }
$targetEntry = $ids.PSObject.Properties[$Target].Value
if (-not $targetEntry -or -not $targetEntry.orgId -or -not $targetEntry.projectId) {
  $linkDir = "deploy\link-$Target"
  New-Item -ItemType Directory -Force $linkDir | Out-Null
  npx vercel link --yes --project $projName --cwd $linkDir
  if ($LASTEXITCODE -ne 0) { throw "vercel link failed for $projName" }
  $linked = Get-Content "$linkDir\.vercel\project.json" -Raw | ConvertFrom-Json
  $ids | Add-Member -NotePropertyName $Target -NotePropertyValue @{ orgId = $linked.orgId; projectId = $linked.projectId } -Force
  $ids | ConvertTo-Json -Depth 4 | Set-Content $idsPath -Encoding utf8
  $targetEntry = $ids.PSObject.Properties[$Target].Value
}

npx vercel whoami | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Not logged into Vercel CLI (run npx vercel login)' }

$env:VERCEL_ORG_ID = $targetEntry.orgId
$env:VERCEL_PROJECT_ID = $targetEntry.projectId

Write-Host "==> Deploying dist/ to $Target ($projName)..."
$deployUrl = (npx vercel deploy dist --prod --yes | Select-Object -Last 1).Trim()
if ($LASTEXITCODE -ne 0) { throw 'vercel deploy failed' }

$verifyUrl = if ($Target -eq 'prod') { 'https://settliv.vercel.app' } else { $deployUrl }
$verified = $false
for ($i = 1; $i -le 6; $i++) {
  Write-Host "==> Verifying $verifyUrl (attempt $i/6)..."
  node tools/verify-live.mjs $verifyUrl $expectedBuild
  if ($LASTEXITCODE -eq 0) { $verified = $true; break }
  if ($i -lt 6) { Start-Sleep -Seconds 10 }
}
if (-not $verified) { throw "Live verification failed for $verifyUrl" }

Write-Host ''
Write-Host "DEPLOYED URL: $verifyUrl"
Write-Host "BUILD ID:     $expectedBuild"
Write-Host 'ROLLBACK:     npx vercel rollback   (or Vercel Dashboard > Deployments > previous deployment > Promote)'
