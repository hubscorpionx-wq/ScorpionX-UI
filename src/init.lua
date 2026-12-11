--==============================================================================
-- ScorpioX UI Library v2 (init.lua)
-- Author: ScorpioX
--==============================================================================

return function(Window, Elements, Notifications)

	local Modules = getgenv().ScorpioXModules
	local Theme = Modules.Theme

	-- Collega i moduli tra loro
	Window.Elements = Elements
	Window.Notifications = Notifications

	local Library = {}
	Library.__index = Library

	Library.Version = "2.0.0"
	Library.Theme = Theme

	-- Crea la finestra principale
	function Library:CreateWindow(config)
		local window = Window.new(config or {})
		self.Window = window
		self.Flags = window.Flags
		return window
	end

	-- Temi
	function Library:SetTheme(name)
		return Theme.SetTheme(name)
	end

	function Library:GetThemes()
		return Theme.GetThemes()
	end

	function Library:AddTheme(name, colors)
		return Theme.AddTheme(name, colors)
	end

	-- Notifica sulla finestra attiva
	function Library:Notify(...)
		local window = Modules.CurrentWindowInstance
		if window then
			return window:Notify(...)
		end
	end

	function Library:Destroy()
		local window = Modules.CurrentWindowInstance
		if window then
			window:Destroy()
		end
	end

	return setmetatable({}, Library)

end
