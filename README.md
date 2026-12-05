# Автоустановка программ для Windows

Запусти `scripts/auto-installer.cmd` от имени администратора. Нужен WinGet из пакета App Installer.

## Устанавливаются автоматически

- Zen Browser
- Discord
- Git
- Steam
- Telegram Desktop
- Visual Studio Code
- Microsoft .NET SDK 10
- Python 3.12
- Happ
- Docker Desktop

Установщик проверяет точные идентификаторы в источнике WinGet, запускает установку в тихом режиме и возвращает ошибку, если какой-либо этап завершился неудачно. Для Docker Desktop после установки может понадобиться перезагрузка Windows.