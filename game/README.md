# Mudi Dokan Simulator — v0.1 (testing build)

Bangladesh er parar mudi dokan chalanor 3D game. Engine: **Godot 4** (free, open-source).
Ei ekoi project theke pore **Windows .exe** ar **Android APK** duita-i banano jabe.

---

## 1. Game chalano (prothom bar)

1. **Godot 4.3 ba er notun version** download korun: https://godotengine.org/download
   (Windows e "Godot Engine - .NET" na, shadharon **"Godot Engine"** ta nin. Install lage na, zip khule `.exe` chalalei hoy.)
2. Ei `MudiDokan` folder ta apnar PC te kothao rakhun (jemon `D:\Games\MudiDokan`).
3. Godot open korun → **Import** → `MudiDokan` folder er `project.godot` file select korun → **Import & Edit**.
4. Upore dane **▶ (Play)** button ba **F5** chapun. Game chalu!

> Godot jodi bole "project ta purono version er, convert korben?" — **Convert/OK** din, kono shomossha nai.

## 2. PC te install kora game (.exe) banano

1. Godot e: **Editor → Manage Export Templates → Download and Install** (ekbar e lagbe, ~1 GB).
2. **Project → Export → Add... → Windows Desktop**.
3. **Export Project** chapun → nam din `MudiDokan.exe` → save.
4. Oi `.exe` (sathe `.pck` file thakle seta-o) jekono PC te double-click kore khela jabe. Godot lagbe na.

## 3. Control

| Key | Kaj |
|---|---|
| W A S D / Arrow | Hata (Arrow ←/→ diye ghora) |
| Mouse | Dekha |
| Shift | Joldi hata |
| E / Left click | Shelf theke ekta jinish nin, carton tolun, customer er hisab korun |
| R / Right click | Haater ekta jinish shelf e ferot rakhun |
| Q | Haat khali (sob ferot) / carton namiye rakhun |
| Tab | Mobile: Paikari order, Dam thik kora, Dokaner naam, Hisab |
| V | Bahire theke dokan (signboard) dekhun |
| Esc | Menu / Save |

## 4. Kivabe khelben

1. Customer rastar theke ese counter er samne dariye **order bole** (mathar upore lekha + dane list).
2. Apni shelf / bosta theke jinish **E** chepe haate nin.
3. Customer er dike takiye **E** → hisab window. Customer taka dey (Tk 500, Tk 1000...) — apni **note click kore thik ferot din**.
   - Kom ferot dile customer dhore felbe. Beshi dile taka lose.
   - "Sohoj mode" on thakle koto ferot dite hobe dekhay. Mobile → Dokan tab theke off korle nije hisab korte hobe.
4. Mal shesh hole **Tab → Paikari Order** → carton order. Delivery samne nambe → carton tule **sathik shelf e E**.
5. **Dam thik korun** tab e nijer bikri dam din. Bazar dam er 15% er beshi hole customer "eto dam?!" bole nite na-o pare. Kom dame bikri korle **sunam** bare → beshi customer ashe.
6. Rat 10 ta e dokan bondho → diner hisab, dokan bhara + current bill kata hoy, **auto save**.
7. XP bariye **Level up** → notun item unlock (shurute 22 ta, Level 6 e sob 50 ta).

**Dokaner naam**: shuru te title screen e, ba pore **Tab → Dokan** tab theke bodlan. Signboard e dekhabe.

## 5. File gulo (pore nije update korte)

| File | Ki ache |
|---|---|
| `scripts/data.gd` | **50 ta product**: naam, unit, bazar dam, carton e koto ta, rong. Dam bodlate ekhane edit korun. |
| `scripts/main.gd` | Dokan banano, shelf, delivery, hisab, din, save, sob UI |
| `scripts/customer.gd` | Customer der chehara, hata, opekkha |
| `scripts/player.gd` | Apnar (dokandar) movement |

Save file thake: `%APPDATA%\Godot\app_userdata\Mudi Dokan Simulator\mudi_dokan_save.json`

## 6. Porer update er idea (roadmap)

- **Bangla lekha** (font add korle: `.ttf` jemon Hind Siliguri / Noto Sans Bengali → Project Settings → GUI → Theme → Custom Font)
- Real 3D model (Blender / free asset) diye shelf, bosta, manush
- **Baki khata**: chena customer baki ney, pore shodh kore (na-o kore!)
- Fridge (cold drinks, ice cream), dokan boro kora, helper (kormochari) rakha
- Dari-palla te ojon kore chal-dal deya mini-game
- Shobder effect: rastar rickshaw er ghonti, customer er kotha
- Mobile version: touch control + Android export (Godot e Project → Export → Android)
- Online: leaderboard / cloud save (pore)
