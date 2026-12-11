--==============================================================================
-- ScorpioX - Elements/Label
-- Testo semplice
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
-- LABEL
----------------------------------------------------
return function(tab, ...)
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
