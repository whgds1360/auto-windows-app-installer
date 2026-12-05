@echo off
setlocal
set "install_errors=0"
where winget >nul 2>&1
if errorlevel 1 (
    echo [ОШИБКА] WinGet не найден.
    endlocal & exit /b 1
)
call :Install "Zen-Team.Zen-Browser" "Zen Browser"
call :Install "Discord.Discord" "Discord"
call :Install "Git.Git" "Git"
call :Install "Valve.Steam" "Steam"
call :Install "Telegram.TelegramDesktop" "Telegram Desktop"
call :Install "Microsoft.VisualStudioCode" "Visual Studio Code"
call :Install "Microsoft.DotNet.SDK.10" ".NET SDK 10"
call :Install "Python.Python.3.12" "Python 3.12"
call :Install "Happ.Happ" "Happ"
call :Install "Docker.DockerDesktop" "Docker Desktop"
call :Install "JohannesMillan.superProductivity" "Super Productivity"
call :Install "7zip.7zip" "7-Zip"

echo.
echo Подготовка Office LTSC 2024 Standard...
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0office-ltsc-2024.ps1"
if errorlevel 1 set /a install_errors+=1

if %install_errors% GTR 0 (
    endlocal & exit /b 1
)
endlocal & exit /b 0
:Install
echo Установка %~2...
winget install --id "%~1" --exact --source winget --silent --accept-package-agreements --accept-source-agreements
if errorlevel 1 (
    echo [ОШИБКА] Не удалось установить %~2.
    set /a install_errors+=1
)
exit /b 0
