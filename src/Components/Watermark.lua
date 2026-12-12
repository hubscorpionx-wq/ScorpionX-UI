--==============================================================================
-- ScorpioX - Components/Watermark
-- Piccola barra trascinabile: icona | titolo | FPS | Ping | ora
--==============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Icon = Modules.Icon
local Create = Utils.Create

local Watermark = {}

-- options = { Title, Image, Tint, Text }
function Watermark.Create(parent, options)
	options = options or {}

	local bar = Create("Frame", {
		Name = "Watermark",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = parent,
	})
	Utils.Corner(bar, UDim.new(0, 8))
	Utils.ThemeGradient(bar, { "Secondary", "Background" }, 90)
	Utils.GlowStroke(bar, 1.2, 80)
	Utils.Padding(bar, 0, 10, 0, 6)
	Utils.List(bar, 8, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)

	Icon.Create({
		Size = 20,
		Image = options.Image,
		UseLogo = options.UseLogo,
		Text = options.Text or "SX",
		Tint = options.Tint,
		Glow = false,
		LayoutOrder = 1,
		Parent = bar,
	})

	local order = 1
	local function Label(text, themeKey, bold)
		order = order + 1
		return Create("TextLabel", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1),
			Font = bold and Theme.BoldFont or Theme.SemiBoldFont,
			TextSize = 12,
			Text = text,
			LayoutOrder = order,
			Parent = bar,
			Theme = { TextColor3 = themeKey },
		})
	end

	local function Dot()
		order = order + 1
		local dot = Create("Frame", {
			Size = UDim2.fromOffset(4, 4),
			BorderSizePixel = 0,
			LayoutOrder = order,
			Parent = bar,
			Theme = { BackgroundColor3 = "Accent" },
		})
		Utils.Corner(dot, UDim.new(1, 0))
	end

	local titleLabel = Label(string.upper(tostring(options.Title or "SCORPIO X")), "Text", true)
	Dot()
	local fpsLabel = Label("60 FPS", "TextDark")
	Dot()
	local pingLabel = Label("0 ms", "TextDark")
	Dot()
	local timeLabel = Label("00:00", "TextDark")

	-- Aggiornamento valori
	local frames, elapsed = 0, 0
	local player = Players.LocalPlayer

	Utils.Connect(RunService.RenderStepped, function(deltaTime)
		frames = frames + 1
		elapsed = elapsed + deltaTime

		if elapsed >= 0.5 then
			fpsLabel.Text = math.floor(frames / elapsed + 0.5) .. " FPS"
			frames, elapsed = 0, 0

			local ok, ping = pcall(function()
				return player:GetNetworkPing() * 1000
			end)
			if ok and ping then
				pingLabel.Text = math.floor(ping + 0.5) .. " ms"
			end

			timeLabel.Text = os.date("%H:%M")
		end
	end)

	Utils.MakeDraggable(bar)

	local object = { Instance = bar }

	function object:SetVisible(visible)
		bar.Visible = visible == true
	end

	function object:SetTitle(text)
		titleLabel.Text = string.upper(tostring(text))
	end

	return object
end

return Watermark
