# Changelog

## 1.0.0 — 2026-12-05

Первый релиз.

### Добавлено
- Скрипт `TargetFolderPath.ps1`: восстановление значка OneDrive в области
  навигации Проводника.
- Запись пути `UserFolder` из реестра аккаунта в `InitPropertyBag` CLSID OneDrive.
- Удаление `TargetKnownFolder` (отключается ключом `-KeepTargetKnownFolder`).
- Закрепление элемента в дереве навигации.
- Безусловный перезапуск `explorer.exe` для применения изменений.
- Журналирование через `Start-Transcript` в `C:\scripts\task_log.txt`.
- Поддержка запуска из Планировщика задач (ключи `-NoProfile -ExecutionPolicy Bypass -File`).
