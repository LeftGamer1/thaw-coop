# THAW Story Co-op

**[English](#english)** | **[Русский](#русский)**

💸 [Support the author / Отблагодарить автора](https://www.donationalerts.com/r/leftgamerr)

[![THAW Story Co-op: video / видео](https://img.youtube.com/vi/mPXWWk0cJ-0/maxresdefault.jpg)](https://www.youtube.com/watch?v=mPXWWk0cJ-0)

▶ [Watch on YouTube / Смотреть на YouTube](https://www.youtube.com/watch?v=mPXWWk0cJ-0)

<details>
<summary><b>Screenshots / Скриншоты</b> (host on the left, friend on the right / слева хост, справа друг)</summary>

**A new story: each player picks their own skater / Новая история: каждый выбирает своего скейтера**
![A new story: each player picks their own skater](docs/select.jpg)

**The same mission, each in their own scene / Одна миссия, у каждого своя сцена**
![The same mission, each in their own scene](docs/scene.jpg)

**The host is done and waits, the friend still has to do it / Хост выполнил и ждёт, другу ещё надо доделать**
![The host is done and waits, the friend still has to do it](docs/waiting.jpg)

**BMX**
![BMX](docs/bmx.jpg)

**Both in the same city / Оба в одном городе**
![Both in the same city](docs/together.jpg)

**After a level change: both in Beverly Hills / После смены уровня: оба в Беверли-Хиллз**
![After a level change: both in Beverly Hills](docs/level.jpg)

</details>

> Tested so far with two game windows on one PC, not yet between two PCs. / Пока проверено в двух окнах игры на одном
> ПК, между двумя ПК ещё нет.

---

## English

Online co-op for two in the story of **Tony Hawk's American Wasteland** (PC), with or without **reTHAWed**. A follow-up to
[THUG2 Story Co-op](https://github.com/LeftGamer1/thug2-coop).

The host plays their own Story Mode; the friend joins and skates in the same world.

### Features

- Start a new story together: **each player picks their own skater**. Or continue the host's story.
- The friend gets the host's story (won goals, world flags) on joining; the friend's own story and skater come back
  after co-op.
- Shared goals: a goal one player takes starts for both and is won once both have done it.
- Scenes play for both; a skip by either player skips them for both.
- Both change level together; the friend starts each level where the host is.
- With reTHAWed, its **Tony Hawk's Underground 2 story** works in co-op too: same chapter, goals and cutscenes for both.
- Your friend's name and distance over their skater, teleport to your friend, watch your friend, chat.
- BMX: either player can ride, and the other one sees it.
- Saving in co-op: the host saves as usual, the friend's save keeps the friend's own story.
- Optional skater collision (`player_collision`).
- Plain THAW: borderless window, any resolution, a wider (not stretched) view on wide screens, XInput gamepads.
  reTHAWed has its own screen settings and gamepad support, so the mod leaves those alone.

### You need

- The game, version 1.01 (not included here), plain or with reTHAWed.
- Both players need the same setup: either both with reTHAWed or both without it.

> **reTHAWed version:** the mod was tested with reTHAWed **5.0.5.2**. It is not guaranteed to work with later versions.

The mod is developed against the game image shared in the thpsX Discord (the Discord of the THPS subreddit). According
to that image's readme, it is the full game with the 1.01 data files and a no-CD exe, last modified by %.gone. on
March 21, 2018.

### Install

1. Download `thaw-coop.zip` from [Releases](https://github.com/LeftGamer1/thaw-coop/releases).
2. Unpack the archive into the game folder (the one with `THAW.exe`), replacing files.
3. In `coop.ini` set `name=` (both) and `host_address=` (the friend only).
4. The host's UDP 5150 and TCP 5151 must be reachable (Radmin VPN / ZeroTier / Porthole).

Details: [README_EN.txt](README_EN.txt) (settings, controls, limits, troubleshooting).

### Playing

**From the main menu:** the host presses **F10** (co-op is open), the friend presses **F11**, then the host starts a new
story or continues theirs. In a new story both watch the intro and both choose a skater.

**From a running story:** the host presses **F10** in the level, the friend presses **F11** in the main menu. During a
story scene, co-op starts when the scene ends.

| Key | Action |
|---|---|
| F10 | host: open co-op |
| F11 | friend: join |
| F12 | teleport to your friend |
| F7 | watch your friend (again: your own camera back) |
| T | chat |
| F9 twice | leave co-op |

The keys and the other settings are in `coop.ini`, with comments: `skip_intro`, the `[display]` section, `[gamepad]`,
`run_in_background`.

### Good to know

- World objects and traffic are each player's own: a thing one player breaks stays whole for the other.
- A goal done by one player and still waiting for the friend is dropped when the level changes: do it again there.
- Goals picked at random (cash, graffiti) may differ between the two players.
- If a story scene hangs on a line, skip it as usual.
- THUG2 story: both skate as their own Classic skater (reTHAWed does that), and each player watches or skips the big
  cutscenes on their own. Only a few chapters were tested, not the whole story.

### Help wanted

The mod is new, and most of its tests are automated. Play it and report anything odd in
[Issues](https://github.com/LeftGamer1/thaw-coop/issues), with `coop.log` from the game folder.

### Building

`./build.sh` (Docker with a MinGW i686 image, Python 3) makes `out/dinput8.dll`, `./pack.sh` makes
`out/thaw-coop.zip`. See [NOTES.md](NOTES.md) for how it works.

### License and credits

MIT, see [LICENSE](LICENSE). Tony Hawk's American Wasteland belongs to Activision, reTHAWed to its authors.
Made with [Claude Opus 5.6](https://www.anthropic.com/claude) in Claude Code, following the
[coop-anything](https://github.com/cranebeaker/coop-anything) playbook. The gamepad layout comes from
[PARTYMOD for THUG2](https://github.com/PARTYMANX/partymod-thug2) by PARTYMANX (MIT, see
[THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt)).

### Support

Like the mod? [Support the author](https://www.donationalerts.com/r/leftgamerr)

---

## Русский

Онлайн-кооператив на двоих в сюжете **Tony Hawk's American Wasteland** (PC), с **reTHAWed** или без него. Продолжение
[THUG2 Story Co-op](https://github.com/LeftGamer1/thug2-coop).

Хост проходит свою историю, друг подключается и катается в том же мире.

### Что умеет

- Новую историю можно начать вместе: **каждый игрок выбирает своего скейтера**. Или продолжить историю хоста.
- Друг при входе получает историю хоста (выполненные задания, флаги мира); после коопа его собственная история и
  скейтер возвращаются.
- Общие задания: взятое одним задание запускается у обоих и засчитывается, когда его выполнили оба.
- Сцены идут у обоих, пропуск у любого пропускает у обоих.
- Переход между уровнями вдвоём; друг появляется в уровне там же, где хост.
- С reTHAWed в коопе работает и его **сюжет Tony Hawk's Underground 2**: общие главы, задания и катсцены.
- Имя друга и расстояние до него, телепорт к другу, наблюдение за другом, чат.
- BMX: кататься может любой игрок, второй это видит.
- Сохранения в коопе: хост сохраняется как обычно, в сейв друга пишется его собственная история.
- Столкновения скейтеров по желанию (`player_collision`).
- Чистая THAW: окно без рамки, любое разрешение, на широком экране обзор шире (без растяжения), геймпады XInput.
  У reTHAWed свои настройки экрана и поддержка геймпадов, их мод не трогает.

### Что нужно

- Игра версии 1.01 (здесь её нет), чистая или с reTHAWed.
- У обоих игроков должно стоять одно и то же: либо у обоих reTHAWed, либо у обоих чистая игра.

> **Версия reTHAWed:** мод тестировался на reTHAWed **5.0.5.2**. Работа на следующих версиях не гарантируется.

Мод делается на образе игры из дискорда thpsX (дискорд сабреддита THPS). Судя по ридми из этого образа, это полная
версия с файлами 1.01 и no-CD exe, последнее изменение: %.gone., 21 марта 2018.

### Установка

1. Скачайте `thaw-coop.zip` из [Releases](https://github.com/LeftGamer1/thaw-coop/releases).
2. Распакуйте архив в папку игры (где лежит `THAW.exe`) с заменой.
3. В `coop.ini` впишите `name=` (оба) и `host_address=` (только друг).
4. У хоста должны быть доступны UDP 5150 и TCP 5151 (Radmin VPN / ZeroTier / Porthole).

Подробно — в [README_RU.txt](README_RU.txt): настройки, управление, ограничения, решение проблем.

### Как играть

**Из главного меню:** хост жмёт **F10** (кооператив открыт), друг жмёт **F11**, затем хост начинает новую историю или
продолжает свою. В новой истории оба смотрят вступление и оба выбирают скейтера.

**Из уже идущей истории:** хост жмёт **F10** в уровне, друг жмёт **F11** в главном меню. Если идёт сюжетная сцена,
кооператив начнётся после неё.

| Клавиша | Действие |
|---|---|
| F10 | хост: открыть кооператив |
| F11 | друг: подключиться |
| F12 | телепорт к другу |
| F7 | наблюдать за другом (ещё раз: вернуть свою камеру) |
| T | чат |
| F9 дважды | выйти из кооператива |

Клавиши и остальные настройки лежат в `coop.ini` с комментариями: `skip_intro`, раздел `[display]`, `[gamepad]`,
`run_in_background`.

### Полезно знать

- Предметы мира и трафик у каждого свои: сломанное одним у второго остаётся целым.
- Задание, которое один уже выполнил, а второй ещё нет, при смене уровня сбрасывается: его надо сделать заново.
- Случайные задания (деньги, граффити) у игроков могут не совпадать.
- Если сюжетная сцена застряла на реплике, пропустите её как обычно.
- Сюжет THUG2: оба катаются за своего «классического» скейтера (так устроено в reTHAWed), большие катсцены каждый
  смотрит или пропускает сам. Проверены только отдельные главы, не весь сюжет.

### Нужна помощь

Мод новый, и проверен он в основном автотестами. Играйте и пишите обо всём странном в
[Issues](https://github.com/LeftGamer1/thaw-coop/issues), приложив `coop.log` из папки игры.

### Сборка

`./build.sh` (Docker с образом MinGW i686, Python 3) собирает `out/dinput8.dll`, `./pack.sh` —
`out/thaw-coop.zip`. Как всё устроено: [NOTES.md](NOTES.md).

### Лицензия и благодарности

MIT, см. [LICENSE](LICENSE). Tony Hawk's American Wasteland принадлежит Activision, reTHAWed — его авторам. Сделано с
[Claude Opus 5.6](https://www.anthropic.com/claude) в Claude Code по плейбуку
[coop-anything](https://github.com/cranebeaker/coop-anything). Раскладка геймпада взята из
[PARTYMOD for THUG2](https://github.com/PARTYMANX/partymod-thug2) от PARTYMANX (MIT, см.
[THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt)).

### Поддержка

Понравился мод? [Отблагодарить автора](https://www.donationalerts.com/r/leftgamerr)
