-- Black Hole Cache: a contained singularity that holds every resource and never runs dry. Needs PowerGrid
-- (its network) - or Spacebuild, which PowerGrid uses when it is installed.
BlackHoleCache = BlackHoleCache or {}
BlackHoleCache.Version = "1.0.2"
BlackHoleCache.Links = {
	GitHub = "https://github.com/moonrise420/blackhole-cache",
	Workshop = "https://steamcommunity.com/sharedfiles/filedetails/?id=3840678750",
}

-- the name in the player's language
local NAMES = {
	en = "Black Hole Energy", de = "Schwarzes-Loch-Energie", fr = "Énergie de trou noir", ["es-es"] = "Energía de agujero negro",
	nl = "Zwarte-gat-energie", ru = "Энергия чёрной дыры", cs = "Energie černé díry", et = "Musta augu energia",
	hr = "Energija crne rupe", hu = "Fekete lyuk energia", ["sv-se"] = "Svart håls-energi", tr = "Kara Delik Enerjisi",
}
-- the "needs PowerGrid" warning in the player's language
local NEED = {
	en = "[Black Hole Cache] needs the addon PowerGrid (Steam Workshop). Please subscribe to it and restart.",
	de = "[Black Hole Cache] braucht das Addon PowerGrid (Steam Workshop). Bitte abonniere es und starte neu.",
	fr = "[Black Hole Cache] a besoin de l'addon PowerGrid (Steam Workshop). Abonne-toi et redémarre.",
	["es-es"] = "[Black Hole Cache] necesita el addon PowerGrid (Steam Workshop). Suscríbete y reinicia.",
	nl = "[Black Hole Cache] heeft de addon PowerGrid nodig (Steam Workshop). Abonneer je erop en start opnieuw.",
	ru = "[Black Hole Cache] нужен аддон PowerGrid (Steam Workshop). Подпишись на него и перезапусти игру.",
	cs = "[Black Hole Cache] potřebuje addon PowerGrid (Steam Workshop). Přihlas se k jeho odběru a restartuj hru.",
	et = "[Black Hole Cache] vajab lisa PowerGrid (Steam Workshop). Telli see ja käivita mäng uuesti.",
	hr = "[Black Hole Cache] treba dodatak PowerGrid (Steam Workshop). Pretplati se na njega i ponovno pokreni igru.",
	hu = "[Black Hole Cache] működéséhez kell a PowerGrid addon (Steam Workshop). Iratkozz fel rá, és indítsd újra a játékot.",
	["sv-se"] = "[Black Hole Cache] behöver tillägget PowerGrid (Steam Workshop). Prenumerera på det och starta om.",
	tr = "[Black Hole Cache] için PowerGrid eklentisi gerekli (Steam Workshop). Lütfen abone ol ve oyunu yeniden başlat.",
}
-- a text from one of the tables above in the player's language
local function pick(t)
	if SERVER then return t.en end
	-- the language chosen for our addons (sg_language, as PowerGrid's texts), else GMod's own
	local sg = GetConVar("sg_language")
	local cv = (sg and sg:GetString() ~= "") and sg or GetConVar("gmod_language")
	local code = string.lower(cv and cv:GetString() or "en")
	local base = code:match("^(%a+)") or ""
	return t[code] or t[base] or t[base .. "-" .. base] or t.en
end
function BlackHoleCache.Name() return pick(NAMES) end

-- (gallery shoot: the panel said "Schwarzes-Loch-Energie" with the addons set to English): the name is worked out
-- when the entity file loads, before Ascension Gates makes sg_language; set it again once everything is loaded and
-- whenever the language changes (panel, spawn menu and parts tool read ENT.PrintName)
if CLIENT then
	local function rename()
		local st = scripted_ents.GetStored("agp_blackhole_cache")
		if st and st.t then st.t.PrintName = BlackHoleCache.Name() end
	end
	hook.Add("InitPostEntity", "BlackHoleCache.Name", rename)
	cvars.AddChangeCallback("sg_language", function() timer.Simple(0, rename) end, "BlackHoleCache.Name")
	cvars.AddChangeCallback("gmod_language", function() timer.Simple(0, rename) end, "BlackHoleCache.Name")
end

-- in PowerGrid's spawn tab and parts tool, with the generators (PowerGrid may load after this file)
hook.Add("Initialize", "BlackHoleCache.Spawn", function()
	if PowerGrid and PowerGrid.AddSpawn then PowerGrid.AddSpawn("agp_blackhole_cache", "generators", 190) end
end)

-- without PowerGrid it cannot work: say so once, instead of errors
hook.Add("InitPostEntity", "BlackHoleCache.Check", function()
	if PowerGrid then return end
	MsgN(NEED.en)
	if CLIENT then timer.Simple(8, function() chat.AddText(Color(255, 170, 60), pick(NEED)) end) end
end)
