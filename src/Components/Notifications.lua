--==============================================================================
-- ScorpioX Notifications v2
-- Window:Notify("Titolo", "Messaggio", 4, "Success")
-- Window:Notify({ Title = "...", Content = "...", Duration = 4, Type = "Info" | "Success" | "Warning" | "Error" })
--==============================================================================

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Create = Utils.Create

local Notifications = {}

local TYPES = {
	Info = { Color = "Info", Text = "i" },
	Success = { Color = "Success", Glyph = "check" },
	Warning = { Color = "Warning", Text = "!" },
	Error = { Color = "Error", Glyph = "x" },
	Accent = { Color = "Accent", Glyph = "dot" },
}

local counter = 0

local function GetHolder(parent)
	local holder = parent:FindFirstChild("ScorpioXNotifications")
	if holder then
		return holder
	end

	holder = Create("Frame", {
		Name = "ScorpioXNotifications",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.new(0, 310, 1, -32),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	Utils.List(holder, 8, nil, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)

	return holder
end

function Notifications.Notify(parent, title, text, duration, kind)
	local config
	if type(title) == "table" then
		config = title
	else
		config = { Title = title, Content = text, Duration = duration, Type = kind }
	end

	local info = TYPES[config.Type or "Accent"] or TYPES.Accent
	local lifetime = tonumber(config.Duration) or 4

	counter = counter + 1

	local holder = GetHolder(parent)

	local wrapper = Create("Frame", {
		Name = "Notification",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = counter,
		Parent = holder,
	})

	local card = Create("TextButton", {
		Name = "Card",
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromOffset(340, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = wrapper,
		Theme = { BackgroundColor3 = "Secondary" },
	})
	Utils.Corner(card, UDim.new(0, 10))
	Utils.Stroke(card, "Stroke", 1)

	local iconCircle = Create("Frame", {
		Name = "Icon",
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(26, 26),
		BackgroundTransparency = 0.8,
		Parent = card,
		Theme = { BackgroundColor3 = info.Color },
	})
	Utils.Corner(iconCircle, UDim.new(1, 0))

	if info.Glyph then
		-- Simbolo disegnato con linee (sempre visibile, qualsiasi font)
		local glyph = Utils.Glyph(info.Glyph, 12, info.Color)
		glyph.AnchorPoint = Vector2.new(0.5, 0.5)
		glyph.Position = UDim2.fromScale(0.5, 0.5)
		glyph.Parent = iconCircle
	else
		Create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Font = Theme.BoldFont,
			TextSize = 14,
			Text = info.Text,
			Parent = iconCircle,
			Theme = { TextColor3 = info.Color },
		})
	end

	local content = Create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(50, 0),
		Size = UDim2.new(1, -62, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = card,
	})
	Utils.Padding(content, 13, 0, 18, 0)
	Utils.List(content, 3)

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Font = Theme.BoldFont,
		TextSize = 13,
		TextWrapped = true,
		Text = tostring(config.Title or "Notifica"),
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
		Parent = content,
		Theme = { TextColor3 = "Text" },
	})

	local message = config.Content or config.Text or ""
	if message ~= "" then
		Create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Font = Theme.Font,
			TextSize = 12,
			TextWrapped = true,
			Text = tostring(message),
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
			Parent = content,
			Theme = { TextColor3 = "TextDark" },
		})
	end

	local progress = Create("Frame", {
		Name = "Progress",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 12, 1, -6),
		Size = UDim2.new(1, -24, 0, 2),
		BorderSizePixel = 0,
		Parent = card,
		Theme = { BackgroundColor3 = info.Color },
	})
	Utils.Corner(progress, UDim.new(1, 0))

	local dismissed = false
	local function Dismiss()
		if dismissed then return end
		dismissed = true
		local tween = Utils.Tween(card, { Position = UDim2.fromOffset(340, 0) }, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In))
		tween.Completed:Connect(function()
			wrapper:Destroy()
		end)
	end

	card.Activated:Connect(Dismiss)

	Utils.Tween(card, { Position = UDim2.fromOffset(0, 0) }, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))
	Utils.Tween(progress, { Size = UDim2.new(0, 0, 0, 2) }, TweenInfo.new(lifetime, Enum.EasingStyle.Linear))

	task.delay(lifetime, Dismiss)

	return { Dismiss = Dismiss }
end

return Notifications
