--==============================================================================
-- ScorpioX - Elements/Slider
-- Cursore con valore modificabile, decimali e suffisso
--==============================================================================
local UserInputService = game:GetService("UserInputService")

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Base = Modules.ElementBase
local Create = Utils.Create

local Parse, PageOf, Text, Finish = Base.Parse, Base.PageOf, Base.Text, Base.Finish
local Container, Hoverable, ClickArea, RightPosition = Base.Container, Base.Hoverable, Base.ClickArea, Base.RightPosition
local FAST, SMOOTH = Base.FAST, Base.SMOOTH

----------------------------------------------------
-- SLIDER
-- Opzioni extra: Step (es. 0.1), Suffix (es. "%")
----------------------------------------------------
return function(tab, ...)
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

	local frame, header = Container(tab, config, HEIGHT, 72)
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
