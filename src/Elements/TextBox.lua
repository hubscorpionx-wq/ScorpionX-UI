--==============================================================================
-- ScorpioX - Elements/TextBox
-- Campo di testo (anche solo numeri)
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
-- TEXTBOX
-- Opzioni extra: Default, Numeric, ClearOnFocus
----------------------------------------------------
return function(tab, ...)
	local config = Parse({ ... }, { "Title", "Placeholder", "Callback", "Description" })
	local HEIGHT = 38

	local frame, header = Container(tab, config, HEIGHT, 160)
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
