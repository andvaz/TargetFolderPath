# TargetFolderPath

![PowerShell Version](https://img.shields.io/badge/PowerShell-5.1%2B-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)
![Platform](https://img.shields.io/badge/platform-Windows-blue.svg)
![Language](https://img.shields.io/badge/language-PowerShell-purple.svg)

<div align="center">
    <img src="screenshot.png" alt="OneDrive in Explorer" width="400">
</div>

## Описание

Скрипт для автоматической настройки значка OneDrive в области навигации Проводника Windows. Решает проблему пропажи иконки и некорректного отображения пути к папке OneDrive.

## Особенности

* Автоматическое определение текущего пути к OneDrive
* Корректная запись настроек в реестр Windows
* Автоматический перезапуск Проводника
* Ведение лога операций
* Поддержка запуска из Планировщика задач

## Установка

1. Сохраните скрипт в каталог ```C:\\scripts```
2. Настройте права выполнения
3. Запустите скрипт через PowerShell

```powershell
powershell.exe -ExecutionPolicy Bypass -File "C:\\scripts\\TargetFolderPath.ps1"
