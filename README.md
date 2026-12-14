# Star Conflict: heal numbers

Green floating numbers over allies when **you** heal them, like the damage numbers over enemies.
A small client-side mod made for the **Star Conflict Europe (Unofficial Server)** community.

> **The main repository is now [SC Mod Manager](https://github.com/TheMakaf/sc-mod-manager).** It installs these heal numbers too
> (same changes, installs made with this script are recognised) and adds other client mods, such as the space scanner ring colours.

![Green heal numbers over an ally](preview.png)

- Website: https://star-conflict-eu-server.mak17.workers.dev
- Discord: https://discord.gg/83YkbJbwxx
- Telegram: https://t.me/star_conflict_europe
- Contact: scservereurope@gmail.com

[Русский ниже](#русский)

## What it does

- Your heals on allies show as green `+N` over the ally (ticks within 0.5 s are summed into one number).
- Heals you **receive** still show in the incoming states panel, exactly as before.
- Client only: nothing changes on the server, other players see no difference, the game plays as usual without the mod.
- Heals on non-player targets (turrets, drones) are not shown.

## Compatibility

- Client: the final Steam build **1.99.0.167303** (64-bit `win64\game.exe`, SHA-256 `3B017338E334EC1F3F4C21F53BA7E34A444D8B5B528299781650BAB54B3FD938`).
  The game shows the build at the top of its log: `Build: StarConflict 1.99.0.167303`.
  Any other `game.exe` is left untouched: the script stops with "Unknown game.exe version".
- Server: any. The server already sends every heal to the client; nothing is needed on the server side.
- Works with the plain Steam start and with the community launcher (the launcher does not touch these files).

## Install

1. Close the game.
2. Download this repository (**Code → Download ZIP**) and unpack it anywhere.
3. Run `install.bat`. It finds the game in your Steam libraries. If it cannot, run it from PowerShell with the path:
   `powershell -ExecutionPolicy Bypass -File heal-numbers.ps1 -GamePath "D:\Games\star conflict"`
4. Start the game as usual (Steam or the community launcher).

After Steam **Verify integrity of game files** the original game.exe comes back: run `install.bat` again.

## Remove

Close the game and run `uninstall.bat`. It restores the original `game.exe` and removes the added Lua blocks.
Steam **Verify integrity of game files** also restores everything.

## What exactly it changes

`heal-numbers.ps1` is plain text: read it before running it.

- `win64\game.exe` (only the known version, SHA-256 `3B017338…3FD938`; anything else is left untouched).
  The original is kept as `win64\game.exe.orig`. Three places in the heal handler:
  1. the Lua hook is also called when the **healer** is you (stock: only when the target is you);
  2. its third argument is the heal target instead of the healer's player index;
  3. the hook name `OnPlayerGotHeal` becomes `OnPlayerHealEvt`, so the stock UI code never gets the new arguments.
  The result is checked against SHA-256 `E6E6CB8F…D6B021` before anything is written.
- `data\ui\scripts\public\uipublic.lua`, `data\ui\scripts\windows\hudwnd.lua`, `data\ui\scripts\windows\hudobjectsmarkswnd.lua`:
  one block each between `-- SC heal numbers mod begin` / `end` markers.

The patched `game.exe` is no longer signed by Gaijin (any change to a signed file breaks the signature).
Some antivirus programs may ask about it on the first start. If yours removes it, run `uninstall.bat` or verify the game files in Steam.

## Terms

Free and non-commercial. Gaijin allows running the server files, modifying the game and playing on unofficial servers,
on the condition that there is no monetization and the server is labelled "Unofficial Server".
Not affiliated with Gaijin Entertainment or Targem Games. Use at your own risk. MIT licence for the scripts in this repository.

---

## Русский

Зелёные всплывающие цифры над союзниками, когда **вы** их лечите, как цифры урона над врагами.
Небольшой клиентский мод сообщества **Star Conflict Europe (Unofficial Server)**.

> **Основной репозиторий теперь [SC Mod Manager](https://github.com/TheMakaf/sc-mod-manager).** Он ставит и эти цифры отхила
> (те же изменения, установка этим скриптом распознаётся) и другие клиентские моды, например цвета кольца пространственного сканера.

- Сайт: https://star-conflict-eu-server.mak17.workers.dev
- Discord: https://discord.gg/83YkbJbwxx
- Telegram: https://t.me/star_conflict_europe
- Почта: scservereurope@gmail.com

### Что делает

- Ваш отхил союзников виден зелёным `+N` над союзником (тики за 0,5 с складываются в одно число).
- Полученный **вами** хил, как и раньше, показывается во входящих эффектах.
- Только клиент: на сервере ничего не меняется, другие игроки разницы не видят, без мода игра работает как обычно.
- Хил по целям, которые не игроки (турели, дроны), не показывается.

### Совместимость

- Клиент: финальная сборка Steam **1.99.0.167303** (64-битный `win64\game.exe`, SHA-256 `3B017338E334EC1F3F4C21F53BA7E34A444D8B5B528299781650BAB54B3FD938`).
  Сборка видна в начале лога игры: `Build: StarConflict 1.99.0.167303`.
  Любой другой `game.exe` скрипт не трогает и останавливается с сообщением "Unknown game.exe version".
- Сервер: любой. Сервер и так присылает клиенту все хилы, на стороне сервера ничего не нужно.
- Работает и при обычном запуске через Steam, и через лаунчер сообщества (лаунчер эти файлы не трогает).

### Установка

1. Закройте игру.
2. Скачайте репозиторий (**Code → Download ZIP**) и распакуйте куда угодно.
3. Запустите `install.bat`. Он сам найдёт игру в библиотеках Steam. Если не нашёл, запустите из PowerShell с путём:
   `powershell -ExecutionPolicy Bypass -File heal-numbers.ps1 -GamePath "D:\Games\star conflict"`
4. Запускайте игру как обычно (через Steam или лаунчер сообщества).

После **Проверки целостности файлов** в Steam вернётся оригинальный game.exe: запустите `install.bat` ещё раз.

### Удаление

Закройте игру и запустите `uninstall.bat`. Он вернёт оригинальный `game.exe` и уберёт добавленные блоки Lua.
**Проверка целостности файлов** в Steam тоже всё вернёт.

### Что именно меняется

`heal-numbers.ps1` обычный текст, его можно прочитать перед запуском.

- `win64\game.exe` (только известная версия, SHA-256 `3B017338…3FD938`; любую другую скрипт не трогает).
  Оригинал сохраняется как `win64\game.exe.orig`. Три места в обработчике хила:
  1. Lua-обработчик вызывается и когда **хилер** вы (в оригинале только когда цель вы);
  2. третий аргумент: цель хила вместо номера хилера;
  3. имя обработчика `OnPlayerGotHeal` меняется на `OnPlayerHealEvt`, чтобы стоковый код интерфейса не получал новые аргументы.
  Результат сверяется с SHA-256 `E6E6CB8F…D6B021` до записи.
- `data\ui\scripts\public\uipublic.lua`, `data\ui\scripts\windows\hudwnd.lua`, `data\ui\scripts\windows\hudobjectsmarkswnd.lua`:
  по одному блоку между метками `-- SC heal numbers mod begin` / `end`.

Изменённый `game.exe` больше не подписан Gaijin (любое изменение подписанного файла снимает подпись).
Некоторые антивирусы могут спросить о нём при первом запуске. Если ваш его удалит, запустите `uninstall.bat` или проверьте файлы игры в Steam.

### Условия

Бесплатно и некоммерчески. Gaijin разрешает запускать серверные файлы, модифицировать игру и играть на неофициальных серверах
при условии: никакой монетизации и пометка «Unofficial Server».
Не связан с Gaijin Entertainment и Targem Games. Используйте на свой риск. Скрипты в репозитории под лицензией MIT.
