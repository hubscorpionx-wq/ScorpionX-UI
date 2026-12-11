--==============================================================================
-- ScorpioX Theme Engine v2
-- Temi multipli con cambio tema in tempo reale (animato)
--==============================================================================

local TweenService = game:GetService("TweenService")

local Theme = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

----------------------------------------------------
-- DEFINIZIONE TEMI
----------------------------------------------------

local Shared = {
	Success = rgb(90, 220, 120),
	Warning = rgb(255, 190, 70),
	Error = rgb(240, 80, 80),
	Info = rgb(90, 170, 255),
}

local Raw = {
	-- Grigio scuro con sfumatura + verde neon (tema principale)
	Scorpion = {
		Background = rgb(22, 22, 25), Secondary = rgb(32, 32, 36), Element = rgb(36, 36, 41),
		ElementHover = rgb(44, 44, 50), Field = rgb(28, 28, 32), Stroke = rgb(55, 55, 62),
		Accent = rgb(150, 255, 0), Accent2 = rgb(0, 230, 140), AccentText = rgb(12, 12, 12),
		Text = rgb(240, 240, 244), TextDark = rgb(160, 160, 170), Placeholder = rgb(105, 105, 115),
	},
	-- Grigio scuro + viola/blu
	Darker = {
		Background = rgb(24, 24, 27), Secondary = rgb(34, 34, 38), Element = rgb(38, 38, 43),
		ElementHover = rgb(46, 46, 52), Field = rgb(30, 30, 34), Stroke = rgb(56, 56, 64),
		Accent = rgb(130, 90, 255), Accent2 = rgb(70, 140, 255), AccentText = rgb(255, 255, 255),
		Text = rgb(240, 240, 245), TextDark = rgb(160, 160, 172), Placeholder = rgb(105, 105, 118),
	},
	Midnight = {
		Background = rgb(14, 16, 26), Secondary = rgb(22, 26, 40), Element = rgb(26, 31, 47),
		ElementHover = rgb(33, 39, 58), Field = rgb(20, 23, 36), Stroke = rgb(44, 51, 74),
		Accent = rgb(90, 140, 255), Accent2 = rgb(150, 90, 255), AccentText = rgb(255, 255, 255),
		Text = rgb(235, 238, 248), TextDark = rgb(145, 152, 180), Placeholder = rgb(95, 102, 130),
	},
	Crimson = {
		Background = rgb(22, 15, 17), Secondary = rgb(32, 21, 24), Element = rgb(38, 25, 28),
		ElementHover = rgb(47, 31, 35), Field = rgb(28, 19, 21), Stroke = rgb(62, 40, 45),
		Accent = rgb(255, 60, 80), Accent2 = rgb(255, 140, 60), AccentText = rgb(255, 255, 255),
		Text = rgb(245, 236, 238), TextDark = rgb(175, 145, 150), Placeholder = rgb(120, 95, 100),
	},
	Amethyst = {
		Background = rgb(20, 15, 29), Secondary = rgb(29, 22, 41), Element = rgb(35, 27, 50),
		ElementHover = rgb(43, 34, 61), Field = rgb(25, 19, 36), Stroke = rgb(58, 46, 82),
		Accent = rgb(185, 110, 255), Accent2 = rgb(255, 100, 200), AccentText = rgb(255, 255, 255),
		Text = rgb(242, 236, 250), TextDark = rgb(165, 150, 185), Placeholder = rgb(110, 97, 130),
	},
	Ocean = {
		Background = rgb(13, 21, 26), Secondary = rgb(19, 30, 37), Element = rgb(23, 36, 45),
		ElementHover = rgb(29, 45, 56), Field = rgb(17, 27, 33), Stroke = rgb(40, 60, 73),
		Accent = rgb(0, 210, 230), Accent2 = rgb(0, 140, 255), AccentText = rgb(8, 12, 14),
		Text = rgb(232, 244, 248), TextDark = rgb(140, 165, 175), Placeholder = rgb(90, 112, 122),
	},
	Sunset = {
		Background = rgb(24, 17, 14), Secondary = rgb(34, 25, 20), Element = rgb(40, 30, 24),
		ElementHover = rgb(50, 37, 30), Field = rgb(30, 22, 18), Stroke = rgb(66, 49, 39),
		Accent = rgb(255, 150, 40), Accent2 = rgb(255, 80, 90), AccentText = rgb(14, 10, 8),
		Text = rgb(248, 240, 234), TextDark = rgb(180, 160, 145), Placeholder = rgb(120, 105, 95),
	},
	Light = {
		Background = rgb(238, 240, 245), Secondary = rgb(250, 251, 253), Element = rgb(255, 255, 255),
		ElementHover = rgb(244, 246, 250), Field = rgb(232, 235, 242), Stroke = rgb(215, 219, 230),
		Accent = rgb(70, 110, 255), Accent2 = rgb(140, 90, 255), AccentText = rgb(255, 255, 255),
		Text = rgb(25, 28, 38), TextDark = rgb(105, 110, 125), Placeholder = rgb(150, 155, 170),
	},
}

local ORDER = { "Scorpion", "Darker", "Midnight", "Crimson", "Amethyst", "Ocean", "Sunset", "Light" }

Theme.Themes = {}

-- Completa un tema con i colori mancanti e gli alias della v1
local function Complete(colors)
	local result = {}
	for key, value in pairs(Shared) do result[key] = value end
	local base = Theme.Themes.Scorpion
	if base then
		for key, value in pairs(base) do result[key] = value end
	end
	for key, value in pairs(colors) do result[key] = value end

	-- Alias per compatibilità con la v1
	result.Tertiary = result.Field
	result.Hover = result.ElementHover
	result.AccentDark = result.Accent2
	result.Disabled = result.Placeholder

	return result
end

for _, name in ipairs(ORDER) do
	Theme.Themes[name] = Complete(Raw[name])
end

----------------------------------------------------
-- STATO CORRENTE
----------------------------------------------------

Theme.Current = "Scorpion"
Theme.Colors = {}
for key, value in pairs(Theme.Themes.Scorpion) do
	Theme.Colors[key] = value
end

-- Oggetti legati al tema: [Instance] = { Proprietà = "ChiaveColore" }
-- (tabella normale: con una tabella "weak" Roblox può perdere gli oggetti
-- e alcuni elementi restavano col colore vecchio)
Theme.Registry = {}
-- Funzioni richiamate dopo ogni cambio tema
Theme.Listeners = {}

----------------------------------------------------
-- API
----------------------------------------------------

-- Collega le proprietà di un oggetto ai colori del tema
-- Esempio: Theme.Bind(frame, { BackgroundColor3 = "Element" })
function Theme.Bind(instance, props)
	if not instance or type(props) ~= "table" then
		return instance
	end

	local entry = Theme.Registry[instance]
	if not entry then
		entry = {}
		Theme.Registry[instance] = entry
		-- Rimuove l'oggetto dal registro quando viene distrutto
		pcall(function()
			instance.Destroying:Connect(function()
				Theme.Registry[instance] = nil
			end)
		end)
	end

	for prop, key in pairs(props) do
		entry[prop] = key
		local color = Theme.Colors[key]
		if color then
			pcall(function()
				instance[prop] = color
			end)
		end
	end

	return instance
end

-- Registra una funzione da eseguire quando il tema cambia
function Theme.OnChange(callback)
	table.insert(Theme.Listeners, callback)
	return callback
end

-- Cambia il tema (animato, oppure istantaneo con instant = true)
function Theme.SetTheme(name, instant)
	local colors = Theme.Themes[name]
	if not colors then
		return false
	end

	Theme.Current = name
	for key, value in pairs(colors) do
		Theme.Colors[key] = value
	end

	local info = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	for instance, props in pairs(Theme.Registry) do
		pcall(function()
			local goal = {}
			for prop, key in pairs(props) do
				goal[prop] = Theme.Colors[key]
			end

			if instant then
				for prop, value in pairs(goal) do
					instance[prop] = value
				end
			else
				TweenService:Create(instance, info, goal):Play()
			end
		end)
	end

	for _, callback in ipairs(Theme.Listeners) do
		task.spawn(pcall, callback)
	end

	return true
end

-- Svuota registro e listener (usato quando la finestra viene distrutta)
function Theme.Reset()
	table.clear(Theme.Registry)
	table.clear(Theme.Listeners)
end

-- Aggiunge un tema personalizzato (i colori mancanti vengono presi da Scorpion)
function Theme.AddTheme(name, colors)
	Theme.Themes[name] = Complete(colors or {})
	if not table.find(ORDER, name) then
		table.insert(ORDER, name)
	end
	return Theme.Themes[name]
end

function Theme.GetThemes()
	return table.clone(ORDER)
end

----------------------------------------------------
-- COSTANTI (compatibili con la v1)
----------------------------------------------------

Theme.WindowCorner = UDim.new(0, 12)
Theme.ElementCorner = UDim.new(0, 8)
Theme.CircleCorner = UDim.new(1, 0)

Theme.StrokeThickness = 1
Theme.WindowStrokeThickness = 1

Theme.Font = Enum.Font.Gotham
Theme.SemiBoldFont = Enum.Font.GothamMedium
Theme.BoldFont = Enum.Font.GothamBold

Theme.TitleSize = 15
Theme.TextSize = 13
Theme.SmallText = 11

Theme.ButtonHeight = 36
Theme.ToggleHeight = 38
Theme.SliderHeight = 62
Theme.TextBoxHeight = 42
Theme.DropdownHeight = 42
Theme.KeybindHeight = 42
Theme.ParagraphHeight = 60
Theme.ElementPadding = 8

Theme.WindowSize = UDim2.fromOffset(580, 370)

Theme.AnimationSpeed = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Theme.FastTween = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Theme.SlowTween = TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

return Theme
