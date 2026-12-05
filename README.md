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

## Office LTSC 2024 Standard

Установщик скачивает русскую 64-битную версию с Microsoft Office CDN. Файлы дистрибутива, `setup.exe` и `configuration.xml` сохраняются в `%USERPROFILE%\Downloads\Office-LTSC-2024-Standard`. [Документация Office Deployment Tool](https://learn.microsoft.com/ru-ru/office/ltsc/2024/deploy)

После загрузки сценарий удаляет пакеты Office Desktop и Office Hub из Microsoft Store, а затем очищает найденные прежние настольные версии Office. Очистка может затронуть Visio и Project. Если уже установлен Office LTSC 2024 Standard, очистка настольного Office пропускается. [Документация Microsoft Get Help](https://learn.microsoft.com/en-us/troubleshoot/microsoft-365/admin/miscellaneous/get-help-office-uninstall)

После удаления перезагрузи компьютер. Для установки LTSC открой командную строку от имени администратора в папке дистрибутива и выполни `setup.exe /configure configuration.xml`. Для активации потребуется корпоративная лицензия Office LTSC 2024 Standard.

## Устанавливаются вручную

OpenServer Panel не включён в автоматический список. Скачать дистрибутив можно на [официальной странице OSPanel](https://ospanel.io/download/). Там же остаются NVIDIA App, Minibin и Windhawk.
