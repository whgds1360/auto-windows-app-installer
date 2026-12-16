:: Назначение: Устанавливает великие богоподобные программы

set install_errors=0

call :InstallWinget "Zen-Team.Zen-Browser" "Zen Browser"
call :InstallWinget "Discord.Discord" "Discord"
call :InstallWinget "Git.Git" "Git"
call :InstallWinget "Valve.Steam" "Steam"
call :InstallWinget "Telegram.TelegramDesktop" "Telegram Desktop"
call :InstallWinget "Microsoft.VisualStudioCode" "Visual Studio Code"
call :InstallWinget "Microsoft.DotNet.SDK.10" ".NET SDK 10"
call :InstallWinget "Python.Python.3.12" "Python 3.12"
call :InstallWinget "Happ.Happ" "Happ"
call :InstallWinget "Docker.DockerDesktop" "Docker Desktop"
call :InstallWinget "JohannesMillan.superProductivity" "Super Productivity"
call :InstallWinget "7zip.7zip" "7-Zip"
call :InstallWinget "Guru3D.Afterburner" "Msi Afterburner"
call :InstallWinget "ZeroTier.ZeroTierOne" "ZeroTierOne"
call :InstallMicStore "XP8CLZL93F5Z4P" "Nvidia App"

:InstallWinget
winget install --id %1 -e --silent
if errorlevel 1 (
    echo Не удалось установить %2
    set /a install_errors+=1
)

:InstallMicStore
winget install --id %1 -e --source msstore --silent --accept-package-agreements --accept-source-agreements
if errorlevel 1 (
    echo Не удалось установить %2
    set /a install_errors+=1
)

goto :Exit

:Exit
if %install_errors% GTR 0 (
    exit /b 1
) else (
    exit /b 0
)