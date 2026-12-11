--==============================================================================
-- ScorpioX - Elements/Dropdown
-- Menu a tendina con ricerca e multi-selezione
--==============================================================================

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Base = Modules.ElementBase
local Create = Utils.Create

local Parse, PageOf, Text, Finish = Base.Parse, Base.PageOf, Base.Text, Base.Finish
local Container, Hoverable, ClickArea, RightPosition = Base.Container, Base.Hoverable, Base.ClickArea, Base.RightPosition
local FAST, SMOOTH = Base.FAST, Base.SMOOTH

----------------------------------------------------
-- DROPDOWN
-- Tab:Dropdown(titolo, opzioni, callback, multi)
-- Tab:Dropdown({ Title, Options, Default, Multi, Callback, Flag, Search })
--  * selezione singola -> callback(stringa)
--  * multi-selezione   -> callback({ tabella })
----------------------------------------------------
return function(tab, ...)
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

	local frame, header = Container(tab, config, HEIGHT, 170)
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
