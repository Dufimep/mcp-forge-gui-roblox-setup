-- ReplicatedStorage.Shared.Icons (ModuleScript)
-- Image asset ids: HUD icons (ForgeGUI sheets), effect sprites and the panel pattern.
local function id(n)
	return "rbxassetid://" .. n
end

local Icons = {
	Guardians = id("98099108698337"), Awaken = id("134860360033568"), Summons = id("96739580234641"), Beasts = id("100743124392075"),
	Quests = id("108257685102361"), Titles = id("112282890420459"), Realms = id("74658447123959"), Rebirth = id("128403086477084"),
	Relic = id("115625938634772"), Settings = id("135392300449252"), Codes = id("82073790650095"), Daily = id("90014094856333"),
	Coin = id("90944639265104"), Chi = id("114930632282753"), Gifts = id("109933621089449"), Invite = id("113335893676249"),
	PotionPower = id("87302695326067"), PotionCoins = id("94635194883329"),
	M1 = id("94683967616500"), E = id("84942815915288"),
	UpCrit = id("73082775362413"), UpSpeed = id("84443354284950"), UpHealth = id("85532198764116"),
	Pearl = id("108218950033280"), Seal = id("101917023468504"),
	Star = id("98418834784925"), Lock = id("99894787385567"), Auto = id("130013518558954"),
	Scroll_bamboo = id("108257685102361"), Scroll_storm = id("108257685102361"), Scroll_celestial = id("108257685102361"), Scroll_abyss = id("108257685102361"), Scroll_void = id("108257685102361"),
	Techniques = id("130904644205302"), Eyes = id("135093610594900"),
	Pattern = id("133333458630704"),
	C = id("122108825990272"), Admin = id("139903984117474"), Ult = id("72407759587391"),
	-- emblems: { front sprite, back sprite } drawn on a coloured disc (UIKit.emblem)
	Tech = {
		gust_barrage = { "crescent", "streak" }, spiral_core = { "vortex" }, grand_spiral = { "vortex", "ring" }, gale_star = { "gleam", "disk" },
		ember_volley = { "flame", "burst" }, blaze_orb = { "flame", "glow" }, flame_dragon = { "claw", "flame" }, inferno_tide = { "flame", "beam" },
		thunder_palm = { "bolt", "claw" }, arc_chain = { "boltsheet", "ring" }, storm_mantle = { "bolt", "rays" }, heaven_bolt = { "boltsheet", "cloud" },
		bubble_prison = { "ring", "glow" }, tidal_serpent = { "vortex", "ripple" }, tsunami_wave = { "crescent", "cloud", rot = -90 },
		rising_spires = { "shard", "fissure" }, stone_bulwark = { "fissure", "ring" }, boulder_crash = { "shatter", "smoke" },
		eclipse_flame = { "flame", "disk" }, moon_illusion = { "crescent", "glow" }, void_rift = { "disk", "vortex" }, heaven_repulsion = { "rays", "ring" },
		gravity_star = { "star", "disk" }, black_orbs = { "glow", "disk" },
		mirror_clones = { "speed", "star" }, hundred_palm = { "claw", "burst" }, crimson_overdrive = { "flame", "rays" }, zen_mode = { "leaf", "ring" }, log_swap = { "leaf", "smoke" },
		vk_step = { "speed", "slash" }, vk_halo = { "rays", "ring" }, vk_thorns = { "claw", "burst" }, vk_thread = { "streak", "vortex" }, vk_sun = { "glow", "rays" }, vk_wing = { "leaf", "speed" },
		vk_lance = { "beam", "burst" }, vk_siphon = { "vortex", "petal" }, vk_mark = { "slash", "seal" }, vk_dawn = { "crescent", "rays" }, vk_six = { "gleam", "seal" }, vk_blacksun = { "disk", "glow" },
		cd_thrust = { "speed", "slash" }, cd_undertow = { "fissure", "slash" }, cd_mire = { "ripple", "smoke" }, cd_falling = { "crescent", "shatter" }, cd_wave = { "vortex", "ripple" }, cd_kneel = { "burst", "smoke" },
		cd_moonwake = { "crescent", "slash" }, cd_moon = { "disk", "ripple" }, cd_relent = { "claw", "shatter" }, cd_horizon = { "slash", "disk" }, cd_seven = { "shard", "seal" }, cd_hollow = { "vortex", "disk" },
	},
	UltArt = {
		monk = { "burst", "claw" }, jade = { "vortex", "leaf" }, tide = { "ripple", "vortex" }, ember = { "crescent", "flame" }, frost = { "snow", "slash" },
		bloom = { "petal", "rays" }, storm = { "boltsheet", "ring" }, tengu = { "vortex", "crescent" }, colossus = { "fissure", "shard" }, solar = { "rays", "glow" },
		lunar = { "crescent", "ripple" }, celestial = { "gleam", "beam" }, asura = { "claw", "slash" }, kirin = { "streak", "star" },
		reaper = { "crescent", "flame" }, fan = { "vortex", "leaf" }, prism = { "shatter", "gleam" }, crimson = { "petal", "slash" }, wyrm = { "snow", "claw" }, chrono = { "seal", "star" }, eclipse = { "rays", "disk" },
		varekh1 = { "gleam", "smoke" }, varekh2 = { "claw", "rays" }, varekh3 = { "glow", "flame" }, varekh4 = { "shard", "seal" }, varekh5 = { "rays", "star" },
		caldrith1 = { "slash", "smoke" }, caldrith2 = { "fissure", "vortex" }, caldrith3 = { "crescent", "ripple" }, caldrith4 = { "disk", "crescent" }, caldrith5 = { "shatter", "vortex" },
	},
	BeastArt = { M1 = { "claw" }, E = { "ripple", "ring" }, Q = { "glow", "disk" } },
	Vfx = {
		glow = id("114316221622564"), ring = id("97946783623720"), slash = id("127736343600170"), star = id("72715664592713"),
		burst = id("89207632284592"), streak = id("136522646299164"), smoke = id("73899120481582"), shard = id("118169088660052"),
		bolt = id("138795382870831"), leaf = id("131235390257627"), flame = id("135351230727316"), crack = id("120149349804740"),
		-- ultimates
		seal = id("130904644205302"), vortex = id("88064216741376"), disk = id("135093610594900"), crescent = id("116305458516587"),
		claw = id("110318293058835"), petal = id("88581976082338"), shatter = id("106308027539160"), rays = id("120378111668088"),
		ripple = id("101742897017768"), snow = id("107964357138905"), boltsheet = id("126391389714862"), speed = id("122877578354398"),
		brush = id("129883921371421"), cloud = id("116198870536044"), gleam = id("105999360630305"), beam = id("127923173696312"), fissure = id("109654738442221"),
	},
	-- Films, painted for this game (tools/forge/films.py): sixteen drawings on one sheet, 4 x 4. loop = drawings a second for one
	-- that goes round; own = it grows by itself; quick = seconds its first five drawings take, however long it stays;
	-- hd = the same sixteen drawings twice as large, on four sheets of four (Roblox makes anything above 1024 smaller again)
	Film = {
		boom = { id = id("92253881232155"), hd = { id("135097501230471"), id("83728724371226"), id("71911074303473"), id("78153664884974") }, own = true },
		dust = { id = id("119228225689441"), hd = { id("115222572842064"), id("92705161901365"), id("114556904724550"), id("108338042716549") }, own = true },
		flame = { id = id("103148914200849"), hd = { id("139117154634904"), id("77651860554042"), id("121088855047185"), id("136129339715124") } },
		smoke = { id = id("88692189687194") },
		pillar = { id = id("132565429340416"), hd = { id("97720526413603"), id("105529080925311"), id("119580124474260"), id("113189508800410") }, loop = 20 },
		strike = { id = id("72314064157553"), hd = { id("104989106724555"), id("100986108210848"), id("77488977129645"), id("91257202605379") } },
		tornado = { id = id("100508374600662"), loop = 20 },
		claw = { id = id("72776355829328"), hd = { id("113162682336489"), id("71411526856165"), id("88754694152613"), id("100099389910504") } },
		eclipse = { id = id("127615884820145"), loop = 12 },
		petals = { id = id("134454257755937"), hd = { id("125583183113579"), id("97978466984506"), id("96185361643350"), id("111518002223458") }, own = true },
		fissure = { id = id("114413895373613"), hd = { id("94124781599510"), id("78645638994779"), id("111801681823750"), id("129959205384580") }, own = true, quick = 0.3 },
		slash = { id = id("76569268406351"), hd = { id("111562962766900"), id("72112587607111"), id("109385137216878"), id("113311451390414") } },
		crescent = { id = id("120787398179433"), hd = { id("75935762594135"), id("81908445611893"), id("83384985467800"), id("103242742148999") } },
		cut = { id = id("118674993566221") },
		arcs = { id = id("77828377928933"), own = true },
		splash = { id = id("91408345695869"), hd = { id("137065797215328"), id("94851521525901"), id("126712382459698"), id("101840736966942") } },
		vortex = { id = id("139816576125495"), hd = { id("99942684371721"), id("91558272622732"), id("84471618327499"), id("127825402704918") }, loop = 22 },
		implode = { id = id("128422892443732"), own = true },
		star = { id = id("135549904749457"), hd = { id("112003999745829"), id("80430042311257"), id("134723817720178"), id("80351287349200") }, own = true },
		crystal = { id = id("117167567732856"), hd = { id("140594443293572"), id("100270032460883"), id("108072922995070"), id("73375937542136") }, own = true },
		aura = { id = id("128242173684966"), loop = 16 },
		wave = { id = id("139144963148750"), loop = 14 },
		stream = { id = id("108553477498676"), loop = 24 },
		bubble = { id = id("94827334814675"), loop = 12 },
		-- ink (tools/forge/ink.py): black that stays black, only its rim takes the tint
		inkburst = { id = id("71889815244058"), hd = { id("105931766460384"), id("99036195338891"), id("117188359847775"), id("124656147642757") }, own = true },
		talons = { id = id("81212778790389") },
		rend = { id = id("89604306787435") },
		ribbon = { id = id("133667959405920") },
		inkpillar = { id = id("113221890719274"), loop = 20 },
		blackhole = { id = id("75022621827205"), hd = { id("90383207768536"), id("118681515837908"), id("118990916986195"), id("101228016372356") }, loop = 14 },
	},
	Still = {
		sigil = id("100722715985100"),
		clock = id("123752293293859"),
		crownseal = id("94540679476056"),
		shock = id("96698722656660"),
		sky_moon = id("82228155891349"),
		sky_gold = id("105210021888312"),
		dome = id("71511870838270"),
		star5 = id("75531152141902"),
		thornring = id("128377395143652"),
		starcrack = id("136816714965339"),
		eyes = id("124684943723695"),
	},
	-- Impact frames: only shapes, painted black or white by Client/Impact (tools/forge/ink.py)
	Impact = {
		lines = id("88896888610668"),
		ring = id("100982320677226"),
		crown = id("128776666661558"),
		slash = id("72173720727477"),
		crack = id("136794955850592"),
		rain = id("76806937982922"),
	},
	-- The draw at the Spirit Gate: whirling clouds, the far shore, the great window, glass (tools/forge/clouds, scenes, plates)
	Wish = {
		ring_a = id("101802030266926"),
		ring_b = id("106471406259945"),
		ring_c = id("108156812888336"),
		tunnel = id("81650828305078"),
		isles = id("135605698650641"),
		rose = id("128621987495520"),
		shards = id("71422450166105"),
		wave = id("123760666515401"),
		dial = id("98453543177982"),
		prism = id("123877562888840"),
		crack = id("104452797531831"),
		curtain = id("103641183282819"),
	},
}

-- Two sheets of small pictures (tools/forge/mats.py): materials 8 x 8 cells of 128, forged gear 6 x 6 cells of 170.
-- Icons.Cell[name] = { image, Vector2 offset, Vector2 size }: UIKit.icon and UIKit.setIcon read it.
Icons.Sheets = { mats = id("108950167659563"), gears = id("126053334728356") }
Icons.Cell = {}
local function sheet(image, across, size, names)
	for i, name in ipairs(names) do
		Icons.Cell[name] = { image, Vector2.new((i - 1) % across * size, (i - 1) // across * size), Vector2.new(size, size) }
	end
end
local mats, gears = {}, {}
for i = 1, 15 do
	mats[i], mats[i + 15] = "m" .. i, "c" .. i
	gears[i], gears[i + 15] = "w" .. i, "k" .. i
end
for _, n in ipairs({ "e_frost", "Soul", "Dust" }) do
	table.insert(mats, n)
end
for _, n in ipairs({ "w_frost", "k_frost" }) do
	table.insert(gears, n)
end
sheet(Icons.Sheets.mats, 8, 128, mats)
sheet(Icons.Sheets.gears, 6, 170, gears)

-- The floor of every arena, laid stone by stone (tools/forge/floors.py)
Icons.Floors = {
	bamboo = id("125487146994064"),
	ember = id("126910517038724"),
	storm = id("111377148293793"),
	moon = id("112941868147595"),
	celestial = id("83692621819642"),
	frost = id("127672617167357"),
	abyss = id("138234302460834"),
	dune = id("97326885716661"),
	fungal = id("122646269444487"),
	iron = id("102743574639840"),
	blood = id("100721039404396"),
	prism = id("133327346003644"),
	grave = id("83210417927113"),
	astral = id("124957511175641"),
	void = id("112004601460823"),
}
-- The painted sky of every realm: front, right, back, left, up, down (tools/forge/skies.py)
Icons.Skies = {
	hub = { id("109006743194670"), id("85980390392865"), id("72044538763433"), id("110363820296892"), id("75166864610877"), id("108437439097258") },
	bamboo = { id("115858506907628"), id("122095729862452"), id("117313737661155"), id("118085297681232"), id("74333861241479"), id("102728496656326") },
	ember = { id("99574981383487"), id("74757198653007"), id("126536083647225"), id("84312605152749"), id("127692115558177"), id("137958777679993") },
	storm = { id("132674443538124"), id("100825666367138"), id("92775653702911"), id("94130979328013"), id("124110010124263"), id("119517510794419") },
	moon = { id("101029966413436"), id("140665198896835"), id("93963330615765"), id("140080196607301"), id("104363206173413"), id("79082431592189") },
	celestial = { id("79402658105198"), id("109535272687765"), id("93818675697898"), id("115304405691446"), id("102205699792899"), id("132084557947734") },
	frost = { id("94932605654982"), id("80795494487674"), id("87263936176853"), id("83984215552088"), id("100429491334217"), id("85617890475113") },
	abyss = { id("75102998853708"), id("134092456101956"), id("91434871880038"), id("103064732320375"), id("124460767366266"), id("112204247276200") },
	dune = { id("112451361950229"), id("76122964456120"), id("140459368408506"), id("112054654579809"), id("113753142707362"), id("122380834151817") },
	fungal = { id("71885333696022"), id("80068965104591"), id("99056779512200"), id("87896090122455"), id("104123967334575"), id("108707584176149") },
	iron = { id("89837772778485"), id("91568245326219"), id("105834375032854"), id("116684297636797"), id("137886773478307"), id("87312647311045") },
	blood = { id("73077670882905"), id("131101673372116"), id("135164036615631"), id("121821693074647"), id("80566142470229"), id("139457274168301") },
	prism = { id("129304946047528"), id("121846960179523"), id("126884799382417"), id("89169143202201"), id("120833240629555"), id("86336214320402") },
	grave = { id("113921244512978"), id("103845615964226"), id("130568862547024"), id("82040885705953"), id("122909459540598"), id("96396315078660") },
	astral = { id("115436553916388"), id("109244793427362"), id("81115464119097"), id("121459106836857"), id("78331473629465"), id("118156589540278") },
	void = { id("119662228900086"), id("88542551331947"), id("111173433151669"), id("75249504235062"), id("97798150543906"), id("106254458934313") },
	titan = { id("84314269541745"), id("138121769724021"), id("112905190342090"), id("71752308754205"), id("86474825726772"), id("136974667167280") },
	duel = { id("83453036256486"), id("123865108163637"), id("110680152184243"), id("70901214201354"), id("70371854729394"), id("98981378792507") },
}

-- Pictures of things that had none: signs of the new windows, weapons by kind, every ore, vein and brew, every jewel of every
-- set (tools/forge/icons3d.py and items3d.py). Four sheets, 8 x 8 cells of 128. The sheets hold newer
-- pictures for the old signs as well (coins, pets, buttons): they are only used with NEW_SIGNS.
local NEW_SIGNS = false
Icons.Sheets.kit1, Icons.Sheets.kit2, Icons.Sheets.ores, Icons.Sheets.jewels = id("99550246116397"), id("122559609120711"), id("116720157469019"), id("118922026783436")
for key, names in pairs({
	kit1 = { "Guardians", "Awaken", "Summons", "Beasts", "Quests", "Titles", "Realms", "Rebirth", "Relic", "Settings", "Codes", "Daily", "Coin", "Chi", "Gifts", "Invite", "Star", "Lock", "Auto", "Scroll", "Techniques", "Eyes", "Admin", "Ult", "Pearl", "Seal", "Soul", "Dust", "Forge", "Bag", "Store", "Party", "Duel", "Season", "Status", "Trade", "Mail", "Book", "Medal", "Trophy", "Chest", "Clock", "Info", "Check", "Cancel", "Plus", "Upgrade", "Arrow", "Event", "Bell", "Heart", "Health", "Shield", "Guard", "Luck", "Crit", "Critdmg", "Strike", "Break", "Speed", "Spirit", "Damage", "Bond", "Summon" },
	kit2 = { "Weapon", "Crown", "Necklace", "Jade", "Ring", "Bracelet", "Earring", "Belt", "sword", "katana", "rapier", "dagger", "fan", "chakram", "greatsword", "spear", "glaive", "trident", "lance", "axe", "hammer", "scythe", "bow", "staff", "crown", "ore1", "ore2", "ore3", "ore4", "ore5", "ore6", "ore7", "ore8", "core", "mat", "flask1", "flask2", "flask3", "flask4", "Furnace", "Crucible", "Mould", "Anvil", "Hammer", "Quench", "Brew", "Earth", "Fire", "Storm", "Water", "Void", "Pure", "Wave", "Leaf", "Boss", "Elite", "Lucky", "Rank", "World", "Pin", "Portal", "Chart", "Vip", "Home" },
	ores = { "o1", "o2", "o3", "o4", "o5", "o6", "o7", "o8", "o9", "o10", "o11", "o12", "o13", "o14", "o15", "o16", "o17", "o18", "o19", "o20", "o21", "o22", "o23", "o24", "o25", "o26", "o27", "o28", "o29", "o30", "o31", "o32", "o33", "o34", "o35", "o36", "o37", "o38", "o39", "o40", "o41", "o42", "o43", "o44", "o45", "v1", "v2", "v3", "v4", "v5", "v6", "v7", "v8", "v9", "v10", "brew_chi", "brew_coins", "brew_might", "brew_ward", "brew_fortune", "brew_harvest", "brew_spirit", "brew_bond" },
	jewels = { "necklace_hermit", "jade_hermit", "ring_hermit", "bracelet_hermit", "earring_hermit", "belt_hermit", "necklace_ember", "jade_ember", "ring_ember", "bracelet_ember", "earring_ember", "belt_ember", "necklace_runner", "jade_runner", "ring_runner", "bracelet_runner", "earring_runner", "belt_runner", "necklace_keeper", "jade_keeper", "ring_keeper", "bracelet_keeper", "earring_keeper", "belt_keeper", "necklace_iron", "jade_iron", "ring_iron", "bracelet_iron", "earring_iron", "belt_iron", "necklace_tide", "jade_tide", "ring_tide", "bracelet_tide", "earring_tide", "belt_tide", "necklace_caravan", "jade_caravan", "ring_caravan", "bracelet_caravan", "earring_caravan", "belt_caravan", "necklace_pilgrim", "jade_pilgrim", "ring_pilgrim", "bracelet_pilgrim", "earring_pilgrim", "belt_pilgrim" },
}) do
	if not NEW_SIGNS then
		for i, name in ipairs(names) do
			if Icons[name] or Icons.Cell[name] then
				names[i] = "" -- it has its picture
			end
		end
	end
	sheet(Icons.Sheets[key], 8, 128, names)
end
Icons.Cell[""] = nil
-- other names for the same pictures
for name, like in pairs(not NEW_SIGNS and {} or { PotionPower = "brew_chi", PotionCoins = "brew_coins", M1 = "Strike", E = "Techniques", UpCrit = "Crit", UpSpeed = "Speed", UpHealth = "Health", C = "Shield" }) do
	Icons.Cell[name] = Icons.Cell[like]
end

-- Forgotten Salvation: the same technique in five forms has one picture
for id, art in pairs({ sv_break = { "clock", "slash" }, sv_rain = { "shard", "rays" }, sv_leap = { "fissure", "gleam" }, sv_second = { "vortex", "star" }, sv_reality = { "shatter", "slash" }, sv_over = { "glow", "flame" }, sv_ourselves = { "beam", "crescent" } }) do
	for form = 1, 5 do
		Icons.Tech[id .. form] = art
	end
end
for form = 1, 5 do
	Icons.UltArt["salvation" .. form] = { "disk", "vortex" }
end

return Icons
