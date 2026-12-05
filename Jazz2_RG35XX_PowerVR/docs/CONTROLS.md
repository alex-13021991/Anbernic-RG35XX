# Управление / Controls

| Button | Action |
|---|---|
| D-pad | Move |
| A | Jump / menu confirm |
| B | Fire / menu back |
| X | Run |
| Y | Change weapon |
| START, SELECT | Pause/menu |
| R2 | Additional fire binding |
| L2 | Additional run binding |
| MENU | Graceful SDL_QUIT, save and exit |
| Volume +/- | SDL2 hardware volume |

Controls remain remappable. Occupied assignments among Fire/Jump/Run/Change Weapon swap.
Protected and unrelated assignments retain upstream conflict handling.
The RG35XX GUID mapping excludes volume buttons from game input.
Rumble uses upstream SDL_JoystickRumble; no direct motor access.
