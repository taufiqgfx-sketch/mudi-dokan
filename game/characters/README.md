# Realistic character boshanor niyom

Game ekhon nijer banano (procedural) character dekhay. Ei folder e kono character er
**`<id>.glb`** file rakhle game oi character er jaygay oi realistic model ta dekhabe.
Kono code bodlate hobe na.

## Dhap (prottek character er jonno)

1. **Model banan** — jekono ekta:
   - **Meshy** (meshy.ai) ba **Tripo** (tripo3d.ai): niche deya prompt ta copy kore "Text to 3D" e din.
     Valo face er jonno age AI diye ekta chobi baniye "Image to 3D" korle aro bhalo hoy.
   - **MPFB** (Blender er free plugin, MakeHuman): sobcheye realistic face/body, CC0 license (free commercial).
2. **Rig + animation**: Meshy/Tripo er nijer auto-rig, ba **Mixamo** (mixamo.com, free) e upload kore
   "Walking" ar "Idle" animation nin. Animation er naam e "walk" / "idle" thakle game nijei chalabe.
3. **GLB export** korun, nam din id onujayi, jemon `rahim_chacha.glb`, ei folder e rakhun.
4. Godot editor ekbar khulun (import hobe), tarpor khelun.

Model choto/boro dekhale `scripts/char_builder.gd` e oi character e `"glb_scale": 0.01` (Mixamo cm hole) dhoron er value din.
Game e: Title screen → **Character Gallery** theke shobaike kach theke dekha jay.

## 20 ta character er prompt (copy kore use korun)

Shob prompt er sheshe jog korun: *"full body, A-pose, realistic PBR textures, game-ready, low-medium poly, neutral expression"*

| id | Prompt |
|---|---|
| rahim_chacha | 62 year old Bangladeshi Muslim man, slim, brown South Asian skin, long white beard, white crochet prayer cap (tupi), white long panjabi kurta and white pajama, leather sandals, holding a green jute shopping bag |
| karim_bhai | 38 year old Bangladeshi man, brown skin, black short hair, thick black mustache, blue half-sleeve shirt, dark blue checked lungi (sarong), rubber sandals |
| jamal | 22 year old Bangladeshi university student, slim, light brown skin, short black hair, light stubble beard, red t-shirt, dark blue jeans, sneakers |
| shafiq_sir | 45 year old Bangladeshi school teacher, brown skin, neat short black hair, mustache, thin-frame glasses, white full-sleeve formal shirt, grey trousers, black shoes |
| mokbul_chacha | 58 year old Bangladeshi Muslim man, heavy build, dark brown skin, grey salt-and-pepper beard, white prayer cap, grey panjabi kurta, green checked lungi, holding a jute bazaar bag |
| hasan_mama | 42 year old Bangladeshi man, heavy build, brown skin, short black beard, green polo shirt, beige trousers, holding a brown shopping bag |
| rafiq_bhai | 35 year old Bangladeshi rickshaw puller, thin, dark brown skin, stubble, white sleeveless vest (sando genji), maroon checked lungi folded at knee, red and white checked gamcha towel on shoulder, barefoot or rubber sandals |
| salma_apa | 32 year old Bangladeshi Muslim woman, brown skin, navy blue hijab, magenta salwar kameez, cream salwar, holding a shopping bag |
| fatema_khala | 50 year old Bangladeshi Muslim woman, heavy build, brown skin, black burqa abaya with black hijab, face visible, holding a cloth bag |
| rina_bhabi | 30 year old Bangladeshi woman, brown skin, red cotton saree with golden border, end of saree (anchal) covering her head, hair in a bun, glass bangles |
| nasrin_apa | 27 year old Bangladeshi woman, slim, brown skin, long black braid, teal salwar kameez, yellow dupatta (orna) over shoulders |
| ayesha_nani | 72 year old Bangladeshi grandmother, slim and slightly bent, wrinkled brown skin, grey hair bun, round glasses, white cotton saree with green border covering head |
| parvin_khala | 46 year old Bangladeshi Muslim woman, heavy build, brown skin, maroon hijab, orange salwar kameez, brown salwar, holding a large bazaar bag |
| ruma | 19 year old Bangladeshi college girl, slim, light brown skin, long open black hair, pink salwar kameez, white dupatta |
| babu | 8 year old Bangladeshi schoolboy, brown skin, short black hair, white half-sleeve school shirt, navy blue shorts, red school backpack, sandals |
| tuhin | 11 year old Bangladeshi boy, brown skin, yellow t-shirt, blue shorts, red baseball cap, sneakers, playful |
| sohel | 14 year old Bangladeshi Muslim boy, slim, brown skin, light blue panjabi, white pajama, white prayer cap |
| mitu | 9 year old Bangladeshi girl, brown skin, two pigtails with white hair ties, pink frock dress, sandals |
| shila | 12 year old Bangladeshi schoolgirl, brown skin, long braid, blue school kameez uniform with white salwar and white cross belt |
| raisa | 6 year old Bangladeshi little girl, light brown skin, hair in a small bun, yellow frock dress with pink trim, sandals |
