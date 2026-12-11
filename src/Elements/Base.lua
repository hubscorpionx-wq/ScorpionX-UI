--==============================================================================
-- ScorpioX - Elements/Base
-- Funzioni comuni a tutti gli elementi (contenitore, testo, hover, registrazione)
--==============================================================================

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Create = Utils.Create

local Base = {}

Base.FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Base.SMOOTH = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

-- Converte gli argomenti posizionali in una tabella di configurazione
function Base.Parse(args, names)
	if type(args[1]) == "table" then
		return args[1]
	end
	local config = {}
	for index, name in ipairs(names) do
		config[name] = args[index]
	end
	return config
end

function Base.PageOf(tab)
	if type(tab) == "table" then
		return rawget(tab, "Page") or tab.Page
	end
	return tab
end

function Base.Text(props)
	props.BackgroundTransparency = 1
	props.Font = props.Font or Theme.Font
	props.TextSize = props.TextSize or 13
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	if props.Theme == nil then
		props.Theme = { TextColor3 = "Text" }
	end
	return Create("TextLabel", props)
end

-- Registra l'oggetto nella tab (ricerca + flag) e lo rende compatibile con la v1
-- (le proprietà non trovate vengono lette/scritte sul Frame dell'elemento)
function Base.Finish(tab, object, frame, searchText)
	object.Instance = frame
	object.SearchText = searchText

	setmetatable(object, {
		__index = function(_, key)
			local ok, value = pcall(function()
				return frame[key]
			end)
			if ok then return value end
			return nil
		end,
		__newindex = function(self, key, value)
			local ok = pcall(function()
				frame[key] = value
			end)
			if not ok then
				rawset(self, key, value)
			end
		end,
	})

	if type(tab) == "table" and rawget(tab, "Elements") then
		tab:Register(object)
	end

	return object
end

-- Effetto hover: sfondo più chiaro + bordo che si illumina col colore del tema
function Base.Hoverable(frame, source)
	source = source or frame
	local stroke = frame:FindFirstChildOfClass("UIStroke")

	source.MouseEnter:Connect(function()
		Utils.Tween(frame, { BackgroundColor3 = Theme.Colors.ElementHover }, Base.FAST)
		if stroke then
			Utils.Tween(stroke, { Color = Theme.Colors.Accent, Transparency = 0.45 }, Base.FAST)
		end
	end)

	source.MouseLeave:Connect(function()
		Utils.Tween(frame, { BackgroundColor3 = Theme.Colors.Element }, Base.FAST)
		if stroke then
			Utils.Tween(stroke, { Color = Theme.Colors.Stroke, Transparency = 0 }, Base.FAST)
		end
	end)
end

function Base.ClickArea(parent)
	return Create("TextButton", {
		Name = "Click",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = parent,
	})
end

-- Struttura base di un elemento:
-- Frame (auto-size verticale)
--   Header (altezza minima) -> titolo + descrizione a sinistra, controllo a destra
--   Body (opzionale)        -> slider, lista dropdown, color picker...
function Base.Container(tab, config, minHeight, rightWidth)
	minHeight = minHeight or 38
	rightWidth = rightWidth or 0

	local frame = Create("Frame", {
		Name = tostring(config.Title or "Element"),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		Parent = Base.PageOf(tab),
		Theme = { BackgroundColor3 = "Element" },
	})
	Utils.Corner(frame, UDim.new(0, 8))
	Utils.Stroke(frame, "Stroke", 1)
	Utils.List(frame, 0)

	local header = Create("Frame", {
		Name = "Header",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, minHeight),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Parent = frame,
	})

	local holder = Create("Frame", {
		Name = "Holder",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -(28 + rightWidth), 0, minHeight),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = header,
	})
	Utils.Padding(holder, 8, 0, 8, 0)
	Utils.List(holder, 2, nil, nil, Enum.VerticalAlignment.Center)

	local title = Base.Text({
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 16),
		Font = Theme.SemiBoldFont,
		Text = tostring(config.Title or ""),
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 1,
		Parent = holder,
	})

	local description
	if config.Description and config.Description ~= "" then
		description = Base.Text({
			Name = "Description",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextSize = 11,
			TextWrapped = true,
			Text = tostring(config.Description),
			LayoutOrder = 2,
			Parent = holder,
			Theme = { TextColor3 = "TextDark" },
		})
	end

	return frame, header, title, description
end

-- Posizione standard del controllo a destra nell'header
function Base.RightPosition(minHeight)
	return UDim2.new(1, -14, 0, minHeight / 2)
end

return Base
