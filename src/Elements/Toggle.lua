--==============================================================================
-- ScorpioX - Elements/Toggle
-- Interruttore on/off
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
-- TOGGLE
----------------------------------------------------
return function(tab, ...)
	local config = Parse({ ... }, { "Title", "Default", "Callback", "Description" })
	local HEIGHT = 38

	local frame, header = Container(tab, config, HEIGHT, 46)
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
