# THAW Story Co-op

**[English](#english)** | **[Русский](#русский)**

> Early development: tested only with two windows on one PC. / Ранняя разработка: проверено только в двух окнах на одном ПК.

## English

Online co-op for two in the story of **Tony Hawk's American Wasteland** (PC), with or without **reTHAWed**. A follow-up to
[THUG2 Story Co-op](https://github.com/LeftGamer1/thug2-coop).

The host plays their own Story Mode, the friend joins and skates in the same world; a goal is won once both
players have done it.

### You need

- The game, version 1.01 (not included here), plain or with reTHAWed.
- Both players need the same setup: either both with reTHAWed or both without it.

> **reTHAWed version:** the mod was tested with reTHAWed **5.0.5.2**. It is not guaranteed to work with later versions.

The mod is developed against the game image shared in the thpsX Discord (the Discord of the THPS subreddit). According
to that image's readme, it is the full game with the 1.01 data files and a no-CD exe, last modified by %.gone. on
March 21, 2018.

### Playing

1. Put `dinput8.dll` and `coop.ini` next to the game's exe (both players).
2. The friend sets `host_address` in `coop.ini`. The host needs ports 5150 UDP and 5151 TCP open, or a VPN such as Radmin.
3. The host loads their story and presses **F10**. During a story scene, hosting starts when the scene ends.
4. The friend presses **F11** in the main menu.

Other options in `coop.ini`: `skip_intro=1` skips the intro movies, `windowed=1` runs plain THAW in a window,
`run_in_background` (on by default) keeps a windowed game running without the focus.

### Not there yet

Shared cutscenes and goal starts, changing levels together, teleport, spectating, chat, the friend's name, a key to leave
co-op, gamepads. **The friend should not save during co-op yet**: the host's progress may end up in their save.

### Building

`./build.sh` (Docker with a MinGW i686 image, Python 3) makes `out/dinput8.dll`. See [NOTES.md](NOTES.md) for how it works.

## Русский

Онлайн-кооператив на двоих в сюжете **Tony Hawk's American Wasteland** (PC), с **reTHAWed** или без него. Продолжение
[THUG2 Story Co-op](https://github.com/LeftGamer1/thug2-coop).

Хост проходит свою историю, друг подключается и катается в том же мире; задание засчитывается, когда его
выполнили оба.

### Что нужно

- Игра версии 1.01 (здесь её нет), чистая или с reTHAWed.
- У обоих игроков должно стоять одно и то же: либо у обоих reTHAWed, либо у обоих чистая игра.

> **Версия reTHAWed:** мод тестировался на reTHAWed **5.0.5.2**. Работа на следующих версиях не гарантируется.

Мод делается на образе игры из дискорда thpsX (дискорд сабреддита THPS). Судя по ридми из этого образа, это полная
версия с файлами 1.01 и no-CD exe, последнее изменение: %.gone., 21 марта 2018.

### Как играть

1. Положите `dinput8.dll` и `coop.ini` рядом с exe игры (у обоих).
2. Друг указывает `host_address` в `coop.ini`. У хоста должны быть открыты порты 5150 UDP и 5151 TCP, либо нужен VPN вроде Radmin.
3. Хост загружает свою историю и жмёт **F10**. Если идёт сюжетная сцена, хост откроется после неё.
4. Друг жмёт **F11** в главном меню.

Другие настройки `coop.ini`: `skip_intro=1` пропускает вступительные ролики, `windowed=1` запускает чистую THAW в окне,
`run_in_background` (включено) не даёт игре в окне вставать без фокуса.

### Чего пока нет

Общих катсцен и старта заданий, перехода между уровнями вдвоём, телепорта, наблюдения за другом, чата, имени друга, кнопки
выхода из коопа, геймпадов. **Другу пока лучше не сохраняться в коопе**: в его сейв может попасть прогресс хоста.

### Сборка

`./build.sh` (Docker с образом MinGW i686, Python 3) собирает `out/dinput8.dll`. Как всё устроено: [NOTES.md](NOTES.md).
