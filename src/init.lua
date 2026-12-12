--==============================================================================
-- ScorpioX UI Library v3 (init.lua)
-- Riceve i moduli caricati dal loader e restituisce la Library.
--==============================================================================

return function(Modules)

	local Theme = Modules.Theme
	local Window = Modules.Window

	local Library = {}
	Library.__index = Library

	Library.Version = "3.0.0"
	Library.Theme = Theme
	Library.Elements = Modules.Elements
	Library.Icons = Modules.Icons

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
