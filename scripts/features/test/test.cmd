@echo off
setlocal
set "not_found=0"
where winget >nul 2>&1
if errorlevel 1 (
    echo [ОШИБКА] WinGet не найден.
    endlocal & exit /b 1
)
call :Check "Zen-Team.Zen-Browser" "Zen Browser"
call :Check "Discord.Discord" "Discord"
call :Check "Git.Git" "Git"
call :Check "Valve.Steam" "Steam"
call :Check "Telegram.TelegramDesktop" "Telegram Desktop"
call :Check "Microsoft.VisualStudioCode" "Visual Studio Code"
call :Check "Microsoft.DotNet.SDK.10" ".NET SDK 10"
call :Check "Python.Python.3.12" "Python 3.12"
call :Check "Happ.Happ" "Happ"
call :Check "Docker.DockerDesktop" "Docker Desktop"
call :Check "JohannesMillan.superProductivity" "Super Productivity"
call :Check "7zip.7zip" "7-Zip"
echo.
echo OpenServer Panel устанавливается вручную: https://ospanel.io/download/
echo NVIDIA App, Minibin и Windhawk также устанавливаются вручную.
if %not_found% GTR 0 (
    endlocal & exit /b 1
)
endlocal & exit /b 0
:Check
winget search --id "%~1" --exact --source winget --accept-source-agreements >nul 2>&1
if errorlevel 1 (
    echo [❌] %~2 - не найдено в источнике WinGet
    set /a not_found+=1
) else (
    echo [✅] %~2 - найдено в источнике WinGet
)
exit /b 0