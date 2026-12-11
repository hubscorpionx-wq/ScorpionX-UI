--==============================================================================
-- ScorpioX - Elements/ColorPicker
-- Selettore di colore HSV con codice HEX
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
-- COLOR PICKER (nuovo)
-- Tab:ColorPicker(titolo, Color3, callback)
----------------------------------------------------
return function(tab, ...)
	local config = Parse({ ... }, { "Title", "Default", "Callback", "Description" })
	local HEIGHT = 38
	local PANEL_HEIGHT = 154

	local color = typeof(config.Default) == "Color3" and config.Default or Color3.fromRGB(255, 255, 255)
	local hue, saturation, brightness = color:ToHSV()
	local opened = false

	local frame, header = Container(tab, config, HEIGHT, 60)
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
