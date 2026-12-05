[CmdletBinding()]
param (
    [switch]$KeepTargetKnownFolder,
    [switch]$RestartExplorer
)

Start-Transcript -Path "C:\scripts\task_log.txt" -Append
try {
    $ErrorActionPreference = 'Stop'

    $accountKeyPath = 'HKCU:\Software\Microsoft\OneDrive\Accounts\Personal'
    $clsidBasePath   = 'HKCU:\SOFTWARE\Classes\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}'
    $initBagPath     = Join-Path $clsidBasePath 'Instance\InitPropertyBag'

    Write-Host "Пользователь: $env:USERNAME, HKCU: $env:USERPROFILE"

    if (-not (Test-Path -Path $accountKeyPath)) {
        Write-Error "Не найден раздел настроек аккаунта OneDrive: $accountKeyPath"
        exit 1
    }

    $accountProps = Get-ItemProperty -Path $accountKeyPath -ErrorAction Stop
    $userFolder   = $accountProps.UserFolder

    if ([string]::IsNullOrWhiteSpace($userFolder)) {
        Write-Error "В разделе $accountKeyPath отсутствует или пуст параметр 'UserFolder'."
        exit 1
    }

    $resolvedFolder = [Environment]::ExpandEnvironmentVariables($userFolder.Trim())
    Write-Host "UserFolder из реестра: $resolvedFolder"

    if (-not (Test-Path -Path $resolvedFolder -PathType Container)) {
        Write-Warning "Папка '$resolvedFolder' сейчас не найдена. Путь всё равно будет записан."
    }

    if (-not (Test-Path -Path $clsidBasePath)) {
        New-Item -Path $clsidBasePath -Force | Out-Null
    }
    if (-not (Test-Path -Path $initBagPath)) {
        New-Item -Path $initBagPath -Force | Out-Null
    }

    Set-ItemProperty -Path $clsidBasePath -Name 'System.IsPinnedToNameSpaceTree' -Type DWord -Value 1
    Set-ItemProperty -Path $initBagPath -Name 'TargetFolderPath' -Type String -Value $resolvedFolder

    if (-not $KeepTargetKnownFolder) {
        $initBagProps = Get-ItemProperty -Path $initBagPath -ErrorAction SilentlyContinue
        if ($null -ne $initBagProps -and ($initBagProps.PSObject.Properties.Name -contains 'TargetKnownFolder')) {
            Remove-ItemProperty -Path $initBagPath -Name 'TargetKnownFolder' -Force
        }
    }

    Write-Host "Готово. TargetFolderPath установлен в: $resolvedFolder" -ForegroundColor Green

    Write-Host "Перезапускаю explorer.exe..." -ForegroundColor Yellow
    Stop-Process -Name 'explorer' -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 700
    if (-not (Get-Process -Name 'explorer' -ErrorAction SilentlyContinue)) {
        Start-Process -FilePath "$env:WINDIR\explorer.exe"
    }
}
finally {
    Stop-Transcript
}
