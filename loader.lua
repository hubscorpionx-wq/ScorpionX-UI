--==============================================================================
-- ScorpioX Loader v3
-- local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/hubscorpionx-wq/ScorpionX-UI/main/loader.lua"))()
--
-- Struttura:
--   src/Core        -> Theme, Utils
--   src/Components  -> Icons (logo + icone tab), Icon, Notifications, Watermark
--   src/Elements    -> Base + un file per ogni elemento
--   src/Window      -> Tab, Window + Intro, Dialog, Config, Settings
--   src/init.lua    -> Library
--==============================================================================

local BASE = "https://raw.githubusercontent.com/hubscorpionx-wq/ScorpionX-UI/main/src/"

local function Get(path)
	local success, result = pcall(function()
		local source = game:HttpGet(BASE .. path .. ".lua")
		local chunk, compileError = loadstring(source, "=ScorpioX/" .. path)
		if not chunk then
			error(compileError, 0)
		end
		return chunk()
	end)

	if not success then
		error("[ScorpioX] Errore nel modulo " .. path .. ": " .. tostring(result), 0)
	end

	return result
end

-- Scarica più moduli in parallelo (molto più veloce)
local function GetMany(folder, names)
	local results, errors = {}, {}
	local remaining = #names

	for _, name in ipairs(names) do
		task.spawn(function()
			local ok, result = pcall(Get, folder .. "/" .. name)
			if ok then
				results[name] = result
			else
				errors[name] = result
			end
			remaining = remaining - 1
		end)
	end

	while remaining > 0 do
		task.wait()
	end

	for _, err in pairs(errors) do
		error(err, 0)
	end

	return results
end

-- Tabella condivisa tra i moduli (va creata prima di caricarli)
local Modules = {}
getgenv().ScorpioXModules = Modules

-- 1. Core
Modules.Theme = Get("Core/Theme")
Modules.Utils = Get("Core/Utils")

-- 2. Componenti
Modules.Icons = Get("Components/Icons")
Modules.Icon = Get("Components/Icon")
local components = GetMany("Components", { "Notifications", "Watermark" })
Modules.Notifications = components.Notifications
Modules.Watermark = components.Watermark

-- 3. Elementi (un file per ogni elemento)
Modules.ElementBase = Get("Elements/Base")
Modules.Elements = GetMany("Elements", {
	"Section", "Label", "Paragraph", "Separator", "Button", "Toggle",
	"Slider", "TextBox", "Dropdown", "Keybind", "ColorPicker", "Discord",
})

-- Nomi alternativi
Modules.Elements.Divider = Modules.Elements.Separator
Modules.Elements.Input = Modules.Elements.TextBox
Modules.Elements.Colorpicker = Modules.Elements.ColorPicker

-- 4. Finestra
Modules.Tab = Get("Window/Tab")
Modules.Window = Get("Window/Window")
for _, extension in ipairs({ "Intro", "Dialog", "Config", "Settings" }) do
	Get("Window/" .. extension)(Modules.Window)
end

-- 5. Library
return Get("init")(Modules)
