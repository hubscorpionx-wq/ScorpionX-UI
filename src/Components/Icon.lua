--==============================================================================
-- ScorpioX - Components/Icon
-- Icona del menu che segue il tema:
--  * bordo luminoso animato con i colori del tema
--  * sfondo sfumato del tema
--  * Tint = true colora l'immagine con il colore Accent
--    (funziona al meglio con un logo bianco/monocromatico)
--  * senza immagine: monogramma con sfumatura Accent -> Accent2
--==============================================================================

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Create = Utils.Create

local Icon = {}

-- options = { Size, Image, Text, Tint, Glow, Radius, Button, Parent, Name }
function Icon.Create(options)
	options = options or {}

	local size = options.Size or 28
	local radius = options.Radius or UDim.new(0, math.floor(size * 0.28))
	local imageId = options.Image and tostring(options.Image):match("%d+")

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

		if options.Tint then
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
