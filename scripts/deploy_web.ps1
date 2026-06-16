param(
    [string]$ServerIp = "63.250.61.198",
    [string]$ServerUser = "root",
    [int]$SshPort = 22,
    [string]$RemoteDir = "/var/www/bigbazar-web",
    [switch]$SkipBuild
)

$ErrorActionPreference = "Stop"

function Assert-CommandExists {
    param([string]$CommandName)

    if (-not (Get-Command $CommandName -ErrorAction SilentlyContinue)) {
        throw "Command '$CommandName' is not installed or not available in PATH."
    }
}

Assert-CommandExists "ssh"
Assert-CommandExists "scp"
Assert-CommandExists "flutter"

$target = "$ServerUser@$ServerIp"

if (-not $SkipBuild) {
    Write-Host "Installing dependencies..."
    flutter pub get

    Write-Host "Building Flutter Web release..."
    flutter build web --release
}

if (-not (Test-Path "build/web")) {
    throw "build/web does not exist. Run deployment without -SkipBuild or build manually."
}

Write-Host "Preparing remote directory $RemoteDir on $target ..."
ssh -p $SshPort $target "mkdir -p $RemoteDir"

Write-Host "Syncing files to server..."
scp -P $SshPort -r "build/web/*" "$target`:$RemoteDir/"

Write-Host "Validating and reloading Nginx..."
ssh -p $SshPort $target "nginx -t && systemctl reload nginx"

Write-Host "Deployment completed successfully to $ServerIp"
