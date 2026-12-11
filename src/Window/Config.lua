--==============================================================================
-- ScorpioX - Config
-- Salvataggio e caricamento delle impostazioni (Flag)
--==============================================================================
local HttpService = game:GetService("HttpService")

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Create = Utils.Create

return function(Window)

local function FileSystemSupported()
	return writefile ~= nil and readfile ~= nil and isfile ~= nil and makefolder ~= nil and isfolder ~= nil
end

----------------------------------------------------
-- CONFIG (salvataggio su file, se l'executor lo supporta)
----------------------------------------------------
local function Encode(value)
	if typeof(value) == "Color3" then
		return { __type = "Color3", hex = Utils.ToHex(value) }
	elseif typeof(value) == "EnumItem" then
		return { __type = "KeyCode", name = value.Name }
	end
	return value
end

local function Decode(value)
	if type(value) == "table" then
		if value.__type == "Color3" then
			return Utils.FromHex(value.hex)
		elseif value.__type == "KeyCode" then
			local ok, key = pcall(function()
				return Enum.KeyCode[value.name]
			end)
			return ok and key or nil
		end
	end
	return value
end

function Window:SaveConfig(name)
	if not FileSystemSupported() then
		return false, "Il tuo executor non supporta il salvataggio su file."
	end

	name = (name and name ~= "") and tostring(name) or "default"

	local data = {}
	for flag, element in pairs(self.Flags) do
		local ok, value = pcall(function()
			return element:Get()
		end)
		if ok and value ~= nil then
			data[flag] = Encode(value)
		end
	end

	local ok, err = pcall(function()
		if not isfolder(self.ConfigFolder) then
			makefolder(self.ConfigFolder)
		end
		writefile(self.ConfigFolder .. "/" .. name .. ".json", HttpService:JSONEncode(data))
	end)

	return ok, ok and name or tostring(err)
end

function Window:LoadConfig(name)
	if not FileSystemSupported() then
		return false, "Il tuo executor non supporta il salvataggio su file."
	end

	name = (name and name ~= "") and tostring(name) or "default"
	local path = self.ConfigFolder .. "/" .. name .. ".json"

	local ok, data = pcall(function()
		if not isfile(path) then return nil end
		return HttpService:JSONDecode(readfile(path))
	end)

	if not ok or type(data) ~= "table" then
		return false, "Config \"" .. name .. "\" non trovata."
	end

	for flag, value in pairs(data) do
		local element = self.Flags[flag]
		if element then
			pcall(function()
				element:Set(Decode(value))
			end)
		end
	end

	return true, name
end

function Window:ListConfigs()
	local list = {}
	if not (listfiles and isfolder) then return list end

	pcall(function()
		if not isfolder(self.ConfigFolder) then return end
		for _, path in ipairs(listfiles(self.ConfigFolder)) do
			local fileName = tostring(path):match("([^/\\]+)%.json$")
			if fileName then
				table.insert(list, fileName)
			end
		end
	end)

	table.sort(list)
	return list
end



end
