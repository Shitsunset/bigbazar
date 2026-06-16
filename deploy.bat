@echo off
chcp 65001 >nul
cd /d "%~dp0"

if not exist "BigBazarKey.pem" (
    echo Ошибка: файл BigBazarKey.pem не найден в этой папке.
    pause
    exit /b 1
)

echo Fixing key permissions for OpenSSH...
icacls "BigBazarKey.pem" /inheritance:r >nul
icacls "BigBazarKey.pem" /grant:r "%USERDOMAIN%\%USERNAME%:(R)" >nul

echo Подключаюсь к серверу (по ключу): git pull, пересборка и перезапуск контейнеров...
ssh -t -i "BigBazarKey.pem" -o IdentitiesOnly=yes -o PreferredAuthentications=publickey -o PubkeyAuthentication=yes root@63.250.61.198 "if [ ! -d ~/marketplace ]; then echo 'ERROR: project directory ~/marketplace not found.'; echo 'Run once on server:'; echo '  mkdir -p ~/marketplace && cd ~/marketplace && git clone <REPO_URL> .'; exit 1; fi; if [ ! -d ~/marketplace/marketplace_app ]; then echo 'ERROR: app directory ~/marketplace/marketplace_app not found.'; exit 1; fi; cd ~/marketplace && git update-index --skip-worktree marketplace_app/docker-compose.yml marketplace_app/backend/.env database/.env 2>/dev/null || true && git pull --rebase --autostash origin main && cd marketplace_app && docker compose up -d --build marketplace_backend marketplace_frontend nginx"

pause
