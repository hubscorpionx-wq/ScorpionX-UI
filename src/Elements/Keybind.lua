--==============================================================================
-- ScorpioX - Elements/Keybind
-- Assegnazione di un tasto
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
-- KEYBIND
-- Tab:Keybind(titolo, tasto, callback, changedCallback)
--  * Callback(tasto) -> quando il tasto viene premuto
--  * Changed(tasto)  -> quando l'utente assegna un nuovo tasto
-- Esc annulla, Backspace rimuove il tasto
----------------------------------------------------
return function(tab, ...)
	local config = Parse({ ... }, { "Title", "Default", "Callback", "Changed", "Description" })
	local HEIGHT = 38

	local function ToKey(value)
		if typeof(value) == "EnumItem" then return value end
		if type(value) == "string" then
			local ok, key = pcall(function()
				return Enum.KeyCode[value]
			end)
			if ok then return key end
		end
		return nil
	end

	local current = ToKey(config.Default)
	local waiting = false

	local frame, header = Container(tab, config, HEIGHT, 110)
	Hoverable(frame)

	local pill = Create("TextButton", {
		Name = "Key",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = RightPosition(HEIGHT),
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		AutoButtonColor = false,
		Font = Theme.BoldFont,
		TextSize = 12,
		Text = "",
		Parent = header,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Accent" },
	})
	Utils.Corner(pill, UDim.new(0, 6))
	local stroke = Utils.Stroke(pill, "Stroke", 1)
	Utils.Padding(pill, 0, 12, 0, 12)

	local object = { Type = "Keybind", Flag = config.Flag, Value = current }

	local function Render()
		pill.Text = waiting and "..." or (current and current.Name or "None")
		Utils.Tween(stroke, { Color = waiting and Theme.Colors.Accent or Theme.Colors.Stroke }, FAST)
	end

	Render()

	pill.Activated:Connect(function()
		waiting = true
		Render()
	end)

	Utils.Connect(UserInputService.InputBegan, function(input, gameProcessed)
		if waiting then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				waiting = false
				if input.KeyCode == Enum.KeyCode.Escape then
					Render()
					return
				elseif input.KeyCode == Enum.KeyCode.Backspace then
					current = nil
				else
					current = input.KeyCode
				end
				object.Value = current
				Render()
				if config.Changed then
					task.spawn(config.Changed, current)
				end
			end
			return
		end

		if gameProcessed then return end
		if current and input.KeyCode == current and config.Callback then
			task.spawn(config.Callback, current)
		end
	end)

	function object:Set(key)
		current = ToKey(key)
		object.Value = current
		waiting = false
		Render()
		if config.Changed then
			task.spawn(config.Changed, current)
		end
	end

	function object:Get() return current end

	return Finish(tab, object, frame, config.Title)
end
