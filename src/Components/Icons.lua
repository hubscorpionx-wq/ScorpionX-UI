--==============================================================================
-- ScorpioX - Components/Icons
-- Logo Scorpion X e icone per le tab (bianche: vengono colorate con il tema).
-- Icone dal set open source Lucide (lucide.dev, licenza ISC).
--
-- Uso: Window:CreateTab("Home", "home")  oppure  Window:CreateTab("Combat", "swords")
-- Elenco nomi: vedi Icons.Map qui sotto (oppure print(Library.Icons.List())).
--==============================================================================

local Icons = {}

-- Immagini caricate su Roblox
-- Logo Scorpion Hub a strati:
--  * Base   -> nero, argento e riflessi (colori fissi), le parti verdi sono "vuote"
--  * Accent -> le parti verdi in scala di grigi, colorate con il colore Accent del tema
--  * Glow   -> alone dietro al logo, anche lui col colore del tema
Icons.LogoLayers = {
	Glow = "rbxassetid://96493317510702",
	Base = "rbxassetid://96343077260272",
	Accent = "rbxassetid://112646276286766",
}
Icons.Atlas = "rbxassetid://107148072241223"      -- tutte le icone in un'unica immagine 1024x1024
Icons.CellSize = Vector2.new(128, 128)

-- Posizione di ogni icona nell'atlante
Icons.Map = {
	["house"] = Vector2.new(0, 0),
	["zap"] = Vector2.new(128, 0),
	["sliders-horizontal"] = Vector2.new(256, 0),
	["list"] = Vector2.new(384, 0),
	["palette"] = Vector2.new(512, 0),
	["settings"] = Vector2.new(640, 0),
	["user"] = Vector2.new(768, 0),
	["users"] = Vector2.new(896, 0),
	["swords"] = Vector2.new(0, 128),
	["sword"] = Vector2.new(128, 128),
	["shield"] = Vector2.new(256, 128),
	["eye"] = Vector2.new(384, 128),
	["target"] = Vector2.new(512, 128),
	["crosshair"] = Vector2.new(640, 128),
	["map"] = Vector2.new(768, 128),
	["map-pin"] = Vector2.new(896, 128),
	["star"] = Vector2.new(0, 256),
	["info"] = Vector2.new(128, 256),
	["bell"] = Vector2.new(256, 256),
	["gamepad-2"] = Vector2.new(384, 256),
	["sparkles"] = Vector2.new(512, 256),
	["box"] = Vector2.new(640, 256),
	["package"] = Vector2.new(768, 256),
	["folder"] = Vector2.new(896, 256),
	["code"] = Vector2.new(0, 384),
	["music"] = Vector2.new(128, 384),
	["wrench"] = Vector2.new(256, 384),
	["flame"] = Vector2.new(384, 384),
	["trophy"] = Vector2.new(512, 384),
	["gem"] = Vector2.new(640, 384),
	["rocket"] = Vector2.new(768, 384),
	["skull"] = Vector2.new(896, 384),
	["ghost"] = Vector2.new(0, 512),
	["crown"] = Vector2.new(128, 512),
	["heart"] = Vector2.new(256, 512),
	["search"] = Vector2.new(384, 512),
	["key"] = Vector2.new(512, 512),
	["lock"] = Vector2.new(640, 512),
	["globe"] = Vector2.new(768, 512),
	["cpu"] = Vector2.new(896, 512),
	["layers"] = Vector2.new(0, 640),
	["compass"] = Vector2.new(128, 640),
	["bug"] = Vector2.new(256, 640),
	["coins"] = Vector2.new(384, 640),
	["shopping-cart"] = Vector2.new(512, 640),
	["gift"] = Vector2.new(640, 640),
	["chart-bar"] = Vector2.new(768, 640),
	["terminal"] = Vector2.new(896, 640),
	["message-circle"] = Vector2.new(0, 768),
	["zap-off"] = Vector2.new(128, 768),
	["sun"] = Vector2.new(256, 768),
	["moon"] = Vector2.new(384, 768),
	["cloud"] = Vector2.new(512, 768),
	["leaf"] = Vector2.new(640, 768),
	["fish"] = Vector2.new(768, 768),
	["car"] = Vector2.new(896, 768),
	["plane"] = Vector2.new(0, 896),
	["dumbbell"] = Vector2.new(128, 896),
	["axe"] = Vector2.new(256, 896),
	["pickaxe"] = Vector2.new(384, 896),
	["wand-sparkles"] = Vector2.new(512, 896),
	["hammer"] = Vector2.new(640, 896),
	["house-plus"] = Vector2.new(768, 896),
	["circle-help"] = Vector2.new(896, 896),
}

-- Nomi alternativi (anche in italiano)
Icons.Aliases = {
	["home"] = "house",
	["settings"] = "settings",
	["impostazioni"] = "settings",
	["main"] = "zap",
	["principale"] = "zap",
	["valori"] = "sliders-horizontal",
	["sliders"] = "sliders-horizontal",
	["liste"] = "list",
	["visuale"] = "palette",
	["visual"] = "palette",
	["player"] = "user",
	["giocatore"] = "user",
	["combat"] = "swords",
	["combattimento"] = "swords",
	["esp"] = "eye",
	["aim"] = "crosshair",
	["teleport"] = "map-pin",
	["misc"] = "box",
	["info"] = "info",
	["shop"] = "shopping-cart",
	["negozio"] = "shopping-cart",
	["farm"] = "pickaxe",
	["stats"] = "chart-bar",
	["discord"] = "message-circle",
	["credits"] = "heart",
	["crediti"] = "heart",
	["help"] = "circle-help",
	["aiuto"] = "circle-help",
	["script"] = "code",
	["scripts"] = "terminal",
	["game"] = "gamepad-2",
	["gioco"] = "gamepad-2",
	["world"] = "globe",
	["mondo"] = "globe",
}

-- Restituisce image, offset, size per un nome di icona (o nil se non esiste)
function Icons.Get(name)
	if type(name) ~= "string" then return nil end
	local key = string.lower(name)
	key = Icons.Aliases[key] or key
	local offset = Icons.Map[key]
	if not offset then return nil end
	return Icons.Atlas, offset, Icons.CellSize
end

-- Applica un'icona a un ImageLabel/ImageButton. Restituisce true se l'ha trovata.
function Icons.Apply(imageObject, name)
	local image, offset, size = Icons.Get(name)
	if not image then return false end
	imageObject.Image = image
	imageObject.ImageRectOffset = offset
	imageObject.ImageRectSize = size
	return true
end

function Icons.List()
	local names = {}
	for name in pairs(Icons.Map) do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

return Icons
