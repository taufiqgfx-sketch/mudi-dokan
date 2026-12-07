# Mudi Dokan Simulator — notes for Claude

- Godot 4.7.2 project lives in `game/`. Scripts in `game/scripts/` (main.gd, customer.gd, char_builder.gd, data.gd, player.gd).
- Players install with `MudiDokan Installer.bat`; `launcher.ps1` auto-updates from this repo's `main` on every launch.
  So **every push to main reaches the player automatically**. Push only code that loads without errors.
- `engine.txt` = Godot version the launcher downloads. Change it only with a matching tested version.
- Bilingual UI text is Banglish (Latin letters); the default font has no Bengali glyphs.
- Test bot: `godot --headless --fixed-fps 60 --path game --quit-after 70000 -- --autotest` (plays 2 days, prints [AUTOTEST] lines).
- Realistic characters: drop `game/characters/<id>.glb` (see game/characters/README.md).
