# Windows PowerShell 5.1. Запускать от имени администратора.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function Invoke-MicrosoftTool {
    param([string]$Path, [string[]]$Arguments)

    $signature = Get-AuthenticodeSignature -LiteralPath $Path
    if ($signature.Status -ne 'Valid' -or
        $signature.SignerCertificate.GetNameInfo('SimpleName', $false) -ne 'Microsoft Corporation') {
        throw "Не удалось подтвердить подпись Microsoft у $Path."
    }

    $process = Start-Process -FilePath $Path -ArgumentList $Arguments -WorkingDirectory (Split-Path -Parent $Path) -NoNewWindow -Wait -PassThru
    if ($process.ExitCode -ne 0) {
        throw "$([IO.Path]::GetFileName($Path)) завершился с кодом $($process.ExitCode)."
    }
}

function Save-OfficeDistribution {
    param([string]$WorkDirectory, [string]$Destination)

    Write-Host 'Загрузка Office Deployment Tool с сайта Microsoft...'
    $downloadPage = 'https://www.microsoft.com/en-us/download/details.aspx?id=49117'
    $page = Invoke-WebRequest -Uri $downloadPage -UseBasicParsing -TimeoutSec 120
    $downloadLink = [regex]::Match($page.Content, 'https://download\.microsoft\.com/download/[\w/-]+/officedeploymenttool_\d+-\d+\.exe', 'IgnoreCase')
    if (-not $downloadLink.Success) {
        throw "На странице Microsoft не найдена ссылка на Office Deployment Tool: $downloadPage"
    }

    $extractor = Join-Path $WorkDirectory 'odt.exe'
    Invoke-WebRequest -Uri $downloadLink.Value -OutFile $extractor -UseBasicParsing -TimeoutSec 120
    Invoke-MicrosoftTool -Path $extractor -Arguments @('/quiet', ('/extract:"{0}"' -f $WorkDirectory))

    $setup = Join-Path $WorkDirectory 'setup.exe'
    $downloadConfig = Join-Path $WorkDirectory 'download.xml'
    [xml]$config = @'
<Configuration>
  <Add OfficeClientEdition="64" Channel="PerpetualVL2024">
    <Product ID="Standard2024Volume">
      <Language ID="ru-ru" />
    </Product>
  </Add>
</Configuration>
'@

    New-Item -ItemType Directory -Path $Destination -Force | Out-Null
    $config.Configuration.Add.SetAttribute('SourcePath', $Destination)
    $config.Save($downloadConfig)

    Write-Host 'Загрузка файлов Office LTSC 2024 Standard с Microsoft Office CDN...'
    Invoke-MicrosoftTool -Path $setup -Arguments @('/download', ('"{0}"' -f $downloadConfig))

    $dataDirectory = Join-Path $Destination 'Office\Data'
    $coreFile = Get-ChildItem -LiteralPath $dataDirectory -Directory | ForEach-Object {
        Get-Item -LiteralPath (Join-Path $_.FullName 'stream.x64.x-none.dat') -ErrorAction SilentlyContinue
    } | Where-Object Length -GT 0 | Select-Object -First 1
    if (-not $coreFile) {
        throw 'Office Deployment Tool не сохранил файлы дистрибутива.'
    }

    Copy-Item -LiteralPath $setup -Destination (Join-Path $Destination 'setup.exe') -Force
    $config.Configuration.Add.RemoveAttribute('SourcePath')
    $config.Save((Join-Path $Destination 'configuration.xml'))
    Write-Host "Дистрибутив сохранён в $Destination."
}

function Remove-DesktopOffice {
    param([string]$WorkDirectory)

    $clickToRun = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration' -ErrorAction SilentlyContinue
    $products = @($clickToRun.ProductReleaseIds -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($products -contains 'Standard2024Volume') {
        Write-Host 'Office LTSC 2024 Standard уже установлен. Пропускаем очистку настольного Office.'
        return
    }

    $uninstallKeys = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    $officeMsi = Get-ItemProperty -Path $uninstallKeys -ErrorAction SilentlyContinue | Where-Object {
        $_.WindowsInstaller -eq 1 -and -not $_.SystemComponent -and
        $_.PSChildName -match '^\{90[0-9A-F]{6}(?:-[0-9A-F]{4}){3}-0000000FF1CE\}$'
    } | Select-Object -First 1
    if ($products.Count -eq 0 -and -not $officeMsi) {
        Write-Host 'Настольные версии Office для удаления не найдены.'
        return
    }

    Write-Host 'Удаление настольного Office через Microsoft Get Help...'
    $archive = Join-Path $WorkDirectory 'get-help.zip'
    $toolDirectory = Join-Path $WorkDirectory 'get-help'
    Invoke-WebRequest -Uri 'https://aka.ms/SaRA_EnterpriseVersionFiles' -OutFile $archive -UseBasicParsing -TimeoutSec 120
    Expand-Archive -LiteralPath $archive -DestinationPath $toolDirectory
    $getHelp = Get-ChildItem -LiteralPath $toolDirectory -Filter 'GetHelpCmd.exe' -File -Recurse | Select-Object -First 1
    if (-not $getHelp) {
        throw 'В архиве Microsoft не найден GetHelpCmd.exe.'
    }

    Invoke-MicrosoftTool -Path $getHelp.FullName -Arguments @('-S', 'OfficeScrubScenario', '-AcceptEula', '-OfficeVersion', 'All')
    Write-Host 'Настольный Office удалён. Перезагрузите компьютер перед установкой LTSC.'
}

function Remove-StoreOffice {
    $packageNames = @('Microsoft.Office.Desktop', 'Microsoft.MicrosoftOfficeHub')
    $provisionedPackages = Get-AppxProvisionedPackage -Online | Where-Object { $_.DisplayName -in $packageNames }
    foreach ($package in $provisionedPackages) {
        Write-Host "Удаление предустановленного пакета $($package.DisplayName)..."
        Remove-AppxProvisionedPackage -Online -PackageName $package.PackageName | Out-Null
    }

    # Сначала удаляем сборки пакетов. Одиночные пакеты проверяем после них.
    foreach ($packageType in 'Bundle', 'Main') {
        foreach ($name in $packageNames) {
            $packages = Get-AppxPackage -AllUsers -Name $name -PackageTypeFilter $packageType | Where-Object {
                $_.PackageUserInformation.InstallState -contains 'Installed'
            }
            foreach ($package in $packages) {
                Write-Host "Удаление $($package.Name) для всех пользователей..."
                Remove-AppxPackage -AllUsers -Package $package.PackageFullName
            }
        }
    }
}

$tempRoot = (Resolve-Path -LiteralPath ([IO.Path]::GetTempPath())).ProviderPath.TrimEnd('\')
$workDirectory = Join-Path $tempRoot ('office-ltsc-' + [guid]::NewGuid())
$destination = Join-Path $env:USERPROFILE 'Downloads\Office-LTSC-2024-Standard'

try {
    $principal = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Запустите установщик от имени администратора.'
    }

    New-Item -ItemType Directory -Path $workDirectory | Out-Null
    Save-OfficeDistribution -WorkDirectory $workDirectory -Destination $destination

    $officeProcesses = @('winword', 'excel', 'powerpnt', 'outlook', 'onenote', 'msaccess', 'mspub', 'visio', 'winproj')
    if (Get-Process -Name $officeProcesses -ErrorAction SilentlyContinue) {
        throw 'Сохраните документы, закройте открытые приложения Office и повторите запуск.'
    }
    Remove-StoreOffice
    Remove-DesktopOffice -WorkDirectory $workDirectory
} catch {
    Write-Host "[ОШИБКА] Office: $($_.Exception.Message)"
    exit 1
} finally {
    $tempDirectory = Get-Item -LiteralPath $workDirectory -ErrorAction SilentlyContinue
    if ($tempDirectory -and $tempDirectory.Parent.FullName -eq $tempRoot -and
        -not ($tempDirectory.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        Remove-Item -LiteralPath $tempDirectory.FullName -Recurse -Force -ErrorAction SilentlyContinue
    }
}
exit 0
