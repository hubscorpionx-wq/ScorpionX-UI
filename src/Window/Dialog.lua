--==============================================================================
-- ScorpioX - Dialog
-- Finestre di conferma
--==============================================================================

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Create = Utils.Create

return function(Window)

----------------------------------------------------
-- DIALOGO
-- Window:Dialog({ Title, Content, Buttons = { { Title, Callback, Primary } } })
----------------------------------------------------
function Window:Dialog(config)
	config = config or {}
	if not self.Main then return end

	local overlay = Create("TextButton", {
		Name = "Dialog",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		Parent = self.Main,
	})

	local card = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(330, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = overlay,
		Theme = { BackgroundColor3 = "Secondary" },
	})
	Utils.Corner(card, UDim.new(0, 12))
	Utils.Stroke(card, "Stroke", 1)
	Utils.Padding(card, 18)
	Utils.List(card, 10)
	local cardScale = Create("UIScale", { Scale = 0.85, Parent = card })

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 20),
		Font = Theme.BoldFont,
		TextSize = 16,
		Text = tostring(config.Title or "Conferma"),
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
		Parent = card,
		Theme = { TextColor3 = "Text" },
	})

	if config.Content and config.Content ~= "" then
		Create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Font = Theme.Font,
			TextSize = 13,
			TextWrapped = true,
			Text = tostring(config.Content),
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
			Parent = card,
			Theme = { TextColor3 = "TextDark" },
		})
	end

	local row = Create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 34),
		LayoutOrder = 3,
		Parent = card,
	})
	Utils.List(row, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	local closed = false
	local function Close()
		if closed then return end
		closed = true
		Utils.Tween(overlay, { BackgroundTransparency = 1 }, Utils.FastTween)
		Utils.Tween(cardScale, { Scale = 0.85 }, Utils.FastTween)
		task.delay(0.16, function()
			overlay:Destroy()
		end)
	end

	local buttons = config.Buttons or { { Title = "OK" } }
	for index, info in ipairs(buttons) do
		local primary = info.Primary
		if primary == nil then
			primary = index == #buttons
		end

		local button = Create("TextButton", {
			AutoButtonColor = false,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			Font = Theme.SemiBoldFont,
			TextSize = 13,
			Text = tostring(info.Title or "OK"),
			LayoutOrder = index,
			Parent = row,
			Theme = {
				BackgroundColor3 = primary and "Accent" or "Element",
				TextColor3 = primary and "AccentText" or "Text",
			},
		})
		Utils.Corner(button, UDim.new(0, 8))
		Utils.Padding(button, 0, 16, 0, 16)
		if not primary then
			Utils.Stroke(button, "Stroke", 1)
		end

		button.Activated:Connect(function()
			Close()
			if info.Callback then
				task.spawn(info.Callback)
			end
		end)
	end

	Utils.Tween(overlay, { BackgroundTransparency = 0.45 }, Utils.FastTween)
	Utils.Tween(cardScale, { Scale = 1 }, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out))

	return { Close = Close }
end

function Window:PromptClose()
	local keyName = self.ToggleKey and self.ToggleKey.Name or "il pulsante flottante"
	self:Dialog({
		Title = "Chiudere l'interfaccia?",
		Content = "Puoi nasconderla (riaprila con " .. keyName .. ") oppure chiuderla definitivamente.",
		Buttons = {
			{ Title = "Annulla" },
			{ Title = "Nascondi", Callback = function() self:SetVisible(false) end },
			{ Title = "Chiudi", Primary = true, Callback = function() self:Destroy() end },
		},
	})
end


end
