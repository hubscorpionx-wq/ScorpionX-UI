--==============================================================================
-- ScorpioX Elements v2
-- Ogni elemento accetta sia argomenti posizionali (come nella v1) sia una
-- tabella di configurazione:
--   Tab:Toggle("Nome", false, callback)
--   Tab:Toggle({ Title = "Nome", Description = "...", Default = false, Flag = "MioToggle", Callback = callback })
--==============================================================================

local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Create = Utils.Create

local FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SMOOTH = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local Elements = {}

----------------------------------------------------
-- HELPERS
----------------------------------------------------

-- Converte gli argomenti posizionali in una tabella di configurazione
local function Parse(args, names)
	if type(args[1]) == "table" then
		return args[1]
	end
	local config = {}
	for index, name in ipairs(names) do
		config[name] = args[index]
	end
	return config
end

local function PageOf(tab)
	if type(tab) == "table" then
		return rawget(tab, "Page") or tab.Page
	end
	return tab
end

local function Text(props)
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
local function Finish(tab, object, frame, searchText)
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

local function Hoverable(frame, source)
	source = source or frame
	source.MouseEnter:Connect(function()
		Utils.Tween(frame, { BackgroundColor3 = Theme.Colors.ElementHover }, FAST)
	end)
	source.MouseLeave:Connect(function()
		Utils.Tween(frame, { BackgroundColor3 = Theme.Colors.Element }, FAST)
	end)
end

local function ClickArea(parent)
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
local function Base(tab, config, minHeight, rightWidth)
	minHeight = minHeight or 38
	rightWidth = rightWidth or 0

	local frame = Create("Frame", {
		Name = tostring(config.Title or "Element"),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		Parent = PageOf(tab),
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

	local title = Text({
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
		description = Text({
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
local function RightPosition(minHeight)
	return UDim2.new(1, -14, 0, minHeight / 2)
end

----------------------------------------------------
-- SECTION
----------------------------------------------------
function Elements.Section(tab, ...)
	local config = Parse({ ... }, { "Title" })

	local frame = Create("Frame", {
		Name = "Section",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 26),
		Parent = PageOf(tab),
	})

	local label = Text({
		Name = "Title",
		Position = UDim2.fromOffset(2, 8),
		Size = UDim2.new(1, -2, 0, 16),
		Font = Theme.BoldFont,
		TextSize = 11,
		Text = "",
		Parent = frame,
		Theme = { TextColor3 = "Accent" },
	})

	local line = Create("Frame", {
		Name = "Line",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0, 16),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = frame,
	})
	-- La linea parte dal colore Stroke e sfuma verso destra
	local gradient = Utils.ThemeGradient(line, { "Stroke" })
	gradient.Transparency = NumberSequence.new(0, 1)

	local object = { Type = "Section" }

	local function SetText(text)
		label.Text = string.upper(tostring(text or ""))
		local width = TextService:GetTextSize(label.Text, label.TextSize, label.Font, Vector2.new(1000, 20)).X
		line.Position = UDim2.new(0, width + 12, 0, 16)
		line.Size = UDim2.new(1, -(width + 12), 0, 1)
	end

	SetText(config.Title)

	function object:Set(text)
		SetText(text)
	end

	return Finish(tab, object, frame, nil)
end

----------------------------------------------------
-- LABEL
----------------------------------------------------
function Elements.Label(tab, ...)
	local config = Parse({ ... }, { "Title" })

	local frame = Create("Frame", {
		Name = "Label",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 18),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = PageOf(tab),
	})

	local label = Text({
		Size = UDim2.new(1, -4, 0, 0),
		Position = UDim2.fromOffset(4, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		Text = tostring(config.Title or config.Text or ""),
		Parent = frame,
		Theme = { TextColor3 = "TextDark" },
	})

	local object = { Type = "Label" }

	function object:Set(text)
		label.Text = tostring(text)
		object.SearchText = label.Text
	end

	return Finish(tab, object, frame, label.Text)
end

----------------------------------------------------
-- PARAGRAPH
----------------------------------------------------
function Elements.Paragraph(tab, ...)
	local config = Parse({ ... }, { "Title", "Content" })
	local bodyText = config.Content or config.Body or config.Description or ""

	local frame = Create("Frame", {
		Name = "Paragraph",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		Parent = PageOf(tab),
		Theme = { BackgroundColor3 = "Element" },
	})
	Utils.Corner(frame, UDim.new(0, 8))
	Utils.Stroke(frame, "Stroke", 1)
	Utils.Padding(frame, 12, 14, 12, 14)
	Utils.List(frame, 4)

	local title = Text({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		Font = Theme.BoldFont,
		TextSize = 14,
		Text = tostring(config.Title or ""),
		LayoutOrder = 1,
		Parent = frame,
	})

	local body = Text({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		TextSize = 12,
		Text = tostring(bodyText),
		LayoutOrder = 2,
		Parent = frame,
		Theme = { TextColor3 = "TextDark" },
	})

	local object = { Type = "Paragraph" }

	function object:Set(newTitle, newBody)
		if newTitle ~= nil then title.Text = tostring(newTitle) end
		if newBody ~= nil then body.Text = tostring(newBody) end
		object.SearchText = title.Text .. " " .. body.Text
	end

	return Finish(tab, object, frame, title.Text .. " " .. body.Text)
end

----------------------------------------------------
-- SEPARATOR
----------------------------------------------------
function Elements.Separator(tab)
	local frame = Create("Frame", {
		Name = "Separator",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 9),
		Parent = PageOf(tab),
	})

	Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		Parent = frame,
		Theme = { BackgroundColor3 = "Stroke" },
	})

	return Finish(tab, { Type = "Separator" }, frame, nil)
end

Elements.Divider = Elements.Separator

----------------------------------------------------
-- BUTTON
----------------------------------------------------
function Elements.Button(tab, ...)
	local config = Parse({ ... }, { "Title", "Callback", "Description" })
	local HEIGHT = 36

	local frame, header, title = Base(tab, config, HEIGHT, 24)
	local click = ClickArea(header)
	Hoverable(frame, click)
	Utils.Ripple(click)

	local arrow = Text({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = RightPosition(HEIGHT),
		Size = UDim2.fromOffset(20, 20),
		Font = Theme.BoldFont,
		TextSize = 18,
		Text = "›",
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = header,
		Theme = { TextColor3 = "TextDark" },
	})

	local object = { Type = "Button" }

	local function Fire()
		local nudge = Utils.Tween(arrow, { Position = RightPosition(HEIGHT) + UDim2.fromOffset(4, 0) }, FAST)
		nudge.Completed:Connect(function()
			Utils.Tween(arrow, { Position = RightPosition(HEIGHT) }, FAST)
		end)
		if config.Callback then
			task.spawn(config.Callback)
		end
	end

	click.Activated:Connect(Fire)

	function object:Fire()
		Fire()
	end

	function object:SetTitle(text)
		title.Text = tostring(text)
		object.SearchText = title.Text
	end
	object.SetText = object.SetTitle

	return Finish(tab, object, frame, config.Title)
end

----------------------------------------------------
-- TOGGLE
----------------------------------------------------
function Elements.Toggle(tab, ...)
	local config = Parse({ ... }, { "Title", "Default", "Callback", "Description" })
	local HEIGHT = 38

	local frame, header = Base(tab, config, HEIGHT, 46)
	local click = ClickArea(header)
	Hoverable(frame, click)

	local switch = Create("Frame", {
		Name = "Switch",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = RightPosition(HEIGHT),
		Size = UDim2.fromOffset(42, 22),
		BorderSizePixel = 0,
		Parent = header,
	})
	Utils.Corner(switch, UDim.new(1, 0))
	Utils.Stroke(switch, "Stroke", 1)

	local knob = Create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(16, 16),
		BorderSizePixel = 0,
		Parent = switch,
	})
	Utils.Corner(knob, UDim.new(1, 0))

	local state = config.Default == true
	local object = { Type = "Toggle", Flag = config.Flag, Value = state }

	local function Render(animate)
		local switchProps = { BackgroundColor3 = state and Theme.Colors.Accent or Theme.Colors.Field }
		local knobProps = {
			Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = state and Theme.Colors.AccentText or Theme.Colors.TextDark,
		}
		if animate then
			Utils.Tween(switch, switchProps, SMOOTH)
			Utils.Tween(knob, knobProps, SMOOTH)
		else
			switch.BackgroundColor3 = switchProps.BackgroundColor3
			knob.Position = knobProps.Position
			knob.BackgroundColor3 = knobProps.BackgroundColor3
		end
	end

	Render(false)
	Theme.OnChange(function() Render(false) end)

	local function Set(value)
		value = value == true
		if value == state then return end
		state = value
		object.Value = value
		Render(true)
		if config.Callback then
			task.spawn(config.Callback, state)
		end
	end

	click.Activated:Connect(function()
		Set(not state)
	end)

	function object:Set(value) Set(value) end
	function object:Get() return state end
	function object:Toggle() Set(not state) end

	return Finish(tab, object, frame, config.Title)
end

----------------------------------------------------
-- SLIDER
-- Opzioni extra: Step (es. 0.1), Suffix (es. "%")
----------------------------------------------------
function Elements.Slider(tab, ...)
	local config = Parse({ ... }, { "Title", "Min", "Max", "Default", "Callback", "Description" })
	local HEIGHT = 36

	local min = tonumber(config.Min) or 0
	local max = tonumber(config.Max) or 100
	if max <= min then max = min + 1 end

	local step = tonumber(config.Step) or 1
	if step <= 0 then step = 1 end
	local suffix = config.Suffix and tostring(config.Suffix) or ""

	local decimals = 0
	do
		local stepText = tostring(step)
		local dot = stepText:find("%.")
		if dot then decimals = #stepText - dot end
	end

	local function Snap(value)
		value = math.clamp(value, min, max)
		value = min + math.floor((value - min) / step + 0.5) * step
		value = math.clamp(value, min, max)
		local factor = 10 ^ decimals
		return math.floor(value * factor + 0.5) / factor
	end

	local function Format(value)
		if decimals > 0 then
			return string.format("%." .. decimals .. "f", value) .. suffix
		end
		return tostring(math.floor(value + 0.5)) .. suffix
	end

	local value = Snap(tonumber(config.Default) or min)

	local frame, header = Base(tab, config, HEIGHT, 72)
	Hoverable(frame)

	local valueBox = Create("TextBox", {
		Name = "Value",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = RightPosition(HEIGHT),
		Size = UDim2.fromOffset(64, 24),
		Font = Theme.BoldFont,
		TextSize = 12,
		Text = "",
		ClearTextOnFocus = false,
		Parent = header,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Accent" },
	})
	Utils.Corner(valueBox, UDim.new(0, 6))
	Utils.Stroke(valueBox, "Stroke", 1)

	local body = Create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 22),
		LayoutOrder = 2,
		Parent = frame,
	})

	local track = Create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0, 8),
		Size = UDim2.new(1, -28, 0, 6),
		BorderSizePixel = 0,
		Parent = body,
		Theme = { BackgroundColor3 = "Field" },
	})
	Utils.Corner(track, UDim.new(1, 0))

	local fill = Create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = track,
	})
	Utils.Corner(fill, UDim.new(1, 0))
	Utils.AccentGradient(fill)

	local knob = Create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = track,
	})
	Utils.Corner(knob, UDim.new(1, 0))
	Utils.Stroke(knob, "Accent", 2)

	local hitbox = Create("TextButton", {
		Name = "Hitbox",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 6, 0, 8),
		Size = UDim2.new(1, -12, 0, 22),
		Parent = body,
	})

	local object = { Type = "Slider", Flag = config.Flag, Value = value }

	local function Render(animate)
		local percent = (value - min) / (max - min)
		local fillSize = UDim2.fromScale(percent, 1)
		local knobPosition = UDim2.fromScale(percent, 0.5)
		if animate then
			Utils.Tween(fill, { Size = fillSize }, FAST)
			Utils.Tween(knob, { Position = knobPosition }, FAST)
		else
			fill.Size = fillSize
			knob.Position = knobPosition
		end
		valueBox.Text = Format(value)
	end

	local function Set(newValue, animate)
		newValue = Snap(tonumber(newValue) or value)
		local changed = newValue ~= value
		value = newValue
		object.Value = newValue
		Render(animate)
		if changed and config.Callback then
			task.spawn(config.Callback, newValue)
		end
	end

	Render(false)

	local dragging = false

	local function FromX(x)
		local width = math.max(track.AbsoluteSize.X, 1)
		local percent = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
		Set(min + (max - min) * percent, true)
	end

	hitbox.InputBegan:Connect(function(input)
		if Utils.IsPointer(input) then
			dragging = true
			FromX(input.Position.X)
			Utils.Tween(knob, { Size = UDim2.fromOffset(18, 18) }, FAST)
		end
	end)

	Utils.Connect(UserInputService.InputChanged, function(input)
		if dragging and Utils.IsMove(input) then
			FromX(input.Position.X)
		end
	end)

	Utils.Connect(UserInputService.InputEnded, function(input)
		if dragging and Utils.IsPointer(input) then
			dragging = false
			Utils.Tween(knob, { Size = UDim2.fromOffset(14, 14) }, FAST)
		end
	end)

	valueBox.FocusLost:Connect(function()
		local number = tonumber((valueBox.Text:gsub("[^%d%.%-]", "")))
		if number then
			Set(number, true)
		else
			Render(false)
		end
	end)

	function object:Set(newValue) Set(newValue, true) end
	function object:Get() return value end

	return Finish(tab, object, frame, config.Title)
end

----------------------------------------------------
-- TEXTBOX
-- Opzioni extra: Default, Numeric, ClearOnFocus
----------------------------------------------------
function Elements.TextBox(tab, ...)
	local config = Parse({ ... }, { "Title", "Placeholder", "Callback", "Description" })
	local HEIGHT = 38

	local frame, header = Base(tab, config, HEIGHT, 160)
	Hoverable(frame)

	local field = Create("Frame", {
		Name = "Field",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = RightPosition(HEIGHT),
		Size = UDim2.fromOffset(150, 28),
		Parent = header,
		Theme = { BackgroundColor3 = "Field" },
	})
	Utils.Corner(field, UDim.new(0, 6))
	local stroke = Utils.Stroke(field, "Stroke", 1)

	local box = Create("TextBox", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -16, 1, 0),
		Font = Theme.Font,
		TextSize = 12,
		Text = tostring(config.Default or ""),
		PlaceholderText = tostring(config.Placeholder or "Scrivi..."),
		ClearTextOnFocus = config.ClearOnFocus == true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Parent = field,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "Placeholder" },
	})

	local object = { Type = "TextBox", Flag = config.Flag, Value = box.Text }

	if config.Numeric then
		box:GetPropertyChangedSignal("Text"):Connect(function()
			local filtered = box.Text:gsub("[^%d%.%-]", "")
			if filtered ~= box.Text then
				box.Text = filtered
			end
		end)
	end

	box.Focused:Connect(function()
		Utils.Tween(stroke, { Color = Theme.Colors.Accent }, FAST)
	end)

	box.FocusLost:Connect(function(enterPressed)
		Utils.Tween(stroke, { Color = Theme.Colors.Stroke }, FAST)
		object.Value = box.Text
		if config.Callback then
			task.spawn(config.Callback, box.Text, enterPressed)
		end
	end)

	function object:Set(text)
		box.Text = tostring(text or "")
		object.Value = box.Text
		if config.Callback then
			task.spawn(config.Callback, box.Text, false)
		end
	end

	function object:Get() return box.Text end

	return Finish(tab, object, frame, config.Title)
end

Elements.Input = Elements.TextBox

----------------------------------------------------
-- DROPDOWN
-- Tab:Dropdown(titolo, opzioni, callback, multi)
-- Tab:Dropdown({ Title, Options, Default, Multi, Callback, Flag, Search })
--  * selezione singola -> callback(stringa)
--  * multi-selezione   -> callback({ tabella })
----------------------------------------------------
function Elements.Dropdown(tab, ...)
	local args = { ... }
	local config
	if type(args[1]) == "table" then
		config = args[1]
	else
		config = { Title = args[1], Options = args[2], Callback = args[3], Multi = args[4] }
		-- Compatibilità con la vecchia firma (titolo, opzioni, multi, callback)
		if type(args[3]) == "boolean" then
			config.Multi = args[3]
			config.Callback = args[4]
		end
	end

	local HEIGHT = 38
	local OPTION_HEIGHT = 28
	local MAX_VISIBLE = 6
	local multi = config.Multi == true

	local options = {}
	local selections = {}
	local buttons = {}
	local opened = false
	local lastSingle = nil

	local frame, header = Base(tab, config, HEIGHT, 170)
	local click = ClickArea(header)
	Hoverable(frame, click)

	local valueLabel = Text({
		Name = "Value",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = RightPosition(HEIGHT) - UDim2.fromOffset(24, 0),
		Size = UDim2.fromOffset(140, 16),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = header,
		Theme = { TextColor3 = "TextDark" },
	})

	local arrow = Text({
		Name = "Arrow",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = RightPosition(HEIGHT),
		Size = UDim2.fromOffset(16, 16),
		Font = Theme.BoldFont,
		TextSize = 14,
		Text = "▾",
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = header,
		Theme = { TextColor3 = "TextDark" },
	})

	local body = Create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Size = UDim2.new(1, 0, 0, 0),
		LayoutOrder = 2,
		Parent = frame,
	})

	local inner = Create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = body,
	})
	Utils.Padding(inner, 0, 10, 10, 10)
	Utils.List(inner, 6)

	local search
	if config.Search ~= false then
		search = Create("TextBox", {
			Name = "Search",
			Size = UDim2.new(1, 0, 0, 28),
			Font = Theme.Font,
			TextSize = 12,
			Text = "",
			PlaceholderText = "Cerca...",
			ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 1,
			Parent = inner,
			Theme = { BackgroundColor3 = "Field", TextColor3 = "Text", PlaceholderColor3 = "Placeholder" },
		})
		Utils.Corner(search, UDim.new(0, 6))
		Utils.Stroke(search, "Stroke", 1)
		Utils.Padding(search, 0, 8, 0, 8)
	end

	local list = Create("ScrollingFrame", {
		Name = "List",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 2,
		LayoutOrder = 2,
		Parent = inner,
		Theme = { ScrollBarImageColor3 = "Accent" },
	})
	Utils.List(list, 4)
	Utils.Padding(list, 0, 6, 0, 0)

	local object = { Type = "Dropdown", Flag = config.Flag, Multi = multi }

	local function Selected()
		local result = {}
		for _, name in ipairs(options) do
			if selections[name] then
				table.insert(result, name)
			end
		end
		return result
	end

	local function UpdateLabel()
		local selected = Selected()
		if #selected == 0 then
			valueLabel.Text = multi and "Nessuna" or "Seleziona..."
		elseif #selected == 1 then
			valueLabel.Text = selected[1]
		else
			valueLabel.Text = #selected .. " selezionati"
		end
		object.Value = multi and selected or selected[1]
	end

	local function Restyle(animate)
		for _, button in ipairs(buttons) do
			local on = selections[button:GetAttribute("Option")] == true
			local label = button:FindFirstChild("Label")
			local tick = button:FindFirstChild("Tick")
			local buttonProps = { BackgroundTransparency = on and 0 or 1 }
			local labelProps = { TextColor3 = on and Theme.Colors.Accent or Theme.Colors.TextDark }
			if animate then
				Utils.Tween(button, buttonProps, FAST)
				if label then Utils.Tween(label, labelProps, FAST) end
			else
				button.BackgroundTransparency = buttonProps.BackgroundTransparency
				if label then label.TextColor3 = labelProps.TextColor3 end
			end
			if tick then tick.Visible = on end
		end
	end

	local function ApplyFilter()
		local query = search and string.lower(search.Text) or ""
		for _, button in ipairs(buttons) do
			local name = string.lower(button:GetAttribute("Option") or "")
			button.Visible = query == "" or string.find(name, query, 1, true) ~= nil
		end
	end

	local function Resize(animate)
		local count = 0
		for _, button in ipairs(buttons) do
			if button.Visible then count = count + 1 end
		end

		local visible = math.min(count, MAX_VISIBLE)
		local listHeight = visible > 0 and (visible * (OPTION_HEIGHT + 4) - 4) or 0
		list.Size = UDim2.new(1, 0, 0, listHeight)

		local showSearch = search ~= nil and #options >= MAX_VISIBLE
		if search then search.Visible = showSearch end

		local innerHeight = listHeight + (showSearch and 34 or 0) + 10
		local target = UDim2.new(1, 0, 0, opened and innerHeight or 0)

		if animate then
			Utils.Tween(body, { Size = target }, SMOOTH)
			Utils.Tween(arrow, { Rotation = opened and 180 or 0 }, SMOOTH)
		else
			body.Size = target
			arrow.Rotation = opened and 180 or 0
		end
	end

	local function Fire()
		if not config.Callback then return end
		local selected = Selected()
		if multi then
			task.spawn(config.Callback, selected)
		else
			task.spawn(config.Callback, selected[1])
		end
	end

	local function Build()
		for _, button in ipairs(buttons) do
			button:Destroy()
		end
		table.clear(buttons)

		for index, name in ipairs(options) do
			local button = Create("TextButton", {
				Name = "Option",
				Text = "",
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, OPTION_HEIGHT),
				LayoutOrder = index,
				Parent = list,
				Theme = { BackgroundColor3 = "Field" },
			})
			Utils.Corner(button, UDim.new(0, 6))
			button:SetAttribute("Option", name)

			Text({
				Name = "Label",
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -36, 1, 0),
				TextSize = 12,
				Text = name,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = button,
				Theme = false,
			})

			Text({
				Name = "Tick",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(14, 14),
				Font = Theme.BoldFont,
				TextSize = 13,
				Text = "✓",
				TextXAlignment = Enum.TextXAlignment.Center,
				Visible = false,
				Parent = button,
				Theme = { TextColor3 = "Accent" },
			})

			button.MouseEnter:Connect(function()
				if not selections[name] then
					Utils.Tween(button, { BackgroundTransparency = 0.5 }, FAST)
				end
			end)
			button.MouseLeave:Connect(function()
				if not selections[name] then
					Utils.Tween(button, { BackgroundTransparency = 1 }, FAST)
				end
			end)

			button.Activated:Connect(function()
				if multi then
					selections[name] = (not selections[name]) or nil
				else
					table.clear(selections)
					selections[name] = true
					lastSingle = name
					opened = false
				end
				Restyle(true)
				UpdateLabel()
				Resize(true)
				Fire()
			end)

			table.insert(buttons, button)
		end

		ApplyFilter()
		Restyle(false)
	end

	local function SetOptions(newOptions)
		options = {}
		for _, option in ipairs(newOptions or {}) do
			table.insert(options, tostring(option))
		end

		-- Mantiene solo le selezioni ancora presenti
		local kept = {}
		for _, name in ipairs(options) do
			if selections[name] then kept[name] = true end
		end

		-- Selezione singola: "Spada x3" che diventa "Spada x5" resta selezionata
		if not multi and lastSingle and next(kept) == nil then
			local base = lastSingle:gsub(" x%d+$", "")
			for _, name in ipairs(options) do
				if name:gsub(" x%d+$", "") == base then
					kept[name] = true
					lastSingle = name
					break
				end
			end
		end

		selections = kept
		Build()
		UpdateLabel()
		Resize(false)
	end

	local function SetSelection(value)
		table.clear(selections)
		if type(value) == "table" then
			for index, item in ipairs(value) do
				if multi or index == 1 then
					selections[tostring(item)] = true
				end
			end
		elseif value ~= nil then
			selections[tostring(value)] = true
		end
		lastSingle = Selected()[1]
		Restyle(false)
		UpdateLabel()
	end

	if search then
		search:GetPropertyChangedSignal("Text"):Connect(function()
			ApplyFilter()
			Resize(false)
		end)
	end

	click.Activated:Connect(function()
		opened = not opened
		if opened and search then
			search.Text = ""
		end
		Resize(true)
	end)

	Theme.OnChange(function() Restyle(false) end)

	SetOptions(config.Options or config.Values or {})
	if config.Default ~= nil then
		SetSelection(config.Default)
	end

	function object:Refresh(newOptions)
		SetOptions(newOptions)
	end

	function object:Set(value)
		SetSelection(value)
		Fire()
	end

	function object:Get()
		local selected = Selected()
		if multi then return selected end
		return selected[1]
	end

	function object:Clear()
		SetSelection(nil)
		Fire()
	end

	function object:Open()
		opened = true
		Resize(true)
	end

	function object:Close()
		opened = false
		Resize(true)
	end

	return Finish(tab, object, frame, config.Title)
end

----------------------------------------------------
-- KEYBIND
-- Tab:Keybind(titolo, tasto, callback, changedCallback)
--  * Callback(tasto) -> quando il tasto viene premuto
--  * Changed(tasto)  -> quando l'utente assegna un nuovo tasto
-- Esc annulla, Backspace rimuove il tasto
----------------------------------------------------
function Elements.Keybind(tab, ...)
	local config = Parse({ ... }, { "Title", "Default", "Callback", "Changed", "Description" })
	local HEIGHT = 38

	local function ToKey(value)
		if typeof(value) == "EnumItem" then return value end
		if type(value) == "string" then
			local ok, key = pcall(function()
				return Enum.KeyCode[value]
			end)
			if ok then return key end
		end
		return nil
	end

	local current = ToKey(config.Default)
	local waiting = false

	local frame, header = Base(tab, config, HEIGHT, 110)
	Hoverable(frame)

	local pill = Create("TextButton", {
		Name = "Key",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = RightPosition(HEIGHT),
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		AutoButtonColor = false,
		Font = Theme.BoldFont,
		TextSize = 12,
		Text = "",
		Parent = header,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Accent" },
	})
	Utils.Corner(pill, UDim.new(0, 6))
	local stroke = Utils.Stroke(pill, "Stroke", 1)
	Utils.Padding(pill, 0, 12, 0, 12)

	local object = { Type = "Keybind", Flag = config.Flag, Value = current }

	local function Render()
		pill.Text = waiting and "..." or (current and current.Name or "None")
		Utils.Tween(stroke, { Color = waiting and Theme.Colors.Accent or Theme.Colors.Stroke }, FAST)
	end

	Render()

	pill.Activated:Connect(function()
		waiting = true
		Render()
	end)

	Utils.Connect(UserInputService.InputBegan, function(input, gameProcessed)
		if waiting then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				waiting = false
				if input.KeyCode == Enum.KeyCode.Escape then
					Render()
					return
				elseif input.KeyCode == Enum.KeyCode.Backspace then
					current = nil
				else
					current = input.KeyCode
				end
				object.Value = current
				Render()
				if config.Changed then
					task.spawn(config.Changed, current)
				end
			end
			return
		end

		if gameProcessed then return end
		if current and input.KeyCode == current and config.Callback then
			task.spawn(config.Callback, current)
		end
	end)

	function object:Set(key)
		current = ToKey(key)
		object.Value = current
		waiting = false
		Render()
		if config.Changed then
			task.spawn(config.Changed, current)
		end
	end

	function object:Get() return current end

	return Finish(tab, object, frame, config.Title)
end

----------------------------------------------------
-- COLOR PICKER (nuovo)
-- Tab:ColorPicker(titolo, Color3, callback)
----------------------------------------------------
function Elements.ColorPicker(tab, ...)
	local config = Parse({ ... }, { "Title", "Default", "Callback", "Description" })
	local HEIGHT = 38
	local PANEL_HEIGHT = 154

	local color = typeof(config.Default) == "Color3" and config.Default or Color3.fromRGB(255, 255, 255)
	local hue, saturation, brightness = color:ToHSV()
	local opened = false

	local frame, header = Base(tab, config, HEIGHT, 60)
	local click = ClickArea(header)
	Hoverable(frame, click)

	local swatch = Create("Frame", {
		Name = "Swatch",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = RightPosition(HEIGHT),
		Size = UDim2.fromOffset(42, 22),
		BackgroundColor3 = color,
		Parent = header,
	})
	Utils.Corner(swatch, UDim.new(0, 6))
	Utils.Stroke(swatch, "Stroke", 1)

	local body = Create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Size = UDim2.new(1, 0, 0, 0),
		LayoutOrder = 2,
		Parent = frame,
	})

	-- Quadrato saturazione / luminosità
	local svBox = Create("TextButton", {
		Name = "SV",
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -62, 0, 110),
		BackgroundColor3 = Color3.fromHSV(hue, 1, 1),
		Parent = body,
	})
	Utils.Corner(svBox, UDim.new(0, 6))

	local whiteLayer = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = svBox,
	})
	Utils.Corner(whiteLayer, UDim.new(0, 6))
	Create("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = whiteLayer })

	local blackLayer = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		Parent = svBox,
	})
	Utils.Corner(blackLayer, UDim.new(0, 6))
	Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = blackLayer })

	local svCursor = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		Parent = svBox,
	})
	Utils.Corner(svCursor, UDim.new(1, 0))
	Utils.Stroke(svCursor, Color3.new(1, 1, 1), 2)

	-- Barra della tonalità
	local hueBar = Create("TextButton", {
		Name = "Hue",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 0),
		Size = UDim2.fromOffset(18, 110),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = body,
	})
	Utils.Corner(hueBar, UDim.new(0, 6))

	local keypoints = {}
	for index = 0, 6 do
		table.insert(keypoints, ColorSequenceKeypoint.new(index / 6, Color3.fromHSV(index / 6, 1, 1)))
	end
	Create("UIGradient", { Rotation = 90, Color = ColorSequence.new(keypoints), Parent = hueBar })

	local hueCursor = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(1, 6, 0, 4),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = hueBar,
	})
	Utils.Corner(hueCursor, UDim.new(1, 0))
	Utils.Stroke(hueCursor, Color3.new(0, 0, 0), 1, 0.5)

	local hexBox = Create("TextBox", {
		Name = "Hex",
		Position = UDim2.fromOffset(14, 118),
		Size = UDim2.fromOffset(92, 24),
		Font = Theme.BoldFont,
		TextSize = 12,
		Text = "",
		ClearTextOnFocus = false,
		Parent = body,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Text" },
	})
	Utils.Corner(hexBox, UDim.new(0, 6))
	Utils.Stroke(hexBox, "Stroke", 1)

	local rgbLabel = Text({
		Position = UDim2.fromOffset(116, 118),
		Size = UDim2.new(1, -130, 0, 24),
		TextSize = 12,
		Parent = body,
		Theme = { TextColor3 = "TextDark" },
	})

	local object = { Type = "ColorPicker", Flag = config.Flag, Value = color }

	local function Render()
		color = Color3.fromHSV(hue, saturation, brightness)
		object.Value = color
		svBox.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		svCursor.Position = UDim2.fromScale(saturation, 1 - brightness)
		hueCursor.Position = UDim2.fromScale(0.5, hue)
		swatch.BackgroundColor3 = color
		if not hexBox:IsFocused() then
			hexBox.Text = Utils.ToHex(color)
		end
		rgbLabel.Text = string.format(
			"RGB  %d, %d, %d",
			math.floor(color.R * 255 + 0.5),
			math.floor(color.G * 255 + 0.5),
			math.floor(color.B * 255 + 0.5)
		)
	end

	local function Changed()
		Render()
		if config.Callback then
			task.spawn(config.Callback, color)
		end
	end

	Render()

	local mode = nil

	local function UpdateFrom(position)
		if mode == "sv" then
			saturation = math.clamp((position.X - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
			brightness = 1 - math.clamp((position.Y - svBox.AbsolutePosition.Y) / math.max(svBox.AbsoluteSize.Y, 1), 0, 1)
		elseif mode == "hue" then
			hue = math.clamp((position.Y - hueBar.AbsolutePosition.Y) / math.max(hueBar.AbsoluteSize.Y, 1), 0, 1)
		end
		Changed()
	end

	svBox.InputBegan:Connect(function(input)
		if Utils.IsPointer(input) then
			mode = "sv"
			UpdateFrom(input.Position)
		end
	end)

	hueBar.InputBegan:Connect(function(input)
		if Utils.IsPointer(input) then
			mode = "hue"
			UpdateFrom(input.Position)
		end
	end)

	Utils.Connect(UserInputService.InputChanged, function(input)
		if mode and Utils.IsMove(input) then
			UpdateFrom(input.Position)
		end
	end)

	Utils.Connect(UserInputService.InputEnded, function(input)
		if Utils.IsPointer(input) then
			mode = nil
		end
	end)

	hexBox.FocusLost:Connect(function()
		local parsed = Utils.FromHex(hexBox.Text)
		if parsed then
			hue, saturation, brightness = parsed:ToHSV()
			Changed()
		else
			Render()
		end
	end)

	click.Activated:Connect(function()
		opened = not opened
		Utils.Tween(body, { Size = UDim2.new(1, 0, 0, opened and PANEL_HEIGHT or 0) }, SMOOTH)
	end)

	function object:Set(newColor)
		if typeof(newColor) == "string" then
			newColor = Utils.FromHex(newColor)
		end
		if typeof(newColor) ~= "Color3" then return end
		hue, saturation, brightness = newColor:ToHSV()
		Changed()
	end

	function object:Get() return color end

	return Finish(tab, object, frame, config.Title)
end

Elements.Colorpicker = Elements.ColorPicker

----------------------------------------------------
-- DISCORD INVITE (nuovo)
-- Tab:Discord({ Title = "Scorpion X", Description = "Unisciti al server!", Invite = "discord.gg/xxxx", Icon = "assetid" })
----------------------------------------------------
function Elements.Discord(tab, ...)
	local config = Parse({ ... }, { "Title", "Invite", "Description", "Icon" })

	local invite = tostring(config.Invite or "")
	local link = invite
	if not link:find("discord") then
		link = "https://discord.gg/" .. link
	elseif not link:find("^https?://") then
		link = "https://" .. link
	end

	local frame = Create("Frame", {
		Name = "Discord",
		Size = UDim2.new(1, 0, 0, 66),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = PageOf(tab),
	})
	Utils.Corner(frame, UDim.new(0, 8))
	Utils.Stroke(frame, "Stroke", 1)
	Utils.ThemeGradient(frame, { "ElementHover", "Element" }, 0)

	-- Barra laterale colore Discord
	local stripe = Create("Frame", {
		Size = UDim2.new(0, 3, 1, -20),
		Position = UDim2.fromOffset(0, 10),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(88, 101, 242),
		Parent = frame,
	})
	Utils.Corner(stripe, UDim.new(1, 0))

	local iconId = config.Icon and tostring(config.Icon):match("%d+")
	local icon
	if iconId then
		icon = Create("ImageLabel", {
			Image = "rbxassetid://" .. iconId,
			ScaleType = Enum.ScaleType.Fit,
		})
	else
		icon = Create("TextLabel", {
			Font = Theme.BoldFont,
			TextSize = 20,
			Text = "💬",
			TextColor3 = Color3.new(1, 1, 1),
		})
	end
	icon.AnchorPoint = Vector2.new(0, 0.5)
	icon.Position = UDim2.new(0, 14, 0.5, 0)
	icon.Size = UDim2.fromOffset(42, 42)
	icon.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
	icon.Parent = frame
	Utils.Corner(icon, UDim.new(0, 10))

	Text({
		Position = UDim2.fromOffset(66, 13),
		Size = UDim2.new(1, -170, 0, 18),
		Font = Theme.BoldFont,
		TextSize = 14,
		Text = tostring(config.Title or "Discord"),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = frame,
	})

	Text({
		Position = UDim2.fromOffset(66, 33),
		Size = UDim2.new(1, -170, 0, 16),
		TextSize = 11,
		Text = tostring(config.Description or invite),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = frame,
		Theme = { TextColor3 = "TextDark" },
	})

	local join = Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(88, 30),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(88, 101, 242),
		Font = Theme.BoldFont,
		TextSize = 12,
		TextColor3 = Color3.new(1, 1, 1),
		Text = "Unisciti",
		Parent = frame,
	})
	Utils.Corner(join, UDim.new(0, 8))
	Utils.Ripple(join)

	join.MouseEnter:Connect(function()
		Utils.Tween(join, { BackgroundColor3 = Color3.fromRGB(110, 122, 255) }, FAST)
	end)
	join.MouseLeave:Connect(function()
		Utils.Tween(join, { BackgroundColor3 = Color3.fromRGB(88, 101, 242) }, FAST)
	end)

	local busy = false
	join.Activated:Connect(function()
		if busy then return end
		busy = true

		local copied = false
		if setclipboard then
			copied = pcall(setclipboard, link)
		end

		join.Text = copied and "Copiato!" or "Link: vedi F9"
		if not copied then
			print("[ScorpioX] Discord: " .. link)
		end

		local window = type(tab) == "table" and rawget(tab, "Window")
		if window and copied then
			window:Notify({ Title = "Discord", Content = "Link copiato negli appunti!", Type = "Success", Duration = 3 })
		end

		task.delay(2, function()
			join.Text = "Unisciti"
			busy = false
		end)
	end)

	return Finish(tab, { Type = "Discord", Link = link }, frame, config.Title)
end

return Elements
