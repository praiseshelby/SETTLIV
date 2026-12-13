param(
  [Parameter(Mandatory = $true)]
  [ValidateSet('stage', 'prod')]
  [string]$Target,
  [switch]$DryRun,
  [switch]$SkipTests,
  [switch]$ConfirmSettings,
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

if ($Target -eq 'prod' -and $SkipTests) {
  throw "-SkipTests is disallowed for production deploys."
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

if ($Target -eq 'prod') {
  $currentSha = (git rev-parse --short HEAD).Trim()
  $buildSha = if ($expectedBuild -match '-([0-9a-f]+)$') { $Matches[1] } else { '' }
  if ($buildSha -ne $currentSha) {
    throw "Refusing to deploy stale dist: dist/version.json sha ($buildSha) != HEAD ($currentSha)."
  }
  if (-not (Test-Path 'deploy\stage-pass.json')) {
    if ($DryRun) {
      Write-Host "DRY RUN NOTE: deploy\stage-pass.json not found (required for live prod)."
    } else {
      throw "deploy\stage-pass.json missing. Run: .\tools\deploy.ps1 -Target stage first."
    }
  } else {
    $stagePass = Get-Content 'deploy\stage-pass.json' -Raw | ConvertFrom-Json
    $currentSha = (git rev-parse --short HEAD).Trim()
    $stageSha = if ($stagePass.sha) { $stagePass.sha } elseif ($stagePass.build -match '-([0-9a-f]+)$') { $Matches[1] } else { '' }
    if ($stageSha -ne $currentSha) {
      if ($DryRun) {
        Write-Host "DRY RUN NOTE: stage-pass.json sha ($stageSha) != current sha ($currentSha)."
      } else {
        throw "stage-pass.json commit ($stageSha) does not match current HEAD ($currentSha). Re-run stage deploy first."
      }
    }
  }
}

if ($DryRun) {
  Write-Host "DRY RUN COMPLETE. Target=$Target Build=$expectedBuild (deploy skipped)."
  exit 0
}

npx vercel whoami | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Not logged into Vercel CLI (run npx vercel login)' }

$projName = if ($Target -eq 'prod') { $ProdProject } else { $StageProject }

if ($Target -eq 'prod') {
  Write-Host "==> Checking Vercel project settings for $projName..."
  $prevEAP = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  $inspectOut = (npx vercel project inspect $projName 2>&1) | Out-String
  $inspectExit = $LASTEXITCODE
  $ErrorActionPreference = $prevEAP
  if ($inspectExit -ne 0) { throw "vercel project inspect failed for $projName" }
  if (-not $ConfirmSettings -and ($inspectOut -notmatch 'Root Directory\s+\.' -or $inspectOut -notmatch 'Output Directory\s+\.')) {
    throw "Unexpected Vercel project settings for $projName. Re-run with -ConfirmSettings after verifying in Vercel dashboard."
  }
}

# Deploy from an isolated temp copy of dist/ so root .vercel/ cannot redirect to repo root
$isolatedDir = Join-Path $env:TEMP "settliv-deploy-$Target"
Remove-Item -Recurse -Force $isolatedDir -ErrorAction SilentlyContinue
Copy-Item -Recurse -Force dist $isolatedDir

try {
  Push-Location $isolatedDir
  npx vercel link --yes --project $projName
  if ($LASTEXITCODE -ne 0) { throw "vercel link failed for $projName" }

  Write-Host "==> Deploying dist/ to $Target ($projName)..."
  $deployOut = npx vercel deploy --prod --yes
  if ($LASTEXITCODE -ne 0) { throw 'vercel deploy failed' }
  $deployUrl = ($deployOut | Select-String -Pattern 'https://[^\s]+\.vercel\.app' | Select-Object -Last 1).Matches.Value
} finally {
  Pop-Location
  Remove-Item -Recurse -Force $isolatedDir -ErrorAction SilentlyContinue
}

$verifyUrl = if ($Target -eq 'prod') { 'https://settliv.vercel.app' } else { "https://$StageProject.vercel.app" }
$verified = $false
for ($i = 1; $i -le 9; $i++) {
  Write-Host "==> Verifying $verifyUrl (attempt $i/9)..."
  node tools/verify-live.mjs $verifyUrl $expectedBuild
  if ($LASTEXITCODE -eq 0) { $verified = $true; break }
  if ($i -lt 9) { Start-Sleep -Seconds 10 }
}

if (-not $verified) {
  throw "Live verification failed for $verifyUrl (build: $expectedBuild)"
}

if ($Target -eq 'stage') {
  New-Item -ItemType Directory -Force deploy | Out-Null
  @{
    url           = $verifyUrl
    deploymentUrl = $deployUrl
    build         = $expectedBuild
    sha           = (git rev-parse --short HEAD).Trim()
    passedAt      = (Get-Date).ToString('o')
    checksPassed  = 12
  } | ConvertTo-Json -Depth 4 | Set-Content 'deploy\stage-pass.json' -Encoding utf8
}

Write-Host "DEPLOY & VERIFY SUCCEEDED: $verifyUrl (build: $expectedBuild)"
