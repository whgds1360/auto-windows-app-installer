:: Назначение: Проверяет доступность программ в репозитории

set not_found=0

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
call :Check "Guru3D.Afterburner" "Msi Afterburner"
call :Check "ZeroTier.ZeroTierOne" "ZeroTierOne"
call :Check "XP8CLZL93F5Z4P" "Nvidia App"

echo Напоминаю Minibin, Windhawk и OpenServer качаешь сам!
echo.

goto :Exit

:Check
winget search --id %1 >nul 2>&1
if "%errorlevel%"=="0" (
    echo ["0_~"] %2 - Есть в репо
) else (
    set /a not_found+=1
    echo [X] %2 - Не найдено
)

:Exit
if %not_found% GTR 0 (
    echo Не нашлось %not_found% программ
    exit /b 1
)
exit /b 0
