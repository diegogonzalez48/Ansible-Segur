# Prepara un Windows Server 2025 perquè Ansible hi entri per SSH amb clau. Executa'l com a administrador:
#   .\prepara-ssh.ps1 -ClauPublica 'ssh-ed25519 AAAA... ansible@control'
#requires -RunAsAdministrator
param([Parameter(Mandatory)][ValidatePattern('^ssh-ed25519 ')][string]$ClauPublica)
$ErrorActionPreference = 'Stop'

if (-not (Get-Service sshd -ErrorAction Ignore)) {
    Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0 | Out-Null
}
Set-Service sshd -StartupType Automatic
Start-Service sshd

# Els administradors tenen les claus en un fitxer comú, que només poden tocar SYSTEM i Administrators.
$fitxer = "$env:ProgramData\ssh\administrators_authorized_keys"
Set-Content -Path $fitxer -Value $ClauPublica -Encoding ascii
icacls $fitxer /inheritance:r /grant '*S-1-5-32-544:F' /grant '*S-1-5-18:F' | Out-Null

New-ItemProperty -Path 'HKLM:\SOFTWARE\OpenSSH' -Name DefaultShell -PropertyType String -Force `
    -Value "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" | Out-Null

# Només amb clau.
$config = "$env:ProgramData\ssh\sshd_config"
$text = (Get-Content $config) -replace '^\s*#?\s*PasswordAuthentication.*$', 'PasswordAuthentication no'
Set-Content -Path $config -Value $text -Encoding ascii
Restart-Service sshd
'SSH a punt, només amb clau.'
