--==============================================================================
-- ScorpioX - Elements/Paragraph
-- Titolo + testo lungo che va a capo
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
-- PARAGRAPH
----------------------------------------------------
return function(tab, ...)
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
