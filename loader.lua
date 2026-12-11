--==============================================================================
-- ScorpioX Loader v2
-- local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/hubscorpionx-wq/ScorpionX-UI/main/loader.lua"))()
--==============================================================================

local BASE = "https://raw.githubusercontent.com/hubscorpionx-wq/ScorpionX-UI/main/src/"

local function Get(name)
	local success, result = pcall(function()
		return loadstring(game:HttpGet(BASE .. name .. ".lua"))()
	end)

	if not success then
		error("[ScorpioX] Errore nel caricamento del modulo: " .. tostring(name) .. "\n" .. tostring(result))
	end

	return result
end

-- 1. Tabella condivisa tra i moduli (va creata prima di caricarli)
local Modules = {}
getgenv().ScorpioXModules = Modules

Modules.Theme = Get("Theme")
Modules.Utils = Get("Utils")

-- 2. Componenti dell'interfaccia
Modules.Window = Get("Window")
Modules.Elements = Get("Elements")
Modules.Notifications = Get("Notifications")

-- 3. Inizializza la libreria
local Library = Get("init")(Modules.Window, Modules.Elements, Modules.Notifications)

return Library
