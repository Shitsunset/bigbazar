# Deploy script: git pull + restart containers
# Run: .\deploy.ps1

$keyPath = Join-Path $PSScriptRoot "BigBazarKey.pem"
$server = "root@63.250.61.198"
$projectRoot = "~/marketplace"
$appDir = "marketplace_app"

if (-not (Test-Path $keyPath)) {
    Write-Host "Error: BigBazarKey.pem not found in $PSScriptRoot" -ForegroundColor Red
    exit 1
}

Write-Host "Fixing key permissions for OpenSSH..." -ForegroundColor Yellow
$aclUser = "$env:USERDOMAIN\$env:USERNAME"
icacls $keyPath /inheritance:r | Out-Null
icacls $keyPath /grant:r "${aclUser}:(R)" | Out-Null

$remoteCmd = "if [ ! -d $projectRoot ]; then echo 'ERROR: project directory $projectRoot not found.'; echo 'Run once on server:'; echo '  mkdir -p $projectRoot && cd $projectRoot && git clone <REPO_URL> .'; exit 1; fi; if [ ! -d $projectRoot/$appDir ]; then echo 'ERROR: app directory $projectRoot/$appDir not found.'; exit 1; fi; cd $projectRoot && git update-index --skip-worktree marketplace_app/docker-compose.yml marketplace_app/backend/.env database/.env 2>/dev/null || true && git pull --rebase --autostash origin main && cd $appDir && docker compose up -d --build marketplace_backend marketplace_frontend nginx"

Write-Host "Connecting with key: pull, rebuild, restart containers..." -ForegroundColor Cyan
ssh -t -i $keyPath -o IdentitiesOnly=yes -o PreferredAuthentications=publickey -o PubkeyAuthentication=yes $server $remoteCmd
