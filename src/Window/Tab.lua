--==============================================================================
-- ScorpioX - Tab
-- Una scheda della finestra. Gli elementi (Tab:Button, Tab:Toggle...) vengono
-- presi automaticamente dalla cartella Elements.
--==============================================================================

local Modules = getgenv().ScorpioXModules

local Tab = {}
Tab.__index = function(_, key)
	local method = rawget(Tab, key)
	if method ~= nil then
		return method
	end

	local elements = Modules.Elements
	local constructor = elements and elements[key]
	if type(constructor) == "function" then
		return function(self, ...)
			return constructor(self, ...)
		end
	end

	return nil
end

function Tab:Register(element)
	table.insert(self.Elements, element)

	local flag = rawget(element, "Flag")
	if flag then
		self.Window.Flags[flag] = element
	end

	if self.Window.ActiveTab == self then
		self.Window:ApplySearch()
	end

	return element
end

function Tab:Select()
	self.Window:SelectTab(self)
end


return Tab
