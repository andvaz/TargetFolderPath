# Кодировки: UTF-8 и ANSI в PowerShell-скриптах

## Почему это важно

Windows PowerShell 5.1 читает .ps1 без BOM как файл в системной ANSI-кодировке
(в русской Windows это Windows-1251). Если файл сохранён в UTF-8 без BOM, весь
русский текст внутри скрипта и его вывод превращаются в кракозябры.
PowerShell 7 читает UTF-8 без BOM корректно.

**Правило:** для .ps1 с кириллицей использовать UTF-8 **с BOM**. Все файлы
в этом репозитории уже сохранены с BOM.

## Как проверить кодировку файла

Первые байты файла выдают кодировку: `EF BB BF` — UTF-8 с BOM, всё остальное —
без BOM (или ANSI).

```powershell
$bytes = [System.IO.File]::ReadAllBytes("C:\scripts\TargetFolderPath.ps1")[0..2]
($bytes | ForEach-Object { $_.ToString("X2") }) -join " "
```

Быстрая проверка в Git Bash / UCRT64:

```bash
file TargetFolderPath.ps1
# ожидается: UTF-8 Unicode (with BOM) text, with CRLF line terminators
```

## Конвертация ANSI (Windows-1251) -> UTF-8 с BOM

Нужно, если файл был сохранён в ANSI (например, старым редактором), и кириллица
в консоли ломается:

```powershell
$text = [System.IO.File]::ReadAllText("C:\scripts\TargetFolderPath.ps1", [System.Text.Encoding]::GetEncoding(1251))
[System.IO.File]::WriteAllText("C:\scripts\TargetFolderPath.ps1", $text, (New-Object System.Text.UTF8Encoding $true))
```

`$true` в конструкторе — добавить BOM.

## Конвертация UTF-8 -> ANSI (Windows-1251)

Может понадобиться, если скрипт предназначен для старого окружения, где
оболочка гарантированно читает ANSI (редкий случай; для 5.1 лучше BOM):

```powershell
$text = [System.IO.File]::ReadAllText("C:\scripts\TargetFolderPath.ps1", [System.Text.Encoding]::UTF8)
[System.IO.File]::WriteAllText("C:\scripts\TargetFolderPath.ps1", $text, [System.Text.Encoding]::GetEncoding(1251))
```

Внимание: если в тексте есть символы, которых нет в Windows-1251 (ёлочки «»,
длинное тире —, знак рубля), они будут потеряны при такой конвертации.
Поэтому предпочтительнее всегда UTF-8 с BOM.

## Git и кодировки

В этом репозитории Git **не перекодирует файлы** — они хранятся байт в байт так,
как лежат на диске (UTF-8 с BOM, CRLF). Так работает `.gitattributes`:

```
*.ps1 text eol=CRLF
*.md  text eol=CRLF
```

Здесь `text` включает нормализацию переводов строк, а `eol=CRLF` заставляет Git
выписывать файлы на диск с CRLF. Само содержимое (включая BOM) Git не трогает.

### Почему НЕ `working-tree-encoding="UTF-8-BOM"`

В ранних версиях этого файла предлагалось:

```
*.ps1 text working-tree-encoding="UTF-8-BOM" eol=CRLF
```

Так делать **не нужно**: имя кодировки `UTF-8-BOM` отсутствует в списке iconv,
который использует Git. При первом же `git add` это приводит к ошибке:

```
fatal: failed to encode 'TargetFolderPath.ps1' from "UTF-8-BOM" to UTF-8
```

Git умеет перекодировать на лету только `UTF-16LE-BOM`; для UTF-8 с BOM готового
имени нет. Проще и надёжнее хранить файлы как есть (вариант выше): BOM остаётся
частью содержимого, PowerShell 5.1 читает файл корректно, а контроль кодировки
выполняется вручную командой `file` или проверкой первых байтов.

### Если ошибка "failed to encode ... UTF-8-BOM" уже возникла

1. Исправьте `.gitattributes` — уберите `working-tree-encoding`.
2. Повторите добавление: `git add` прерывался на ошибке, часть файлов могла
   не попасть в индекс.

```
git add TargetFolderPath.ps1 README.md DISCLAIMER.md CHANGELOG.md ENCODING.md .gitattributes .gitignore
git status
```

## Итог

- .ps1 и .md с кириллицей — всегда UTF-8 с BOM.
- Git хранит файлы без перекодировки; нормализованы только переводы строк (CRLF).
- ANSI (Windows-1251) использовать не стоит: потери символов при конвертации.
