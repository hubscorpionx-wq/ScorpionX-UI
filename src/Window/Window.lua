--==============================================================================
-- ScorpioX - Window/Window
-- Finestra responsive: auto-resize, ridimensionamento manuale, ricerca, tab,
-- bordo animato, pulsante flottante e watermark.
-- Intro, dialoghi, config e scheda impostazioni sono in file separati.
--==============================================================================

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Create = Utils.Create

local TOPBAR_HEIGHT = 44
local SIDEBAR_WIDTH = 165
local MIN_WIDTH = 460
local MIN_HEIGHT = 300

local Tab = Modules.Tab
local Icon = Modules.Icon

local Window = {}
Window.__index = Window

----------------------------------------------------
-- HELPERS
----------------------------------------------------
local function GetGuiParent(playerGui)
	if gethui then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end

	local ok = pcall(function()
		local test = Instance.new("Folder")
		test.Parent = CoreGui
		test:Destroy()
	end)

	return ok and CoreGui or playerGui
end


----------------------------------------------------
-- COSTRUTTORE
----------------------------------------------------
function Window.new(config)
	config = config or {}

	if config.Theme then
		Theme.SetTheme(config.Theme, true)
	end

	local self = setmetatable({}, Window)

	local titleText = tostring(config.Title or "SCORPIO X")
	self.TitleText = titleText
	self.ToggleKey = config.ToggleKey or Enum.KeyCode.RightControl
	self.AutoScale = config.AutoScale ~= false
	self.UserScale = tonumber(config.Scale) or 1
	self.ConfigFolder = config.ConfigFolder or "ScorpioX"
	self.Flags = {}
	self.Tabs = {}
	self.Visible = true
	self.Minimized = false
	self.SearchQuery = ""
	self.CurrentScale = 1

	local size = config.Size or Theme.WindowSize
	self.BaseSize = Vector2.new(
		math.max(size.X.Offset, MIN_WIDTH),
		math.max(size.Y.Offset, MIN_HEIGHT)
	)

	-- Icon = nil   -> logo Scorpion X che cambia colore con il tema
	-- Icon = "id"  -> immagine personalizzata (IconTint = true per colorarla)
	-- Icon = false -> monogramma con le iniziali del titolo
	local iconId = config.Icon and tostring(config.Icon):match("%d+") or nil
	self.IconId = iconId
	self.UseLogo = config.Icon ~= false
	self.IconTint = config.IconTint == true

	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local guiParent = GetGuiParent(playerGui)

	-- Rimuove una finestra precedente (riesecuzione dello script)
	for _, container in ipairs({ guiParent, CoreGui, playerGui }) do
		pcall(function()
			local old = container:FindFirstChild("ScorpioXMenu")
			if old then old:Destroy() end
		end)
	end
	Utils.DisconnectAll()
	Theme.Reset()

	----------------------------------------------------
	-- SCREEN GUI + MAIN
	----------------------------------------------------
	local gui = Create("ScreenGui", {
		Name = "ScorpioXMenu",
		ResetOnSpawn = false,
		DisplayOrder = 999,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	local parented = pcall(function()
		gui.Parent = guiParent
	end)
	if not parented or not gui.Parent then
		gui.Parent = playerGui
	end

	self.Gui = gui

	local main = Create("Frame", {
		Name = "MainFrame",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(self.BaseSize.X, self.BaseSize.Y),
		ClipsDescendants = true,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = gui,
	})
	Utils.Corner(main, UDim.new(0, 12))
	-- Sfondo sfumato (segue il tema)
	Utils.ThemeGradient(main, { "Background", "Secondary", "Background" }, 35)

	-- Bordo luminoso animato con i colori del tema
	if config.AnimatedBorder ~= false then
		Utils.GlowStroke(main, 1.5, 60)
	else
		Utils.Stroke(main, "Stroke", 1)
	end

	self.Main = main
	self.UIScale = Create("UIScale", { Parent = main })

	----------------------------------------------------
	-- TOPBAR
	----------------------------------------------------
	local topbar = Create("Frame", {
		Name = "TopBar",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, TOPBAR_HEIGHT),
		Parent = main,
	})
	self.TopBar = topbar

	-- Linea luminosa sotto la topbar
	local accentLine = Create("Frame", {
		Name = "AccentLine",
		Position = UDim2.fromOffset(0, TOPBAR_HEIGHT),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = main,
	})
	local lineGradient = Utils.AccentGradient(accentLine)
	lineGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 1),
	})

	local titleArea = Create("Frame", {
		Name = "TitleArea",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -120, 1, 0),
		Parent = topbar,
	})
	Utils.List(titleArea, 10, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)

	-- Icona (bordo animato + colori del tema)
	self.IconFrame = Icon.Create({
		Size = 28,
		Image = iconId,
		UseLogo = self.UseLogo,
		Text = titleText:sub(1, 2),
		Tint = self.IconTint,
		LayoutOrder = 1,
		Parent = titleArea,
	})

	self.TitleLabel = Create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		Font = Theme.BoldFont,
		TextSize = 15,
		Text = string.upper(titleText),
		TextColor3 = Color3.new(1, 1, 1),
		LayoutOrder = 2,
		Parent = titleArea,
	})
	-- Titolo con sfumatura Testo -> Accent
	Utils.ThemeGradient(self.TitleLabel, { "Text", "Text", "Accent" }, 0)
	self.Title = self.TitleLabel -- compatibilità v1

	if config.Subtitle and config.Subtitle ~= "" then
		self.Subtitle = Create("TextLabel", {
			Name = "Subtitle",
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			Font = Theme.SemiBoldFont,
			TextSize = 12,
			Text = tostring(config.Subtitle),
			LayoutOrder = 3,
			Parent = titleArea,
			Theme = { TextColor3 = "TextDark" },
		})
	end

	-- Pulsanti minimizza / chiudi
	local controls = Create("Frame", {
		Name = "Controls",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(70, 30),
		Parent = topbar,
	})
	Utils.List(controls, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	-- Mette un glifo disegnato al centro di un pulsante
	local function SetButtonGlyph(button, kind)
		local old = button:FindFirstChild("Glyph")
		if old then old:Destroy() end
		local glyph = Utils.Glyph(kind, 11, "TextDark")
		glyph.AnchorPoint = Vector2.new(0.5, 0.5)
		glyph.Position = UDim2.fromScale(0.5, 0.5)
		glyph.Parent = button
		return glyph
	end
	self.SetButtonGlyph = SetButtonGlyph

	local function ControlButton(kind, order, hoverKey, hoverTextKey)
		local button = Create("TextButton", {
			Size = UDim2.fromOffset(30, 30),
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = order,
			Parent = controls,
			Theme = { BackgroundColor3 = "Element" },
		})
		Utils.Corner(button, UDim.new(0, 8))
		SetButtonGlyph(button, kind)

		button.MouseEnter:Connect(function()
			Utils.Tween(button, { BackgroundColor3 = Theme.Colors[hoverKey] }, Utils.FastTween)
			Utils.SetGlyphColor(button:FindFirstChild("Glyph"), Theme.Colors[hoverTextKey], true)
		end)
		button.MouseLeave:Connect(function()
			Utils.Tween(button, { BackgroundColor3 = Theme.Colors.Element }, Utils.FastTween)
			Utils.SetGlyphColor(button:FindFirstChild("Glyph"), Theme.Colors.TextDark, true)
		end)
		return button
	end

	self.MinimizeButton = ControlButton("minus", 1, "ElementHover", "Text")
	self.CloseButton = ControlButton("x", 2, "Error", "AccentText")

	self.MinimizeButton.Activated:Connect(function()
		self:Minimize()
	end)
	self.CloseButton.Activated:Connect(function()
		self:PromptClose()
	end)

	self.DragState = Utils.MakeDraggable(main, topbar)

	----------------------------------------------------
	-- BODY
	----------------------------------------------------
	local body = Create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, TOPBAR_HEIGHT + 1),
		Size = UDim2.new(1, 0, 1, -(TOPBAR_HEIGHT + 1)),
		Parent = main,
	})
	self.Body = body

	----------------------------------------------------
	-- SIDEBAR
	----------------------------------------------------
	local sidebar = Create("Frame", {
		Name = "SideBar",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, SIDEBAR_WIDTH, 1, 0),
		Parent = body,
	})
	self.SideBar = sidebar

	Create("Frame", {
		Name = "Divider",
		Position = UDim2.fromOffset(SIDEBAR_WIDTH, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BorderSizePixel = 0,
		Parent = body,
		Theme = { BackgroundColor3 = "Stroke" },
	})

	-- Ricerca
	local searchFrame = Create("Frame", {
		Name = "Search",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(1, -24, 0, 32),
		Parent = sidebar,
		Theme = { BackgroundColor3 = "Element" },
	})
	Utils.Corner(searchFrame, UDim.new(0, 8))
	local searchStroke = Utils.Stroke(searchFrame, "Stroke", 1)

	local searchIcon = Create("ImageLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		Parent = searchFrame,
		Theme = { ImageColor3 = "TextDark" },
	})
	Modules.Icons.Apply(searchIcon, "search")

	local searchBox = Create("TextBox", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -36, 1, 0),
		Font = Theme.Font,
		TextSize = 12,
		Text = "",
		PlaceholderText = config.SearchPlaceholder or "Cerca...",
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Parent = searchFrame,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "Placeholder" },
	})
	self.SearchBox = searchBox

	searchBox.Focused:Connect(function()
		Utils.Tween(searchStroke, { Color = Theme.Colors.Accent }, Utils.FastTween)
	end)
	searchBox.FocusLost:Connect(function()
		Utils.Tween(searchStroke, { Color = Theme.Colors.Stroke }, Utils.FastTween)
	end)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self.SearchQuery = searchBox.Text
		self:ApplySearch()
	end)

	-- Lista tab
	local showProfile = config.ShowProfile ~= false
	local profileSpace = showProfile and 66 or 8

	local tabList = Create("ScrollingFrame", {
		Name = "TabList",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 54),
		Size = UDim2.new(1, 0, 1, -(54 + profileSpace)),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 2,
		Parent = sidebar,
		Theme = { ScrollBarImageColor3 = "Accent" },
	})
	Utils.Padding(tabList, 2, 12, 4, 12)
	Utils.List(tabList, 4)
	self.TabList = tabList

	-- Profilo giocatore
	if showProfile then
		local profile = Create("Frame", {
			Name = "Profile",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 12, 1, -12),
			Size = UDim2.new(1, -24, 0, 46),
			Parent = sidebar,
			Theme = { BackgroundColor3 = "Element" },
		})
		Utils.Corner(profile, UDim.new(0, 10))
		Utils.Stroke(profile, "Stroke", 1)

		local avatar = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(30, 30),
			Image = "",
			Parent = profile,
			Theme = { BackgroundColor3 = "Field" },
		})
		Utils.Corner(avatar, UDim.new(1, 0))
		Utils.Stroke(avatar, "Accent", 1.5)

		task.spawn(function()
			local ok, image = pcall(function()
				return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
			end)
			if ok and image then
				avatar.Image = image
			end
		end)

		Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(46, 7),
			Size = UDim2.new(1, -54, 0, 16),
			Font = Theme.BoldFont,
			TextSize = 12,
			Text = player.DisplayName,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = profile,
			Theme = { TextColor3 = "Text" },
		})

		Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(46, 23),
			Size = UDim2.new(1, -54, 0, 14),
			Font = Theme.Font,
			TextSize = 11,
			Text = "@" .. player.Name,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = profile,
			Theme = { TextColor3 = "TextDark" },
		})
	end

	----------------------------------------------------
	-- CONTENT
	----------------------------------------------------
	local content = Create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(SIDEBAR_WIDTH + 1, 0),
		Size = UDim2.new(1, -(SIDEBAR_WIDTH + 1), 1, 0),
		Parent = body,
	})
	self.Content = content

	self.HeaderTitle = Create("TextLabel", {
		Name = "TabTitle",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 12),
		Size = UDim2.new(1, -36, 0, 24),
		Font = Theme.BoldFont,
		TextSize = 18,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = content,
		Theme = { TextColor3 = "Text" },
	})

	local pages = Create("Frame", {
		Name = "Pages",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 1, -44),
		Parent = content,
	})
	self.Pages = pages

	----------------------------------------------------
	-- RIDIMENSIONAMENTO MANUALE (angolo in basso a destra)
	----------------------------------------------------
	local handle = Create("TextButton", {
		Name = "ResizeHandle",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -4, 1, -4),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Visible = config.Resizable ~= false,
		Parent = main,
	})
	local grip = Utils.Glyph("grip", 16, "Placeholder", 2)
	grip.Parent = handle
	self.ResizeHandle = handle

	local resizing, resizeStart, sizeStart, posStart = false, nil, nil, nil

	handle.InputBegan:Connect(function(input)
		if Utils.IsPointer(input) and not self.Minimized then
			resizing = true
			resizeStart = input.Position
			sizeStart = self.BaseSize
			posStart = main.Position
		end
	end)

	Utils.Connect(UserInputService.InputChanged, function(input)
		if resizing and Utils.IsMove(input) then
			local scale = self.CurrentScale
			local delta = input.Position - resizeStart
			local width = math.max(MIN_WIDTH, sizeStart.X + delta.X / scale)
			local height = math.max(MIN_HEIGHT, sizeStart.Y + delta.Y / scale)

			self.BaseSize = Vector2.new(width, height)
			main.Size = UDim2.fromOffset(width, height)
			-- Mantiene fermo l'angolo in alto a sinistra
			main.Position = UDim2.new(
				posStart.X.Scale, posStart.X.Offset + (width - sizeStart.X) * scale / 2,
				posStart.Y.Scale, posStart.Y.Offset + (height - sizeStart.Y) * scale / 2
			)
		end
	end)

	Utils.Connect(UserInputService.InputEnded, function(input)
		if resizing and Utils.IsPointer(input) then
			resizing = false
			self:UpdateScale()
		end
	end)

	----------------------------------------------------
	-- PULSANTE FLOTTANTE (apre/chiude il menu, utile su mobile)
	----------------------------------------------------
	if config.FloatButton ~= false then
		local float = Icon.Create({
			Name = "FloatButton",
			Button = true,
			Size = 50,
			Image = iconId,
			UseLogo = self.UseLogo,
			Text = titleText:sub(1, 2),
			Tint = self.IconTint,
			SpinSpeed = 150,
		})
		float.Position = UDim2.new(0, 20, 0.35, 0)
		float.Parent = gui

		local floatScale = Create("UIScale", { Parent = float })
		float.MouseEnter:Connect(function()
			Utils.Tween(floatScale, { Scale = 1.08 }, Utils.FastTween)
		end)
		float.MouseLeave:Connect(function()
			Utils.Tween(floatScale, { Scale = 1 }, Utils.FastTween)
		end)

		local floatDrag = Utils.MakeDraggable(float)
		float.Activated:Connect(function()
			if floatDrag.Moved then
				floatDrag.Moved = false
				return
			end
			self:Toggle()
		end)

		self.FloatButton = float
	end

	----------------------------------------------------
	-- WATERMARK (titolo | FPS | ping | ora)
	----------------------------------------------------
	if config.Watermark ~= false then
		self.Watermark = Modules.Watermark.Create(gui, {
			Title = titleText,
			Image = iconId,
			UseLogo = self.UseLogo,
			Tint = self.IconTint,
			Text = titleText:sub(1, 2),
		})
	end

	----------------------------------------------------
	-- TASTO APRI / CHIUDI
	----------------------------------------------------
	Utils.Connect(UserInputService.InputBegan, function(input, gameProcessed)
		if gameProcessed then return end
		if self.ToggleKey and input.KeyCode == self.ToggleKey then
			self:Toggle()
		end
	end)

	----------------------------------------------------
	-- AUTO RESIZE (si adatta allo schermo, anche su mobile)
	----------------------------------------------------
	local camera = workspace.CurrentCamera
	if camera then
		Utils.Connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
			self:UpdateScale()
		end)
	end

	Theme.OnChange(function()
		self:UpdateTabVisuals(false)
	end)

	self:UpdateScale(true)

	Modules.CurrentWindowInstance = self

	-- Animazione di apertura (con intro opzionale)
	local function Open()
		if self.Destroyed then return end
		main.Visible = self.Visible
		if self.FloatButton then self.FloatButton.Visible = true end
		self.UIScale.Scale = self.CurrentScale * 0.85
		Utils.Tween(self.UIScale, { Scale = self.CurrentScale }, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
	end

	if config.Intro ~= false then
		main.Visible = false
		if self.FloatButton then self.FloatButton.Visible = false end
		task.spawn(function()
			pcall(function()
				self:PlayIntro(titleText, config.IntroText or config.Subtitle)
			end)
			Open()
		end)
	else
		Open()
	end

	return self
end

----------------------------------------------------
-- SCALA
----------------------------------------------------
function Window:UpdateScale(instant)
	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)

	local target = self.UserScale
	if self.AutoScale then
		local fit = math.min(
			(viewport.X - 20) / self.BaseSize.X,
			(viewport.Y - 20) / self.BaseSize.Y
		)
		target = math.min(fit, 1) * self.UserScale
	end

	self.CurrentScale = math.clamp(target, 0.3, 2)

	if self.UIScale and self.Visible then
		if instant then
			self.UIScale.Scale = self.CurrentScale
		else
			Utils.Tween(self.UIScale, { Scale = self.CurrentScale }, TweenInfo.new(0.2))
		end
	end
end

function Window:SetScale(scale)
	self.UserScale = math.clamp(tonumber(scale) or 1, 0.3, 2)
	self:UpdateScale()
end

function Window:SetAutoScale(enabled)
	self.AutoScale = enabled == true
	self:UpdateScale()
end

----------------------------------------------------
-- VISIBILITÀ
----------------------------------------------------
function Window:SetVisible(visible)
	visible = visible == true
	if visible == self.Visible or not self.Main then return end

	self.Visible = visible
	local main, scale = self.Main, self.UIScale

	if visible then
		main.Visible = true
		scale.Scale = self.CurrentScale * 0.85
		Utils.Tween(scale, { Scale = self.CurrentScale }, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
	else
		local tween = Utils.Tween(scale, { Scale = self.CurrentScale * 0.85 }, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In))
		tween.Completed:Connect(function()
			if not self.Visible then
				main.Visible = false
			end
		end)
	end
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

function Window:SetWatermark(visible)
	if self.Watermark then
		self.Watermark:SetVisible(visible)
	end
end

function Window:SetToggleKey(key)
	self.ToggleKey = key
end

function Window:SetTitle(text)
	self.TitleText = tostring(text)
	self.TitleLabel.Text = string.upper(self.TitleText)
end

----------------------------------------------------
-- MINIMIZZA
----------------------------------------------------
function Window:Minimize(state)
	if state == nil then state = not self.Minimized end
	if state == self.Minimized then return end

	self.Minimized = state

	local main = self.Main
	local scale = self.CurrentScale
	local fromHeight = main.Size.Y.Offset
	local toHeight = state and TOPBAR_HEIGHT or self.BaseSize.Y
	local position = main.Position

	if not state then
		self.Body.Visible = true
	end
	self.ResizeHandle.Visible = not state

	local tween = Utils.Tween(main, {
		Size = UDim2.fromOffset(self.BaseSize.X, toHeight),
		Position = UDim2.new(
			position.X.Scale, position.X.Offset,
			position.Y.Scale, position.Y.Offset + (toHeight - fromHeight) * scale / 2
		),
	}, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))

	if state then
		tween.Completed:Connect(function()
			if self.Minimized then
				self.Body.Visible = false
			end
		end)
	end

	self.SetButtonGlyph(self.MinimizeButton, state and "plus" or "minus")
end

----------------------------------------------------
-- TABS
----------------------------------------------------
function Window:CreateTab(name, icon)
	local config = type(name) == "table" and name or { Title = name, Icon = icon }
	local title = tostring(config.Title or config.Name or "Tab")

	local tab = setmetatable({
		Window = self,
		Name = title,
		Elements = {},
	}, Tab)

	tab.Page = Create("ScrollingFrame", {
		Name = title,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 3,
		Visible = false,
		Parent = self.Pages,
		Theme = { ScrollBarImageColor3 = "Accent" },
	})
	Utils.Padding(tab.Page, 2, 18, 16, 18)
	Utils.List(tab.Page, 8)

	local button = Create("TextButton", {
		Name = title,
		Size = UDim2.new(1, 0, 0, 36),
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Text = "",
		LayoutOrder = #self.Tabs + 1,
		Parent = self.TabList,
		Theme = { BackgroundColor3 = "Element" },
	})
	Utils.Corner(button, UDim.new(0, 8))

	tab.TabIndicator = Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(3, 0),
		BorderSizePixel = 0,
		Parent = button,
		Theme = { BackgroundColor3 = "Accent" },
	})
	Utils.Corner(tab.TabIndicator, UDim.new(1, 0))

	local textX = 14
	local iconValue = config.Icon
	if iconValue ~= nil and tostring(iconValue) ~= "" then
		local assetId = tostring(iconValue):match("^rbxassetid://(%d+)$") or tostring(iconValue):match("^(%d+)$")
		if Modules.Icons and Modules.Icons.Get(iconValue) then
			-- Icona della libreria (es. "home", "swords", "settings")
			tab.TabIcon = Create("ImageLabel", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				Parent = button,
			})
			Modules.Icons.Apply(tab.TabIcon, iconValue)
		elseif assetId then
			tab.TabIcon = Create("ImageLabel", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				Image = "rbxassetid://" .. assetId,
				Parent = button,
			})
		else
			tab.TabIcon = Create("TextLabel", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				Font = Theme.BoldFont,
				TextSize = 14,
				Text = tostring(iconValue),
				Parent = button,
			})
		end
		textX = 38
	end

	tab.TabLabel = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(textX, 0),
		Size = UDim2.new(1, -(textX + 8), 1, 0),
		Font = Theme.SemiBoldFont,
		TextSize = 13,
		Text = title,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = button,
	})

	tab.TabButton = button

	button.MouseEnter:Connect(function()
		if self.ActiveTab ~= tab then
			Utils.Tween(button, { BackgroundTransparency = 0.5 }, Utils.FastTween)
		end
	end)
	button.MouseLeave:Connect(function()
		if self.ActiveTab ~= tab then
			Utils.Tween(button, { BackgroundTransparency = 1 }, Utils.FastTween)
		end
	end)
	button.Activated:Connect(function()
		self:SelectTab(tab)
	end)

	table.insert(self.Tabs, tab)
	self:UpdateTabVisuals(false)

	if not self.ActiveTab then
		self:SelectTab(tab)
	end

	return tab
end

function Window:UpdateTabVisuals(animate)
	for _, tab in ipairs(self.Tabs) do
		local active = tab == self.ActiveTab

		local function Apply(object, props)
			if animate then
				Utils.Tween(object, props)
			else
				for key, value in pairs(props) do
					object[key] = value
				end
			end
		end

		Apply(tab.TabButton, { BackgroundTransparency = active and 0 or 1 })
		Apply(tab.TabIndicator, { Size = UDim2.fromOffset(3, active and 18 or 0) })
		Apply(tab.TabLabel, { TextColor3 = active and Theme.Colors.Text or Theme.Colors.TextDark })

		if tab.TabIcon then
			local prop = tab.TabIcon:IsA("ImageLabel") and "ImageColor3" or "TextColor3"
			Apply(tab.TabIcon, { [prop] = active and Theme.Colors.Accent or Theme.Colors.TextDark })
		end
	end
end

function Window:SelectTab(target)
	if type(target) == "string" then
		for _, tab in ipairs(self.Tabs) do
			if tab.Name == target then
				target = tab
				break
			end
		end
	end
	if type(target) ~= "table" or self.ActiveTab == target then return end

	self.ActiveTab = target

	for _, tab in ipairs(self.Tabs) do
		tab.Page.Visible = tab == target
	end

	self:UpdateTabVisuals(true)
	self.HeaderTitle.Text = target.Name

	-- Piccola animazione di entrata della pagina
	target.Page.Position = UDim2.fromOffset(0, 12)
	Utils.Tween(target.Page, { Position = UDim2.fromOffset(0, 0) }, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))

	self:ApplySearch()
end

----------------------------------------------------
-- RICERCA
----------------------------------------------------
function Window:ApplySearch()
	local tab = self.ActiveTab
	if not tab then return end

	local query = string.lower(self.SearchQuery or "")

	for _, element in ipairs(tab.Elements) do
		local instance = rawget(element, "Instance")
		if instance then
			if query == "" then
				instance.Visible = true
			else
				local text = rawget(element, "SearchText")
				instance.Visible = text ~= nil and string.find(string.lower(tostring(text)), query, 1, true) ~= nil
			end
		end
	end
end

----------------------------------------------------
-- NOTIFICHE
----------------------------------------------------
function Window:Notify(...)
	if not self.Gui or not Modules.Notifications then return end
	return Modules.Notifications.Notify(self.Gui, ...)
end

----------------------------------------------------
-- DESTROY
----------------------------------------------------
function Window:Destroy()
	if self.Destroyed then return end
	self.Destroyed = true

	Utils.DisconnectAll()

	if Modules.CurrentWindowInstance == self then
		Modules.CurrentWindowInstance = nil
	end

	local gui = self.Gui
	self.Gui = nil

	if gui then
		local tween = Utils.Tween(self.UIScale, { Scale = 0 }, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In))
		tween.Completed:Connect(function()
			gui:Destroy()
		end)
		task.delay(0.4, function()
			if gui.Parent then gui:Destroy() end
		end)
	end
end

return Window
