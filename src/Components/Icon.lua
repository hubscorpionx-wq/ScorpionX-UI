--==============================================================================
-- ScorpioX - Components/Icon
-- Icona del menu che segue il tema:
--  * bordo luminoso animato con i colori del tema
--  * sfondo sfumato del tema
--  * Tint = true colora l'immagine con il colore Accent
--    (funziona al meglio con un logo bianco/monocromatico)
--  * senza immagine: monogramma con sfumatura Accent -> Accent2
--==============================================================================

local TweenService = game:GetService("TweenService")

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Icons = Modules.Icons
local Create = Utils.Create

local Icon = {}

-- options = { Size, Image, Text, Tint, Glow, Radius, Button, Parent, Name, UseLogo }
-- Senza Image viene usato il logo Scorpion X, colorato con il tema.
function Icon.Create(options)
	options = options or {}

	local size = options.Size or 28
	local radius = options.Radius or UDim.new(0, math.floor(size * 0.28))
	local imageId = options.Image and tostring(options.Image):match("%d+")
	local tint = options.Tint

	local holder = Create(options.Button and "TextButton" or "Frame", {
		Name = options.Name or "Icon",
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		LayoutOrder = options.LayoutOrder or 0,
	})
	if options.Button then
		holder.Text = ""
		holder.AutoButtonColor = false
	end
	Utils.Corner(holder, radius)

	-- Logo Scorpion X a strati: solo Glow e Accent prendono il colore del tema
	local layers = Icons and Icons.LogoLayers
	if not imageId and options.UseLogo ~= false and layers and layers.Accent:match("%d+") then
		holder.BackgroundTransparency = 1

		local function Layer(name, image, themeKey, transparency, scale)
			scale = scale or 1
			local label = Create("ImageLabel", {
				Name = name,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(scale, scale),
				Image = image,
				ImageTransparency = transparency or 0,
				ScaleType = Enum.ScaleType.Fit,
				Parent = holder,
			})
			if themeKey then
				Theme.Bind(label, { ImageColor3 = themeKey })
			end
			return label
		end

		-- Alone più grande del logo, così si vede attorno ai bordi
		local glow = Layer("Glow", layers.Glow, "Accent", 0.3, 1.3)
		Layer("Base", layers.Base)
		Layer("Accent", layers.Accent, "Accent")
		if layers.Detail then
			Layer("Detail", layers.Detail)
		end

		-- Bagliore che pulsa
		if options.Glow ~= false then
			TweenService:Create(
				glow,
				TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ ImageTransparency = 0.8 }
			):Play()
		end

		if options.Parent then
			holder.Parent = options.Parent
		end
		return holder
	end

	if imageId then
		-- Sfondo scuro sfumato del tema dietro al logo
		Utils.ThemeGradient(holder, { "Secondary", "Background" }, 45)

		local image = Create("ImageLabel", {
			Name = "Image",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.86, 0.86),
			Image = "rbxassetid://" .. imageId,
			ScaleType = Enum.ScaleType.Fit,
			Parent = holder,
		})
		Utils.Corner(image, radius)

		if tint then
			Theme.Bind(image, { ImageColor3 = "Accent" })
		end
	else
		-- Monogramma completamente a tema
		Utils.AccentGradient(holder, 45)
		Create("TextLabel", {
			Name = "Letters",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Font = Theme.BoldFont,
			TextScaled = true,
			Text = string.upper(tostring(options.Text or "SX")),
			Parent = holder,
			Theme = { TextColor3 = "AccentText" },
		}, {
			Create("UITextSizeConstraint", { MaxTextSize = math.floor(size * 0.45) }),
		})
		Utils.Padding(holder, math.floor(size * 0.18))
	end

	-- Bordo luminoso animato con i colori del tema
	if options.Glow ~= false then
		Utils.GlowStroke(holder, size >= 40 and 2 or 1.5, options.SpinSpeed or 120)
	end

	if options.Parent then
		holder.Parent = options.Parent
	end

	return holder
end

return Icon
