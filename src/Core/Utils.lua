--==============================================================================
-- ScorpioX Utils v2
--==============================================================================

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local env = (getgenv and getgenv()) or _G

local Utils = {}

local function GetTheme()
	local modules = env.ScorpioXModules
	return modules and modules.Theme
end

local function IsPointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function IsMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

Utils.IsPointer = IsPointer
Utils.IsMove = IsMove

----------------------------------------------------
-- CONNESSIONI GLOBALI (scollegate con Window:Destroy)
----------------------------------------------------
env.ScorpioXConnections = env.ScorpioXConnections or {}

function Utils.Connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(env.ScorpioXConnections, connection)
	return connection
end

function Utils.DisconnectAll()
	for _, connection in ipairs(env.ScorpioXConnections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	table.clear(env.ScorpioXConnections)
end

----------------------------------------------------
-- TWEEN
----------------------------------------------------
Utils.DefaultTween = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Utils.FastTween = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

function Utils.Tween(object, properties, info)
	local tween = TweenService:Create(object, info or Utils.DefaultTween, properties)
	tween:Play()
	return tween
end

----------------------------------------------------
-- CREATE
-- Utils.Create("Frame", { Size = ..., Parent = ..., Theme = { BackgroundColor3 = "Element" } })
----------------------------------------------------
function Utils.Create(className, props, children)
	local instance = Instance.new(className)
	local parent, themeProps

	for key, value in pairs(props or {}) do
		if key == "Parent" then
			parent = value
		elseif key == "Theme" then
			themeProps = value
		else
			instance[key] = value
		end
	end

	if themeProps then
		local Theme = GetTheme()
		if Theme then
			Theme.Bind(instance, themeProps)
		end
	end

	for _, child in ipairs(children or {}) do
		child.Parent = instance
	end

	if parent then
		instance.Parent = parent
	end

	return instance
end

----------------------------------------------------
-- DECORAZIONI
----------------------------------------------------
function Utils.Corner(instance, radius)
	local old = instance:FindFirstChildOfClass("UICorner")
	if old then old:Destroy() end

	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius or UDim.new(0, 6)
	corner.Parent = instance
	return corner
end

-- color può essere un Color3 oppure il nome di un colore del tema ("Stroke", "Accent", ...)
function Utils.Stroke(instance, color, thickness, transparency)
	local old = instance:FindFirstChildOfClass("UIStroke")
	if old then old:Destroy() end

	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0

	if type(color) == "string" then
		local Theme = GetTheme()
		if Theme then
			Theme.Bind(stroke, { Color = color })
		end
	else
		stroke.Color = color or Color3.new(1, 1, 1)
	end

	stroke.Parent = instance
	return stroke
end

function Utils.Padding(instance, top, right, bottom, left)
	top = top or 0
	right = right or top
	bottom = bottom or top
	left = left or right

	return Utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, top),
		PaddingRight = UDim.new(0, right),
		PaddingBottom = UDim.new(0, bottom),
		PaddingLeft = UDim.new(0, left),
		Parent = instance,
	})
end

function Utils.List(instance, padding, direction, horizontal, vertical)
	return Utils.Create("UIListLayout", {
		Padding = UDim.new(0, padding or 0),
		FillDirection = direction or Enum.FillDirection.Vertical,
		HorizontalAlignment = horizontal or Enum.HorizontalAlignment.Left,
		VerticalAlignment = vertical or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = instance,
	})
end

-- Gradiente Accent -> Accent2 che segue il tema attivo
function Utils.AccentGradient(instance, rotation)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = rotation or 0

	local function Apply()
		local Theme = GetTheme()
		if Theme then
			gradient.Color = ColorSequence.new(Theme.Colors.Accent, Theme.Colors.Accent2 or Theme.Colors.Accent)
		end
	end

	Apply()
	local Theme = GetTheme()
	if Theme and Theme.OnChange then
		Theme.OnChange(Apply)
	end

	gradient.Parent = instance
	return gradient
end

-- Gradiente con più colori del tema: Utils.ThemeGradient(frame, { "Background", "Secondary" }, 45)
-- (l'oggetto deve avere BackgroundColor3 bianco)
function Utils.ThemeGradient(instance, keys, rotation)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = rotation or 0

	local function Apply()
		local Theme = GetTheme()
		if not Theme then return end
		local points = {}
		for index, key in ipairs(keys) do
			local position = #keys == 1 and 0 or (index - 1) / (#keys - 1)
			table.insert(points, ColorSequenceKeypoint.new(position, Theme.Colors[key] or Color3.new(1, 1, 1)))
		end
		if #points == 1 then
			table.insert(points, ColorSequenceKeypoint.new(1, points[1].Value))
		end
		gradient.Color = ColorSequence.new(points)
	end

	Apply()
	local Theme = GetTheme()
	if Theme and Theme.OnChange then
		Theme.OnChange(Apply)
	end

	gradient.Parent = instance
	return gradient
end

-- Fa ruotare all'infinito un UIGradient (effetto bordo animato)
function Utils.Spin(gradient, speed)
	speed = speed or 90
	return Utils.Connect(RunService.Heartbeat, function(deltaTime)
		if gradient.Parent then
			gradient.Rotation = (gradient.Rotation + deltaTime * speed) % 360
		end
	end)
end

-- Bordo luminoso con i colori del tema che ruota
function Utils.GlowStroke(instance, thickness, speed, transparency)
	local stroke = Utils.Stroke(instance, Color3.new(1, 1, 1), thickness or 1.5, transparency or 0)
	local gradient = Utils.ThemeGradient(stroke, { "Accent", "Accent2", "Stroke", "Stroke", "Accent" }, 0)
	if speed ~= 0 then
		Utils.Spin(gradient, speed or 90)
	end
	return stroke, gradient
end

----------------------------------------------------
-- GLIFI DISEGNATI CON LINEE (al posto dei simboli unicode, che
-- molti font di Roblox non hanno e mostrano come un rettangolo)
-- kind: "chevron-down", "chevron-right", "check", "x", "minus", "plus", "grip", "dot"
----------------------------------------------------
local GLYPHS = {
	-- { centroX, centroY, lunghezza, rotazione } in frazioni della dimensione
	["chevron-down"] = { { 0.35, 0.5, 0.43, 45 }, { 0.65, 0.5, 0.43, -45 } },
	["chevron-right"] = { { 0.5, 0.35, 0.43, 45 }, { 0.5, 0.65, 0.43, -45 } },
	["check"] = { { 0.31, 0.61, 0.32, 45 }, { 0.61, 0.51, 0.57, -48 } },
	["x"] = { { 0.5, 0.5, 0.72, 45 }, { 0.5, 0.5, 0.72, -45 } },
	["minus"] = { { 0.5, 0.5, 0.62, 0 } },
	["plus"] = { { 0.5, 0.5, 0.62, 0 }, { 0.5, 0.5, 0.62, 90 } },
	["grip"] = { { 0.72, 0.72, 0.5, -45 }, { 0.88, 0.88, 0.18, -45 } },
}

function Utils.Glyph(kind, size, themeKey, thickness)
	size = size or 12
	thickness = thickness or math.max(2, math.floor(size / 6 + 0.5))

	local holder = Instance.new("Frame")
	holder.Name = "Glyph"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(size, size)
	holder:SetAttribute("GlyphKind", kind)

	local Theme = GetTheme()

	if kind == "dot" then
		local dot = Instance.new("Frame")
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromScale(0.5, 0.5)
		dot.Size = UDim2.fromScale(0.45, 0.45)
		dot.BorderSizePixel = 0
		dot.Parent = holder
		Utils.Corner(dot, UDim.new(1, 0))
		if Theme then Theme.Bind(dot, { BackgroundColor3 = themeKey or "TextDark" }) end
		return holder
	end

	for _, line in ipairs(GLYPHS[kind] or GLYPHS.x) do
		local frame = Instance.new("Frame")
		frame.Name = "Line"
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromOffset(line[1] * size, line[2] * size)
		frame.Size = UDim2.fromOffset(line[3] * size + thickness * 0.5, thickness)
		frame.Rotation = line[4]
		frame.BorderSizePixel = 0
		frame.Parent = holder
		Utils.Corner(frame, UDim.new(1, 0))
		if Theme then
			Theme.Bind(frame, { BackgroundColor3 = themeKey or "TextDark" })
		end
	end

	return holder
end

-- Cambia il colore di un glifo (con animazione se tween = true)
function Utils.SetGlyphColor(holder, color, tween)
	for _, child in ipairs(holder:GetChildren()) do
		if child:IsA("Frame") then
			if tween then
				Utils.Tween(child, { BackgroundColor3 = color }, Utils.FastTween)
			else
				child.BackgroundColor3 = color
			end
		end
	end
end

----------------------------------------------------
-- DRAG (PC + MOBILE)
-- Restituisce uno stato { Dragging, Moved } utile per distinguere click e trascinamento
----------------------------------------------------
function Utils.MakeDraggable(object, handle)
	handle = handle or object

	local state = { Dragging = false, Moved = false, Enabled = true }
	local dragStart, startPos

	handle.InputBegan:Connect(function(input)
		if state.Enabled and IsPointer(input) then
			state.Dragging = true
			state.Moved = false
			dragStart = input.Position
			startPos = object.Position
		end
	end)

	Utils.Connect(UserInputService.InputChanged, function(input)
		if state.Dragging and IsMove(input) then
			local delta = input.Position - dragStart
			if not state.Moved and (math.abs(delta.X) > 4 or math.abs(delta.Y) > 4) then
				state.Moved = true
			end
			if state.Moved then
				object.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + delta.X,
					startPos.Y.Scale, startPos.Y.Offset + delta.Y
				)
			end
		end
	end)

	Utils.Connect(UserInputService.InputEnded, function(input)
		if IsPointer(input) then
			state.Dragging = false
		end
	end)

	return state
end

----------------------------------------------------
-- RIPPLE
----------------------------------------------------
function Utils.Ripple(button, color)
	-- IMPORTANTE: nessun Frame figlio con dimensione in scala. Dentro gli elementi
	-- con AutomaticSize un figlio "alto 100%" viene misurato sulla pagina intera
	-- e il pulsante diventa enorme. L'effetto usa quindi il pulsante stesso.
	local target = button
	if button.BackgroundTransparency < 1 then
		-- Pulsante con sfondo visibile e dimensione fissa (es. Discord):
		-- qui uno strato sopra è sicuro, ma con misure in pixel
		target = Instance.new("Frame")
		target.Name = "Ripple"
		target.BorderSizePixel = 0
		target.Size = UDim2.fromOffset(button.AbsoluteSize.X, button.AbsoluteSize.Y)
		target.ZIndex = button.ZIndex
		target.Parent = button
		button:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			target.Size = UDim2.fromOffset(button.AbsoluteSize.X, button.AbsoluteSize.Y)
		end)
	end

	target.BackgroundColor3 = color or Color3.new(1, 1, 1)
	target.BackgroundTransparency = 1

	local buttonCorner = button:FindFirstChildOfClass("UICorner")
	if target ~= button or not buttonCorner then
		Utils.Corner(target, buttonCorner and buttonCorner.CornerRadius or UDim.new(0, 8))
	end

	-- Fascia di luce morbida che scorre da sinistra a destra
	local gradient = Instance.new("UIGradient")
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.35, 0.6),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.65, 0.6),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Offset = Vector2.new(-1, 0)
	gradient.Parent = target

	local info = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	button.InputBegan:Connect(function(input)
		if not IsPointer(input) then return end

		local width = math.max(button.AbsoluteSize.X, 1)
		local start = (input.Position.X - button.AbsolutePosition.X) / width - 0.5
		gradient.Offset = Vector2.new(math.clamp(start, -1, 1), 0)
		target.BackgroundTransparency = 0.85

		Utils.Tween(gradient, { Offset = Vector2.new(1, 0) }, info)
		Utils.Tween(target, { BackgroundTransparency = 1 }, info)
	end)
end

----------------------------------------------------
-- HOVER
-- normal / hover possono essere Color3 oppure nomi di colori del tema
----------------------------------------------------
function Utils.Hover(object, normal, hover, source)
	source = source or object

	local function Resolve(value)
		if type(value) == "string" then
			local Theme = GetTheme()
			return Theme and Theme.Colors[value]
		end
		return value
	end

	source.MouseEnter:Connect(function()
		local color = Resolve(hover)
		if color then Utils.Tween(object, { BackgroundColor3 = color }, Utils.FastTween) end
	end)

	source.MouseLeave:Connect(function()
		local color = Resolve(normal)
		if color then Utils.Tween(object, { BackgroundColor3 = color }, Utils.FastTween) end
	end)
end

----------------------------------------------------
-- LABEL (compatibilità v1)
----------------------------------------------------
function Utils.CreateLabel(parent, text, size, color, font)
	return Utils.Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 20),
		Text = text or "",
		TextColor3 = color or Color3.new(1, 1, 1),
		Font = font or Enum.Font.Gotham,
		TextSize = size or 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
end

----------------------------------------------------
-- COLORI
----------------------------------------------------
function Utils.ToHex(color)
	return string.format(
		"#%02X%02X%02X",
		math.floor(color.R * 255 + 0.5),
		math.floor(color.G * 255 + 0.5),
		math.floor(color.B * 255 + 0.5)
	)
end

function Utils.FromHex(hex)
	hex = tostring(hex or ""):gsub("#", ""):gsub("%s", "")
	if #hex ~= 6 or not hex:match("^%x+$") then
		return nil
	end
	return Color3.fromRGB(
		tonumber(hex:sub(1, 2), 16),
		tonumber(hex:sub(3, 4), 16),
		tonumber(hex:sub(5, 6), 16)
	)
end

----------------------------------------------------
-- MATEMATICA
----------------------------------------------------
function Utils.Clamp(value, min, max)
	return math.clamp(value, min, max)
end

function Utils.Round(number, step)
	if step and step > 0 then
		return math.floor(number / step + 0.5) * step
	end
	return math.floor(number + 0.5)
end

function Utils.Lerp(a, b, t)
	return a + (b - a) * t
end

return Utils
