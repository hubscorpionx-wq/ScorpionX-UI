--==============================================================================
-- ScorpioX - Elements/Separator
-- Linea divisoria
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
-- SEPARATOR
----------------------------------------------------
return function(tab)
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
