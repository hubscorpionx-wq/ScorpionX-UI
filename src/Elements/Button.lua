--==============================================================================
-- ScorpioX - Elements/Button
-- Pulsante con effetto ripple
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
-- BUTTON
----------------------------------------------------
return function(tab, ...)
	local config = Parse({ ... }, { "Title", "Callback", "Description" })
	local HEIGHT = 36

	local frame, header, title = Container(tab, config, HEIGHT, 24)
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
