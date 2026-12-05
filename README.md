# TargetFolderPath.ps1

Скрипт восстанавливает иконку OneDrive в области навигации Проводника Windows.
Он берёт актуальный путь к папке OneDrive из реестра и прописывает его в
InitPropertyBag системного CLSID OneDrive, после чего перезапускает Проводник.

## Что делает

1. Читает `UserFolder` из `HKCU:\Software\Microsoft\OneDrive\Accounts\Personal`.
2. Записывает путь в `HKCU:\SOFTWARE\Classes\CLSID\{018D5C66-...}\Instance\InitPropertyBag`
   как параметр `TargetFolderPath`.
3. Удаляет `TargetKnownFolder`, чтобы Проводник не перезадавал путь через FolderDescriptions
   (можно отменить ключом `-KeepTargetKnownFolder`).
4. Закрепляет элемент в дереве навигации (`System.IsPinnedToNameSpaceTree = 1`).
5. Перезапускает `explorer.exe`, чтобы изменения применились сразу.
6. Пишет журнал в `C:\scripts\task_log.txt` (Start-Transcript, режим Append).

## Запуск

Из консоли:

```powershell
.\TargetFolderPath.ps1
```

С перезапуском Проводника уже включён по умолчанию; остальные ключи:

```powershell
.\TargetFolderPath.ps1 -KeepTargetKnownFolder   # не удалять TargetKnownFolder
```

Из Планировщика задач (taskschd.msc):

- Программа: `C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe`
- Аргументы: `-NoProfile -ExecutionPolicy Bypass -File "C:\scripts\TargetFolderPath.ps1"`
- Рабочая папка: `C:\scripts`
- Настройка безопасности: **«Выполнять только для вошедшего пользователя»** —
  иначе скрипт запишет путь в реестр не той сессии и OneDrive не подхватит его.

## Диагностика

Журнал: `C:\scripts\task_log.txt`. В нём видно пользователя, путь из реестра и шаг,
на котором скрипт остановился. Если файл не появился — скрипт не запустился вовсе
(проверьте политику выполнения и настройки задачи).

Проверить подпись скрипта:

```powershell
Get-AuthenticodeSignature "C:\scripts\TargetFolderPath.ps1" | Format-List Status, SignerCertificate
```

## Кодировка

Файл сохранён в **UTF-8 с BOM** — это обязательный формат для .ps1 с кириллицей,
если скрипт запускается в Windows PowerShell 5.1. Без BOM консоль прочитает файл
как ANSI, и русский текст (включая сообщения об ошибках) превратится в кракозябры.
Подробнее о перекодировке — в разделе «Кодировки» файла ENCODING.md.

## Известные ограничения

- Скрипт работает только с личным аккаунтом OneDrive (`Accounts\Personal`).
- После обновления самого OneDrive значения в реестре могут быть перезаписаны —
  скрипт можно запускать повторно или повесить на задачу Планировщика при входе в систему.
