# prova-windows.ps1 — prova l'ampliació A1 en un Windows Server 2025 d'un sol ús, amb el node de control dins de WSL 1.
$ErrorActionPreference = 'Stop'
$env:WSL_UTF8 = 1
$distro = 'Ubuntu-24.04'
wsl --set-default-version 1 | Out-Null
wsl --install $distro --no-launch --web-download | Out-Null
$guio = '/mnt/' + $PSScriptRoot.Substring(0, 1).ToLower() + $PSScriptRoot.Substring(2).Replace('\', '/') + '/prova-windows.sh'
wsl -d $distro -u root -- bash $guio prepara
if ($LASTEXITCODE) { throw 'Ha fallat la preparació' }
& "$PSScriptRoot/../exemples/windows/prepara-ssh.ps1" -ClauPublica (wsl -d $distro -u root -- cat /root/.claus/id_ansible.pub).Trim()
wsl -d $distro -u root -- bash $guio executa $env:USERNAME
if ($LASTEXITCODE) { throw 'Ha fallat la prova' }
