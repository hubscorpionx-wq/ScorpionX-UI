--==============================================================================
-- ScorpioX - Settings
-- Scheda impostazioni pronta (tema, scala, tasto menu, config)
--==============================================================================

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Create = Utils.Create

return function(Window)

----------------------------------------------------
-- SCHEDA IMPOSTAZIONI PRONTA
----------------------------------------------------
function Window:CreateSettingsTab(name)
	local tab = self:CreateTab({ Title = name or "Impostazioni", Icon = "settings" })

	tab:Section("Aspetto")

	tab:Dropdown({
		Title = "Tema",
		Description = "Cambia i colori dell'interfaccia",
		Options = Theme.GetThemes(),
		Default = Theme.Current,
		Flag = "ScorpioX_Theme",
		Callback = function(value)
			if value then Theme.SetTheme(value) end
		end,
	})

	tab:Slider({
		Title = "Scala interfaccia",
		Min = 50,
		Max = 150,
		Default = math.floor(self.UserScale * 100 + 0.5),
		Step = 5,
		Suffix = "%",
		Flag = "ScorpioX_Scale",
		Callback = function(value)
			self:SetScale(value / 100)
		end,
	})

	tab:Toggle({
		Title = "Ridimensionamento automatico",
		Description = "Adatta la finestra alla dimensione dello schermo",
		Default = self.AutoScale,
		Flag = "ScorpioX_AutoScale",
		Callback = function(value)
			self:SetAutoScale(value)
		end,
	})

	tab:Toggle({
		Title = "Barra info (FPS / Ping)",
		Description = "Mostra la barra in alto a sinistra",
		Default = self.Watermark ~= nil,
		Flag = "ScorpioX_Watermark",
		Callback = function(value)
			self:SetWatermark(value)
		end,
	})

	tab:Section("Controlli")

	tab:Keybind({
		Title = "Tasto menu",
		Description = "Clicca e premi un tasto (Backspace = nessuno)",
		Default = self.ToggleKey,
		Changed = function(key)
			self:SetToggleKey(key)
		end,
	})

	tab:Section("Configurazioni")

	local configName = "default"

	tab:TextBox({
		Title = "Nome config",
		Placeholder = "default",
		Callback = function(text)
			configName = (text ~= "" and text) or "default"
		end,
	})

	local configList = tab:Dropdown({
		Title = "Config salvate",
		Options = self:ListConfigs(),
		Callback = function(value)
			if value then configName = value end
		end,
	})

	tab:Button({
		Title = "Salva config",
		Callback = function()
			local ok, result = self:SaveConfig(configName)
			self:Notify({
				Title = ok and "Config salvata" or "Errore",
				Content = ok and ("Salvata come \"" .. result .. "\".") or result,
				Type = ok and "Success" or "Error",
			})
			configList:Refresh(self:ListConfigs())
		end,
	})

	tab:Button({
		Title = "Carica config",
		Callback = function()
			local ok, result = self:LoadConfig(configName)
			self:Notify({
				Title = ok and "Config caricata" or "Errore",
				Content = ok and ("Caricata \"" .. result .. "\".") or result,
				Type = ok and "Success" or "Error",
			})
		end,
	})

	return tab
end


end
