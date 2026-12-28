-- ReplicatedStorage.Shared.Updates (ModuleScript)
-- THE FILE FOR UPDATES. Change this one, publish, done: news, codes, seasons and the event of the week live here.
-- Nothing in it can break a save. The how-to in Indonesian: CARA_UPDATE.md
local rgb = Color3.fromRGB
local U = {}

-- 1. NEWS ---------------------------------------------------------------------------------------------------------
-- Raise Version with every update: every player then sees the News page once. Newest entry on top.
U.Version = "4.8"

-- THE GAME'S OWN SOUND FILE: upload GuardianRisingAudio.ogg at create.roblox.com with the account that owns the game and
-- write its asset id here (only the number). 0 = the game plays its mixes from Roblox's free library instead.
U.SoundFile = 98741079359483
-- the second one (GuardianRisingAudio2.ogg): Forgotten Salvation, his works and his voice
U.SoundFile2 = 77408451737265
-- the third one (GuardianRisingAudio3.ogg): the sounds of the buttons
U.SoundFile3 = 116257763989236

U.News = {
	{
		version = "4.8", title = "A PAINTED WORLD", c = rgb(255, 130, 120),
		notes = {
			"A new look for the whole game: painted menus and bright new icons",
			"One tidy screen on phone and PC. In a fight only what you need stays",
			"Warmer light, a painted plaza, grass and flowers on every island",
			"New sounds for every button",
			"Weak phones leave the grass out by themselves, so the game stays smooth",
		},
	},
	{
		version = "4.7", title = "MOON FESTIVAL", c = rgb(176, 160, 255),
		notes = {
			"Moon Festival: sign in on any 7 days until 9 January for 800 Moon Pearls and 10 Spirit Seals",
			"Daily quests change every day. Each one you claim fills the bar and opens a chest of Moon Pearls",
			"New players: sign in on 7 days and choose one of three guardians. If you play already, so can you",
			"Tap your Moon Pearls: every place where they are free, and how many are left today",
			"Moon Blessing brings 120 Moon Pearls a day now, and guardian contracts cost fewer Pearls",
			"Lower prices in the Store",
		},
	},
	{
		version = "4.6", title = "THE ROAD TO THE THRONE", c = rgb(110, 226, 255),
		notes = {
			"A short film shows what this road leads to: the Void Throne on the last island",
			"The Training Isle: ten quick lessons, from the first strike to your first jewel and your first upgrade. It pays Coins and Moon Pearls once",
			"Your guardian explains every quest now, and a light shows where to go. Tap the quest card to hear it again",
			"Found ore, a jewel or enough Dust? You are led to where it makes you stronger, and told what it adds",
			"What every item is for: tap the road, then Items",
			"The first eight quests pay. Did them long ago? You get it all at your next visit",
			"Your way to the Void Throne is always in sight under the World Boss bar. Tap it for the guide",
			"The film and the isle once more: Settings, How to play",
			"The game speaks Indonesian to everybody whose Roblox is set to it",
			"Fixed: the Forging Place no longer freezes when you open the Recipes",
		},
	},
	{
		version = "4.5", title = "FORGOTTEN SALVATION", c = rgb(255, 214, 130),
		notes = {
			"A new Origin guardian: Forgotten Salvation, who keeps every hour that was ever lost. A gift only",
			"Your first meeting is a film, and so is each of his five awakenings",
			"You change with him: five outfits, from a hooded traveller to a robe with a clock of stars behind it",
			"Your blade changes with every blow: sword, split blade, great scissors, spear",
			"The Spirit bar has two halves. The first is his ultimate, the whole bar is Time Over",
			"In Time Over his three skills and his ultimate become other ones, and two worlds collide",
			"A fourth skill from evolution 2. From evolution 3 a blow that would fell you never happened",
			"Walks, runs, blows and rests of his own, for him and for you",
		},
	},
	{
		version = "4.4", title = "THE FORGING PLACE", c = rgb(255, 176, 96),
		notes = {
			"The Forging Place: throw ores in the pot, melt, pour, hammer and quench. Your hand decides how good it gets",
			"45 ores, three for every realm. The further you travel, the better they are. Some mixes hide a recipe",
			"16 kinds of weapon and a crown to forge. Each is held, drawn and swung its own way. The same kind as your guardian's: a bond",
			"Status: see yourself, wear necklace, jade, ring, bracelet, earrings and belt, and train",
			"A quest for the whole month, for everybody, with a piece that exists only that month",
			"Better rewards: chests for a finished day and week, tough foes pay for their health, waves drop more",
			"Every foe and every lord weighed anew, realm by realm. The advised Chi on the signs is honest now",
			"Trade weapons, jewels, ores and potions with other players. Eight brews to drink whenever you like",
			"Pick the form your guardian wears: tap 1 to 5 in the Awaken window",
		},
	},
	{
		version = "4.3", title = "THE DROWNED MOON", c = rgb(110, 150, 255),
		notes = {
			"A new Origin guardian: Caldrith, the Drowned Moon, a knight who drags a sword longer than he is tall. A gift only",
			"Five evolutions, each with its own armor, blows, techniques, ultimate and scene",
			"Wrath (X): he loses his temper. A black aura over both of you, harder and faster blows, and he hunts by himself",
			"Your body moves like your guardian now: every one has its own walk, run, jump and landing",
			"Guardians look around, watch their foes and fidget. Foes keep their eyes on you",
			"Better with friends: +10% Chi for each Roblox friend on your server, up to +40%",
			"Invite somebody new: when they clear Island 1 you both get 5 Spirit Seals (Party window)",
		},
	},
	{
		version = "4.2", title = "FEET ON THE GROUND", c = rgb(255, 120, 60),
		notes = {
			"Effects stand on the ground now: rings, seals, cracks and warnings lie where you walk",
			"Blades sweep cleanly over the floor instead of breaking off in it",
			"A brighter world: spells no longer turn the day into night, and hits light up what is around them",
			"New fight sounds, made from real recordings: steel, fire, thunder, water and falling rock",
			"Every ultimate is heard in step with its scene, blow by blow, up to the last one",
		},
	},
	{
		version = "4.1", title = "A GIFT FOR YOU", c = rgb(255, 214, 90),
		notes = {
			"Update gift! Open Codes and type UPDATE4 for 15 free Spirit Seals",
			"That is one 10x draw and five single draws at the Wandering Spirits banner",
			"A new title scene greets you when you join",
			"Every blow, spell and ultimate now has the game's own sounds",
		},
	},
	{
		version = "4.0", title = "FORGED TOGETHER", c = rgb(255, 170, 70),
		notes = {
			"The Forging Place is open: every foe carries materials, every lord guards a core. Make 30 weapons and crowns, and improve them",
			"First limited recipes, Feast of First Snow: Frost Bells fall in every realm until January 17",
			"Parties of up to three: tap a player to invite them, clear islands together and lift each other up",
			"New money: Coins count in thousands again. Your purse was changed at the same worth, with materials on top",
			"Every realm under a sky of its own: volcanoes, auroras, a drowned city, a black sun. New gates, borders, buildings and arena floors",
			"A bigger lobby with a place for everything, and an old Wishing Tree full of lanterns",
			"Fighting moves flow from one blow into the next, with cleaner sounds",
		},
	},
	{
		version = "3.3", title = "THE LAST HALO", c = rgb(255, 60, 90),
		notes = {
			"Every ultimate now lands with impact frames: ink, silhouettes and a held breath",
			"Something walks behind the maker of this world. Five evolutions, five endings",
			"No banner holds it and no shop sells it: it can only be given. You will know it when the sky splits",
			"Effects near the camera stay sharp instead of fading away",
		},
	},
	{
		version = "3.2", title = "WHERE THE SKY SINKS", c = rgb(150, 190, 255),
		notes = {
			"A draw at the Spirit Gate is a journey now: over the sinking sea, down the storm, into the hall behind the glass",
			"Mythical and Divine guardians arrive in their own scene, and the glass does not survive it",
			"A new Spirit Gate page: every banner has its own sky",
			"Tap to skip as always: a top prize is still shown",
		},
	},
	{
		version = "3.1", title = "UNDER THE MOON", c = rgb(255, 170, 230),
		notes = {
			"Moon Pearls: earn them every day, in quests, realms and the Quiet Garden",
			"New code: SPIRIT40 for 40 free Spirit Seals",
			"Five new banners, and a falling star that shows your fortune by its color",
			"A new top guardian: the Eclipse Sovereign",
			"Every banner shows all its odds, its rules and your last draws",
			"The Pearl Shop: jewels, potions, Seals, garden charms and more",
			"Every technique, strike and ultimate is painted anew, frame by frame",
			"Blows hit harder, and every guardian has a sound of its own",
		},
	},
	{
		version = "3.0", title = "BEYOND THE GATE", c = rgb(196, 120, 255),
		notes = {
			"Ten new realms and 30 new islands, up to the Void Throne at island 45",
			"20 new foes and 10 new bosses, and lands that fight back",
			"The Spirit Gate: draw guardians, beasts and summons with Spirit Seals",
			"Limited guardians that change every two weeks",
			"6 new guardians, 3 beasts, 5 Gate summons and 2 new scrolls",
			"Every heavy blow now lands with new effects and far deeper sound",
			"The Quiet Garden: rest there to train by yourself and find Seals",
			"Realm Marks: every realm lord you defeat makes your Chi stronger for good",
			"Coins and guardians are rarer: every one is a road of its own",
		},
	},
	{
		version = "2.0", title = "THE LONG ROAD", c = rgb(255, 190, 70),
		notes = {
			"Guardian Trials: defeat a guardian before it follows you",
			"Bond: every guardian grows with you, fight by fight",
			"World Tiers: past the last island the road goes on, harder and richer",
			"Rank: a level that never resets",
			"Seasons with 50 steps of free rewards, and a new event every week",
			"Every boss has 3 or more phases and new attacks",
			"Jewels, elites, waves and perfect parries",
		},
	},
}

-- 2. CODES --------------------------------------------------------------------------------------------------------
-- One of: coins = n | relics = n | souls = n | dust = n | seals = n | pearls = n | potion = "chi"/"coins" with seconds = n. text is what the player reads.
-- off = true ends a code without deleting it.
U.Codes = {
	UPDATE4 = { seals = 15, text = "+15 Spirit Seals" },
	SPIRIT40 = { seals = 40, text = "+40 Spirit Seals" },
	MOONPEARL = { pearls = 300, text = "+300 Moon Pearls" },
	LONGROAD = { souls = 3, text = "+3 Souls" },
	BEYONDTHEGATE = { seals = 5, text = "+5 Spirit Seals" },
	VOIDTHRONE = { dust = 150, text = "+150 Dust" },
}

-- 3. SEASONS ------------------------------------------------------------------------------------------------------
-- They follow one another by themselves, `weeks` long each, counted from `start` (a Monday, UTC). After the last
-- name the list starts again, so the game never stands without a season. Rename or add as you like.
U.Season = {
	start = "2026-12-21", weeks = 8,
	names = {
		{ name = "Season of the Rising Spirit", c = rgb(150, 110, 255) },
		{ name = "Season of Burning Lanterns", c = rgb(255, 140, 70) },
		{ name = "Season of the Silver Tide", c = rgb(96, 196, 255) },
		{ name = "Season of a Thousand Petals", c = rgb(255, 130, 180) },
		{ name = "Season of the Sleeping Dragon", c = rgb(96, 220, 150) },
		{ name = "Season of the Black Sun", c = rgb(255, 90, 110) },
	},
}

-- 4. EVENTS -------------------------------------------------------------------------------------------------------
-- One a week, in turn, the same for everybody. force = "bond" keeps one on until you clear it again.
-- What an event may change (all optional): elites, lucky, loot, bond, points, coins, titan (x times), souls (extra chance
-- of a Soul from elites), trial (x Relics for a trial won), rest (the Quiet Garden finds Moon Pearls x times as fast).
U.force = nil
U.Events = {
	{ id = "hunt", name = "Blood Moon Hunt", text = "Elites appear twice as often and carry more Souls", c = rgb(255, 80, 100), icon = "claw", elites = 2, souls = 0.3 },
	{ id = "bond", name = "Festival of Bonds", text = "Guardians earn twice the Bond", c = rgb(255, 150, 200), icon = "star", bond = 2 },
	{ id = "parade", name = "Treasure Parade", text = "Treasure Spirits appear three times as often", c = rgb(255, 214, 84), icon = "rays", lucky = 3 },
	{ id = "colossi", name = "March of the Colossi", text = "World bosses pay twice the Relics", c = rgb(96, 230, 170), icon = "ring", titan = 2 },
	{ id = "forge", name = "Jewel Week", text = "Elites drop jewels 60% more often", c = rgb(255, 150, 80), icon = "shard", loot = 1.6 },
	{ id = "quiet", name = "Nights of Silence", text = "The Quiet Garden finds its Moon Pearls twice as fast", c = rgb(150, 130, 255), icon = "crescent", rest = 2 },
	{ id = "blades", name = "Week of Trials", text = "Trials and Echoes pay twice the Relics, islands 25% more Coins", c = rgb(120, 200, 255), icon = "slash", trial = 2, coins = 1.25 },
}
-- FESTIVALS: whoever signs in (the Daily window) gets the next gift, on as many days as there are gifts, in a row or not.
-- from, to: the first and the last day (UTC). For the next one add a line with a new id.
U.Festivals = {
	{ id = "moon27", name = "Moon Festival", c = rgb(176, 160, 255), from = "2026-12-27", to = "2027-01-09", gifts = {
		{ pearls = 100 }, { pearls = 50, seals = 2 }, { pearls = 100 }, { pearls = 50, seals = 3 }, { pearls = 120 }, { pearls = 130 }, { pearls = 250, seals = 5 },
	} },
}
-- 5. LIMITED RECIPES ----------------------------------------------------------------------------------------------
-- What can only be crafted on certain days. from, to: the first and the last day (UTC). material: falls from every foe on
-- those days. need: how many of it one costs. slot: "weapon" or "crown". side: strike, tech, ult, summon, crit, critdmg,
-- brk, health, coins, luck, spirit or guard. soul: one of the powers in Shared.Talismans (Souls), or leave it out.
-- look: whose picture and model it takes until it has its own ("frost"). What was made stays with the player for good.
U.Forge = {
	{
		id = "frost", name = "Feast of First Snow", c = rgb(170, 226, 255), from = "2026-12-24", to = "2027-01-17", material = "Frost Bell", look = "frost",
		items = {
			{ id = "w_frost", slot = "weapon", name = "Winterbell Blade", side = "ult", soul = "unsealed", need = 90 },
			{ id = "k_frost", slot = "crown", name = "Crown of First Snow", side = "luck", soul = "koi", need = 70 },
		},
	},
}

-- 6. STORE --------------------------------------------------------------------------------------------------------
-- The store finds developer products by their names (Shared.Gate, Products). These ids are the reserve, should that ever
-- fail. tools/products.py makes the products and writes them here.
U.Products = {
	starter = 3751244012, blessing = 3751244022, pearls500 = 3751244030, pearls1100 = 3751244038,
	pearls3000 = 3751244045, pearls6500 = 3751244059, pearls14000 = 3751244075, pearls30000 = 3751244086,
	seals1 = 3751244097, seals10 = 3751244116, seals55 = 3751244142, limited = 3751244161,
	sovereign = 3751244182, chi = 3751244196, coins = 3751244205, slot = 3751244215,
	rest = 3751244224, vip = 3751244234, chi1h = 3751244244, coins1h = 3751244255,
}

-- Season points count this many times on Saturday and Sunday (UTC).
U.Weekend = 2

return U
