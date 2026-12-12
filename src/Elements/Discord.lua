--==============================================================================
-- ScorpioX - Elements/Discord
-- Scheda invito Discord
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
-- DISCORD INVITE (nuovo)
-- Tab:Discord({ Title = "Scorpion X", Description = "Unisciti al server!", Invite = "discord.gg/xxxx", Icon = "assetid" })
----------------------------------------------------
return function(tab, ...)
	local config = Parse({ ... }, { "Title", "Invite", "Description", "Icon" })

	local invite = tostring(config.Invite or "")
	local link = invite
	if not link:find("discord") then
		link = "https://discord.gg/" .. link
	elseif not link:find("^https?://") then
		link = "https://" .. link
	end

	local frame = Create("Frame", {
		Name = "Discord",
		Size = UDim2.new(1, 0, 0, 66),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = PageOf(tab),
	})
	Utils.Corner(frame, UDim.new(0, 8))
	Utils.Stroke(frame, "Stroke", 1)
	Utils.ThemeGradient(frame, { "ElementHover", "Element" }, 0)

	-- Barra laterale colore Discord
	local stripe = Create("Frame", {
		Size = UDim2.new(0, 3, 1, -20),
		Position = UDim2.fromOffset(0, 10),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(88, 101, 242),
		Parent = frame,
	})
	Utils.Corner(stripe, UDim.new(1, 0))

	local iconId = config.Icon and tostring(config.Icon):match("%d+")
	local icon
	if iconId then
		icon = Create("ImageLabel", {
			Image = "rbxassetid://" .. iconId,
			ScaleType = Enum.ScaleType.Fit,
		})
	else
		-- Icona "messaggio" bianca su sfondo Discord
		icon = Create("Frame", {})
		local glyph = Create("ImageLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.6, 0.6),
			ImageColor3 = Color3.new(1, 1, 1),
			Parent = icon,
		})
		Modules.Icons.Apply(glyph, "message-circle")
	end
	icon.AnchorPoint = Vector2.new(0, 0.5)
	icon.Position = UDim2.new(0, 14, 0.5, 0)
	icon.Size = UDim2.fromOffset(42, 42)
	icon.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
	icon.Parent = frame
	Utils.Corner(icon, UDim.new(0, 10))

	Text({
		Position = UDim2.fromOffset(66, 13),
		Size = UDim2.new(1, -170, 0, 18),
		Font = Theme.BoldFont,
		TextSize = 14,
		Text = tostring(config.Title or "Discord"),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = frame,
	})

	Text({
		Position = UDim2.fromOffset(66, 33),
		Size = UDim2.new(1, -170, 0, 16),
		TextSize = 11,
		Text = tostring(config.Description or invite),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = frame,
		Theme = { TextColor3 = "TextDark" },
	})

	local join = Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(88, 30),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(88, 101, 242),
		Font = Theme.BoldFont,
		TextSize = 12,
		TextColor3 = Color3.new(1, 1, 1),
		Text = "Unisciti",
		Parent = frame,
	})
	Utils.Corner(join, UDim.new(0, 8))
	Utils.Ripple(join)

	join.MouseEnter:Connect(function()
		Utils.Tween(join, { BackgroundColor3 = Color3.fromRGB(110, 122, 255) }, FAST)
	end)
	join.MouseLeave:Connect(function()
		Utils.Tween(join, { BackgroundColor3 = Color3.fromRGB(88, 101, 242) }, FAST)
	end)

	local busy = false
	join.Activated:Connect(function()
		if busy then return end
		busy = true

		local copied = false
		if setclipboard then
			copied = pcall(setclipboard, link)
		end

		join.Text = copied and "Copiato!" or "Link: vedi F9"
		if not copied then
			print("[ScorpioX] Discord: " .. link)
		end

		local window = type(tab) == "table" and rawget(tab, "Window")
		if window and copied then
			window:Notify({ Title = "Discord", Content = "Link copiato negli appunti!", Type = "Success", Duration = 3 })
		end

		task.delay(2, function()
			join.Text = "Unisciti"
			busy = false
		end)
	end)

	return Finish(tab, { Type = "Discord", Link = link }, frame, config.Title)
end
