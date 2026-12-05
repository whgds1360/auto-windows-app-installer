@echo off
setlocal
set "git_command="
where git >nul 2>&1
if not errorlevel 1 set "git_command=git"
if not defined git_command if exist "%ProgramFiles%\Git\cmd\git.exe" set "git_command=%ProgramFiles%\Git\cmd\git.exe"
if not defined git_command if exist "%ProgramFiles%\Git\bin\git.exe" set "git_command=%ProgramFiles%\Git\bin\git.exe"
if not defined git_command if exist "%LocalAppData%\Programs\Git\cmd\git.exe" set "git_command=%LocalAppData%\Programs\Git\cmd\git.exe"
if not defined git_command goto :GitNotFound
"%git_command%" config --global user.name >nul 2>&1
if errorlevel 1 goto :AskName
:NameReady
"%git_command%" config --global user.email >nul 2>&1
if errorlevel 1 goto :AskEmail
:EmailReady
"%git_command%" config --global core.quotepath false
if errorlevel 1 goto :ConfigFailed
echo Git настроен. Существующие имя и email сохранены.
endlocal & exit /b 0
:AskName
set /p "git_user_name=Введите имя для Git: "
if not defined git_user_name goto :MissingName
"%git_command%" config --global user.name "%git_user_name%"
if errorlevel 1 goto :ConfigFailed
goto :NameReady
:AskEmail
set /p "git_user_email=Введите email для Git: "
if not defined git_user_email goto :MissingEmail
"%git_command%" config --global user.email "%git_user_email%"
if errorlevel 1 goto :ConfigFailed
goto :EmailReady
:GitNotFound
echo [ОШИБКА] Git не найден в PATH или стандартных папках установки.
endlocal & exit /b 1
:MissingName
echo [ОШИБКА] Имя Git не указано.
endlocal & exit /b 1
:MissingEmail
echo [ОШИБКА] Email Git не указан.
endlocal & exit /b 1
:ConfigFailed
echo [ОШИБКА] Не удалось сохранить настройки Git.
endlocal & exit /b 1