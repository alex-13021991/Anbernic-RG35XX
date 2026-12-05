# Jazz² Resurrection — RG35XX PowerVR 2.1.8

Нативный GPU-порт для **оригинальной Anbernic RG35XX (2022)** под **GarlicOS Enhanced 1.4.9-0.4**.
Движок **Jazz² Resurrection 3.9.0**, commit `84c0623da820b29bd95c897bb1978251c6af02ae`.
Версия порта **2.1.8** — внутренняя нумерация проекта, независимая от upstream.
SDL2 PowerVR **0.1.0**, штатный OpenGL ES 2.0 / GLSL ES 1.00 renderer.

[Установочный ZIP](releases/Jazz2_RG35XX_PowerVR-2.1.8.zip) · [SHA256](releases/SHA256SUMS) · [Сборка](docs/BUILD.md) · [Проверки](docs/TESTING.md)

## Установка

1. Установите требуемую прошивку с `/usr/sbin/powervr-run` и SDL2 PowerVR runtime prerequisites.
2. Распакуйте ZIP в корень DATA-раздела карты памяти.
3. Добавьте свои оригинальные файлы Jazz Jackrabbit 2 в `Roms/PORTS/Jazz Jackrabbit 2 PowerVR/Source/`:
   `Anims.j2a` (или `AnimsSw.j2a` для shareware), уровни `.j2l`, тайлсеты `.j2t`, эпизоды `.j2e`, музыку `.j2b/.it/.s3m` и видеоролики `.j2v`, если они есть в вашей версии.
   Сохраняйте оригинальные имена. Встроенный конвертер актуального движка подготовит Cache при первом запуске.
   Приложенная владельцем Content от CPU-порта 1.1.2 проверена: 34 конвертированных уровня не читаются актуальным движком (The body is truncated), ещё 8 не распознаны как текущий нативный формат. Нужны оригинальные данные до конвертации; старую Content не копировать.
4. Запустите **Jazz Jackrabbit 2 PowerVR** из PORTS.

Проприетарные игровые ресурсы в публичный ZIP не входят. Старый CPU-порт и его сохранения не перезаписываются.
Сохранения новой версии: `Saves/Jazz2.config`; параметр FPS: `Saves/Jazz2.config.powervr`.
Журналы: `Logs/launch.log`, `Logs/game.log`. Настройки SDL2 и PowerVR приватные для игры.

## Управление и настройки

Крестовина — движение; A — прыжок; B — огонь; X — бег; Y — оружие.
В меню A подтверждает, B возвращает назад. START / SELECT — пауза/меню.
MENU — штатный выход с сохранением. Громкость и вибрация обслуживаются SDL2.
[Полная таблица и переназначение](docs/CONTROLS.md).

Физический экран всегда **640×480**. Внутренние режимы: **304×228, 320×240, 384×288, 480×360, 640×480**.
По умолчанию **320×240**. Масштабирование и эффекты — штатные GPU-проходы движка.
Изменение применяется через меню и сохраняется upstream-механизмом.

Лимиты: **30, 35, 40, 45, 50, 55, 60 FPS**, по умолчанию **60**.
На пресете 60 используется только аппаратный OWL VSync: фактическая частота LCD около **60.5 Гц**.
На меньших значениях VSync отключается, работает единственный штатный ограничитель движка; возможно появление разрывов изображения.
Скорость игровой логики и звук не изменяются специально для лимита FPS.

Русский выбирается только при первом запуске, затем сохраняется выбор пользователя. Все языки upstream остаются доступны.
Дополнен 211 перевод игрового интерфейса и новая настройка FPS. Большой новый редактор уровней upstream содержит непереведённые строки;
это известное ограничение локализации, редактор не отключён.

## Сборка и статус

[Инструкция сборки](docs/BUILD.md), [происхождение исходников](UPSTREAM.md), [зависимости](docs/DEPENDENCIES.md), [оборудование](docs/HARDWARE.md).
[SDL2 PowerVR](https://github.com/alex-13021991/RG35XX-Development/tree/main/GarlicOS-Enhanced-PowerVR-SDL2).

**Аппаратная проверка этой версии владельцем ещё не проведена.** 60 FPS — цель, не подтверждённый результат.
Нельзя считать проверенными запуск на приставке, графику, шрифты, раскладку, звук и взаимодействие с OWL VSync до испытания устройства.
По прямому указанию владельца проект опубликован до аппаратных испытаний. Статус сборки — ожидает проверки на устройстве. [Чек-лист испытаний](docs/TESTING.md).

GPL-3.0; оригинальные уведомления и лицензии зависимостей сохранены. См. [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

---

## English

Native GPU port for the **original RG35XX (2022)**, **GarlicOS Enhanced 1.4.9-0.4**.
Port **2.1.8**, upstream engine **3.9.0**, pinned commit above; SDL2 PowerVR **0.1.0**.
Uses the original GLES2 renderer, OpenAL/ALSA audio and hardware PowerVR presentation.
Not intended for RG35XX Plus, H or 2024 models.

[Download ZIP](releases/Jazz2_RG35XX_PowerVR-2.1.8.zip). Extract to the DATA partition root.
Add your legally owned JJ2 data to `Roms/PORTS/Jazz Jackrabbit 2 PowerVR/Source/`:
`Anims.j2a` / `AnimsSw.j2a`, `.j2l`, `.j2t`, `.j2e`, music and cinematics from your edition.
The current engine includes its resource converter. Proprietary game data is excluded from the public release.
The owner-supplied CPU 1.1.2 Content is incompatible: 34 converted levels fail the current reader, and 8 are not in its native format. Use original, unconverted game data; do not copy that old Content tree.
Launch **Jazz Jackrabbit 2 PowerVR** in PORTS. The previous CPU port is installed separately.

D-pad: move; A: jump/confirm; B: fire/back; X: run; Y: weapon; START/SELECT: pause/menu;
MENU: graceful exit; volume: SDL2 hardware control. Bindings can be changed, including swaps of occupied main-action bindings.

Internal resolutions: 304×228, **320×240 default**, 384×288, 480×360, 640×480; physical display remains 640×480.
FPS presets: 30/35/40/45/50/55/**60 default**. The 60 preset uses OWL VSync only, approximately 60.5 Hz;
lower presets use the engine limiter with VSync off and may tear. Settings persist.
Russian is selected on first run only; later language choices are respected. All upstream languages remain available.
211 missing game-interface translations were added; the new upstream level editor is still partly untranslated.

Build with the existing ARM hard-float Buildroot SDK using [BUILD.md](docs/BUILD.md).
Original sources, sequential patches, dependency sources/checksums and scripts are included.
Private libraries use `$ORIGIN/lib`; the launcher sets `LD_LIBRARY_PATH` after entering `powervr-run` for transitive dependencies.
No system SDK or libraries are modified.

**This build has not been tested on real hardware.** Startup, image quality, audio, controls, text layout, VSync and performance
require owner validation. Stable 60 FPS is a target, not a measured result. Published at the owner’s explicit request before hardware testing; device validation remains pending.
GPL-3.0; see the included licenses and third-party notices.
