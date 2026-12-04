param(
  [Parameter(Mandatory = $true)]
  [string]$Message
)

$ErrorActionPreference = 'Stop'
$cwd = (Get-Location).Path
if ($cwd -match '^[Dd]:') {
  throw "Refusing to run on D: drive ($cwd)."
}

git remote get-url origin | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'No git remote origin configured.' }

$tracked = git ls-files
$secrets = $tracked | Where-Object { $_ -match '(^\.env|service_role|\.pem$|\.key$)' }
if ($secrets) {
  throw "Refusing to push tracked secret files: $($secrets -join ', ')"
}

git add -A
$dirty = git status --porcelain
if ($dirty) {
  git commit -m $Message
  if ($LASTEXITCODE -ne 0) { throw 'git commit failed' }
}

git push origin HEAD
if ($LASTEXITCODE -ne 0) {
  git push --set-upstream origin HEAD
  if ($LASTEXITCODE -ne 0) { throw 'git push failed' }
}
Write-Host 'GitHub push succeeded.'
