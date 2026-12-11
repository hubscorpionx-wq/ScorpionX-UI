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
	Scorpion = {
		Background = rgb(13, 13, 15), Secondary = rgb(19, 19, 22), Element = rgb(22, 22, 26),
		ElementHover = rgb(28, 28, 33), Field = rgb(30, 30, 36), Stroke = rgb(38, 38, 44),
		Accent = rgb(150, 255, 0), Accent2 = rgb(0, 230, 140), AccentText = rgb(12, 12, 12),
		Text = rgb(240, 240, 244), TextDark = rgb(150, 150, 160), Placeholder = rgb(95, 95, 105),
	},
	Midnight = {
		Background = rgb(12, 14, 22), Secondary = rgb(17, 20, 31), Element = rgb(21, 25, 38),
		ElementHover = rgb(27, 32, 48), Field = rgb(30, 35, 52), Stroke = rgb(38, 44, 64),
		Accent = rgb(90, 140, 255), Accent2 = rgb(150, 90, 255), AccentText = rgb(255, 255, 255),
		Text = rgb(235, 238, 248), TextDark = rgb(140, 148, 175), Placeholder = rgb(90, 98, 125),
	},
	Crimson = {
		Background = rgb(15, 11, 12), Secondary = rgb(22, 15, 17), Element = rgb(27, 18, 20),
		ElementHover = rgb(34, 23, 26), Field = rgb(38, 26, 29), Stroke = rgb(52, 34, 38),
		Accent = rgb(255, 60, 80), Accent2 = rgb(255, 140, 60), AccentText = rgb(255, 255, 255),
		Text = rgb(245, 236, 238), TextDark = rgb(170, 140, 145), Placeholder = rgb(115, 90, 95),
	},
	Amethyst = {
		Background = rgb(14, 11, 20), Secondary = rgb(20, 16, 29), Element = rgb(25, 20, 36),
		ElementHover = rgb(32, 26, 46), Field = rgb(36, 29, 52), Stroke = rgb(48, 38, 68),
		Accent = rgb(185, 110, 255), Accent2 = rgb(255, 100, 200), AccentText = rgb(255, 255, 255),
		Text = rgb(242, 236, 250), TextDark = rgb(160, 145, 180), Placeholder = rgb(105, 92, 125),
	},
	Ocean = {
		Background = rgb(10, 15, 18), Secondary = rgb(14, 21, 26), Element = rgb(17, 26, 32),
		ElementHover = rgb(22, 33, 41), Field = rgb(25, 37, 46), Stroke = rgb(33, 49, 60),
		Accent = rgb(0, 210, 230), Accent2 = rgb(0, 140, 255), AccentText = rgb(8, 12, 14),
		Text = rgb(232, 244, 248), TextDark = rgb(135, 160, 170), Placeholder = rgb(85, 108, 118),
	},
	Sunset = {
		Background = rgb(16, 12, 10), Secondary = rgb(23, 17, 14), Element = rgb(28, 21, 17),
		ElementHover = rgb(36, 27, 22), Field = rgb(40, 30, 24), Stroke = rgb(54, 40, 32),
		Accent = rgb(255, 150, 40), Accent2 = rgb(255, 80, 90), AccentText = rgb(14, 10, 8),
		Text = rgb(248, 240, 234), TextDark = rgb(175, 155, 140), Placeholder = rgb(115, 100, 90),
	},
	Light = {
		Background = rgb(245, 246, 250), Secondary = rgb(236, 238, 244), Element = rgb(255, 255, 255),
		ElementHover = rgb(240, 242, 248), Field = rgb(232, 235, 242), Stroke = rgb(218, 222, 232),
		Accent = rgb(70, 110, 255), Accent2 = rgb(140, 90, 255), AccentText = rgb(255, 255, 255),
		Text = rgb(25, 28, 38), TextDark = rgb(105, 110, 125), Placeholder = rgb(150, 155, 170),
	},
}

local ORDER = { "Scorpion", "Midnight", "Crimson", "Amethyst", "Ocean", "Sunset", "Light" }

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
Theme.Registry = setmetatable({}, { __mode = "k" })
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
			if instance.Parent == nil then return end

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

Theme.ButtonHeight = 40
Theme.ToggleHeight = 42
Theme.SliderHeight = 62
Theme.TextBoxHeight = 42
Theme.DropdownHeight = 42
Theme.KeybindHeight = 42
Theme.ParagraphHeight = 60
Theme.ElementPadding = 8

Theme.WindowSize = UDim2.fromOffset(620, 430)

Theme.AnimationSpeed = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Theme.FastTween = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Theme.SlowTween = TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

return Theme
