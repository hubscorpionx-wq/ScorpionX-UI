--==============================================================================
-- ScorpioX - Elements/Section
-- Titolo di sezione con linea sfumata
--==============================================================================
local TextService = game:GetService("TextService")

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Base = Modules.ElementBase
local Create = Utils.Create

local Parse, PageOf, Text, Finish = Base.Parse, Base.PageOf, Base.Text, Base.Finish
local Container, Hoverable, ClickArea, RightPosition = Base.Container, Base.Hoverable, Base.ClickArea, Base.RightPosition
local FAST, SMOOTH = Base.FAST, Base.SMOOTH

----------------------------------------------------
-- SECTION
----------------------------------------------------
return function(tab, ...)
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
