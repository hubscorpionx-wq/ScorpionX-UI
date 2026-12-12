--==============================================================================
-- ScorpioX - Window/Intro
-- Schermata di caricamento animata: icona con bordo luminoso, titolo che si
-- scrive da solo, barra con percentuale e messaggi di stato.
--==============================================================================

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Icon = Modules.Icon
local Create = Utils.Create

return function(Window)

	function Window:PlayIntro(title, subtitle)
		if not self.Gui then return end

		title = string.upper(tostring(title or ""))

		-- CanvasGroup per poter far sfumare tutto insieme
		local group = Create("CanvasGroup", {
			Name = "Intro",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(310, 200),
			GroupTransparency = 1,
			BackgroundTransparency = 1,
			Parent = self.Gui,
		})
		local scale = Create("UIScale", { Scale = self.CurrentScale * 0.9, Parent = group })

		-- Scheda interna (lascia spazio al bordo luminoso)
		local card = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -8, 1, -8),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Parent = group,
		})
		Utils.Corner(card, UDim.new(0, 16))
		Utils.ThemeGradient(card, { "Secondary", "Background" }, 90)
		Utils.GlowStroke(card, 2, 140)

		local icon = Icon.Create({
			Size = 64,
			Image = self.IconId,
			UseLogo = self.UseLogo,
			Text = title:sub(1, 2),
			Tint = self.IconTint,
			SpinSpeed = 200,
			Parent = card,
		})
		icon.AnchorPoint = Vector2.new(0.5, 0)
		icon.Position = UDim2.new(0.5, 0, 0, 22)
		local iconScale = Create("UIScale", { Scale = 0.4, Parent = icon })

		local titleLabel = Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 98),
			Size = UDim2.new(1, 0, 0, 22),
			Font = Theme.BoldFont,
			TextSize = 18,
			Text = "",
			TextColor3 = Color3.new(1, 1, 1),
			Parent = card,
		})
		Utils.ThemeGradient(titleLabel, { "Text", "Accent", "Text" }, 0)

		local status = Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 124),
			Size = UDim2.new(1, 0, 0, 14),
			Font = Theme.Font,
			TextSize = 11,
			Text = tostring(subtitle or "Caricamento..."),
			Parent = card,
			Theme = { TextColor3 = "TextDark" },
		})

		local bar = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 152),
			Size = UDim2.new(1, -70, 0, 5),
			BorderSizePixel = 0,
			Parent = card,
			Theme = { BackgroundColor3 = "Field" },
		})
		Utils.Corner(bar, UDim.new(1, 0))

		local fill = Create("Frame", {
			Size = UDim2.fromScale(0, 1),
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.new(1, 1, 1),
			Parent = bar,
		})
		Utils.Corner(fill, UDim.new(1, 0))
		Utils.AccentGradient(fill)

		local percent = Create("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 162),
			Size = UDim2.fromOffset(60, 14),
			Font = Theme.BoldFont,
			TextSize = 10,
			Text = "0%",
			Parent = card,
			Theme = { TextColor3 = "Accent" },
		})

		-- Entrata
		Utils.Tween(group, { GroupTransparency = 0 }, TweenInfo.new(0.3))
		Utils.Tween(scale, { Scale = self.CurrentScale }, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
		Utils.Tween(iconScale, { Scale = 1 }, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
		task.wait(0.3)

		-- Titolo che si scrive lettera per lettera
		for index = 1, #title do
			titleLabel.Text = title:sub(1, index)
			task.wait(0.03)
		end

		-- Barra di caricamento con stati
		local steps = {
			{ 0.35, "Caricamento tema..." },
			{ 0.7, "Creazione interfaccia..." },
			{ 1, "Pronto!" },
		}

		local current = 0
		for _, step in ipairs(steps) do
			local target, text = step[1], step[2]
			status.Text = text
			Utils.Tween(fill, { Size = UDim2.fromScale(target, 1) }, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))

			local from = current
			for i = 1, 8 do
				percent.Text = math.floor((from + (target - from) * (i / 8)) * 100 + 0.5) .. "%"
				task.wait(0.04)
			end
			current = target
			task.wait(0.08)
		end

		task.wait(0.2)

		-- Uscita
		Utils.Tween(group, { GroupTransparency = 1 }, TweenInfo.new(0.25))
		Utils.Tween(scale, { Scale = self.CurrentScale * 1.08 }, TweenInfo.new(0.25))
		task.wait(0.27)

		group:Destroy()
	end

end
