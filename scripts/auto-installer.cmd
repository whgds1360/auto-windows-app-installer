@echo off
chcp 65001 >nul
setlocal
:: Автоматическая установка и настройка программ для Windows
set "install_status=0"
net session >nul 2>&1
if errorlevel 1 (
    echo [ОШИБКА] Запустите установщик от имени администратора.
    endlocal & exit /b 1
)
where winget >nul 2>&1
if errorlevel 1 (
    echo [ОШИБКА] WinGet не найден. Установите App Installer из Microsoft Store.
    endlocal & exit /b 1
)
echo [1/3] Проверка программ в источнике WinGet...
echo.
call "%~dp0features\test\test.cmd"
if errorlevel 1 echo Некоторые пакеты не найдены или источник WinGet недоступен.
:Choice
echo Установщик скачает Office LTSC 2024 Standard и удалит прежние версии Office, если они есть.
echo Очистка прежнего Office может затронуть Visio и Project. Сохраните документы и закройте Office.
set "choice="
set /p "choice=Продолжить установку? [yes/no] "
if /i "%choice%"=="yes" goto :Continue
if /i "%choice%"=="no" goto :Finish
echo Введите yes или no.
goto :Choice
:Continue
echo.
echo [2/3] Установка программ и подготовка Office...
call "%~dp0features\install\install.cmd"
if errorlevel 1 set "install_status=1"
echo.
echo [3/3] Настройка Git...
call "%~dp0features\config\git-backup.cmd"
if errorlevel 1 set "install_status=1"
echo.
if "%install_status%"=="0" (
    echo Установка и настройка завершены.
) else (
    echo Завершение с ошибками. Проверьте сообщения выше.
)
echo Для Docker Desktop может потребоваться перезагрузка Windows.
pause
:Finish
endlocal & exit /b %install_status%
