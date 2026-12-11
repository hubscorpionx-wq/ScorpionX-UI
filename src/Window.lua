--==============================================================================
-- ScorpioX Window Engine v2
-- Finestra responsive con auto-resize, ridimensionamento manuale, ricerca,
-- animazioni, dialoghi, sistema config e scheda impostazioni pronta.
--==============================================================================

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local Modules = getgenv().ScorpioXModules
local Theme = Modules.Theme
local Utils = Modules.Utils
local Create = Utils.Create

local TOPBAR_HEIGHT = 44
local SIDEBAR_WIDTH = 165
local MIN_WIDTH = 460
local MIN_HEIGHT = 300
local DEFAULT_ICON = "96045739039093" -- icona Scorpion X (Icon = false per toglierla)

local Window = {}
Window.__index = Window

----------------------------------------------------
-- TAB (gli elementi vengono presi da Elements.lua)
----------------------------------------------------
local Tab = {}
Tab.__index = function(_, key)
	local method = rawget(Tab, key)
	if method ~= nil then
		return method
	end

	local elements = Window.Elements
	local constructor = elements and elements[key]
	if type(constructor) == "function" then
		return function(self, ...)
			return constructor(self, ...)
		end
	end

	return nil
end

function Tab:Register(element)
	table.insert(self.Elements, element)

	local flag = rawget(element, "Flag")
	if flag then
		self.Window.Flags[flag] = element
	end

	if self.Window.ActiveTab == self then
		self.Window:ApplySearch()
	end

	return element
end

function Tab:Select()
	self.Window:SelectTab(self)
end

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

local function FileSystemSupported()
	return writefile ~= nil and readfile ~= nil and isfile ~= nil and makefolder ~= nil and isfolder ~= nil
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

	local iconId = nil
	if config.Icon ~= false then
		iconId = tostring(config.Icon or DEFAULT_ICON):match("%d+")
	end
	self.IconId = iconId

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
	Utils.Stroke(main, "Stroke", 1)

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

	if iconId then
		Create("ImageLabel", {
			Name = "Icon",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(24, 24),
			Image = "rbxassetid://" .. iconId,
			LayoutOrder = 1,
			Parent = titleArea,
		})
	else
		local badge = Create("Frame", {
			Name = "Badge",
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = Color3.new(1, 1, 1),
			LayoutOrder = 1,
			Parent = titleArea,
		})
		Utils.Corner(badge, UDim.new(0, 7))
		Utils.AccentGradient(badge, 45)
		Create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Font = Theme.BoldFont,
			TextSize = 14,
			Text = string.upper(titleText:sub(1, 1)),
			Parent = badge,
			Theme = { TextColor3 = "AccentText" },
		})
	end

	self.TitleLabel = Create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		Font = Theme.BoldFont,
		TextSize = 15,
		Text = string.upper(titleText),
		LayoutOrder = 2,
		Parent = titleArea,
		Theme = { TextColor3 = "Text" },
	})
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

	local function ControlButton(text, order, hoverKey, hoverTextKey)
		local button = Create("TextButton", {
			Size = UDim2.fromOffset(30, 30),
			AutoButtonColor = false,
			Text = text,
			Font = Theme.BoldFont,
			TextSize = 14,
			LayoutOrder = order,
			Parent = controls,
			Theme = { BackgroundColor3 = "Element", TextColor3 = "TextDark" },
		})
		Utils.Corner(button, UDim.new(0, 8))
		button.MouseEnter:Connect(function()
			Utils.Tween(button, {
				BackgroundColor3 = Theme.Colors[hoverKey],
				TextColor3 = Theme.Colors[hoverTextKey],
			}, Utils.FastTween)
		end)
		button.MouseLeave:Connect(function()
			Utils.Tween(button, {
				BackgroundColor3 = Theme.Colors.Element,
				TextColor3 = Theme.Colors.TextDark,
			}, Utils.FastTween)
		end)
		return button
	end

	self.MinimizeButton = ControlButton("–", 1, "ElementHover", "Text")
	self.CloseButton = ControlButton("✕", 2, "Error", "AccentText")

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

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(0, 18, 1, 0),
		Font = Theme.Font,
		TextSize = 12,
		Text = "🔍",
		Parent = searchFrame,
		Theme = { TextColor3 = "TextDark" },
	})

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
		Position = UDim2.new(1, -2, 1, -2),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "◢",
		Font = Theme.Font,
		TextSize = 12,
		Visible = config.Resizable ~= false,
		Parent = main,
		Theme = { TextColor3 = "Placeholder" },
	})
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
		local float
		if iconId then
			float = Create("ImageButton", {
				Image = "rbxassetid://" .. iconId,
				ScaleType = Enum.ScaleType.Fit,
			})
			Utils.Padding(float, 8)
		else
			float = Create("TextButton", {
				Text = string.upper(titleText:sub(1, 2)),
				Font = Theme.BoldFont,
				TextSize = 15,
				Theme = { TextColor3 = "Accent" },
			})
		end

		float.Name = "FloatButton"
		float.AutoButtonColor = false
		float.Size = UDim2.fromOffset(48, 48)
		float.Position = UDim2.new(0, 20, 0.35, 0)
		float.Parent = gui
		Theme.Bind(float, { BackgroundColor3 = "Secondary" })
		Utils.Corner(float, UDim.new(0, 12))
		Utils.Stroke(float, "Accent", 1.5)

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
-- INTRO (schermata di caricamento)
----------------------------------------------------
function Window:PlayIntro(title, subtitle)
	if not self.Gui then return end

	local group = Create("CanvasGroup", {
		Name = "Intro",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(280, 160),
		GroupTransparency = 1,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = self.Gui,
	})
	Utils.Corner(group, UDim.new(0, 14))
	Utils.ThemeGradient(group, { "Background", "Secondary" }, 90)
	local scale = Create("UIScale", { Scale = self.CurrentScale * 0.9, Parent = group })

	if self.IconId then
		Create("ImageLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 20),
			Size = UDim2.fromOffset(56, 56),
			Image = "rbxassetid://" .. self.IconId,
			ScaleType = Enum.ScaleType.Fit,
			Parent = group,
		})
	else
		local badge = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 20),
			Size = UDim2.fromOffset(56, 56),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Parent = group,
		})
		Utils.Corner(badge, UDim.new(0, 14))
		Utils.AccentGradient(badge, 45)
		Create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Font = Theme.BoldFont,
			TextSize = 26,
			Text = string.upper(tostring(title):sub(1, 1)),
			Parent = badge,
			Theme = { TextColor3 = "AccentText" },
		})
	end

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 86),
		Size = UDim2.new(1, 0, 0, 20),
		Font = Theme.BoldFont,
		TextSize = 17,
		Text = string.upper(tostring(title)),
		Parent = group,
		Theme = { TextColor3 = "Text" },
	})

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 108),
		Size = UDim2.new(1, 0, 0, 14),
		Font = Theme.Font,
		TextSize = 11,
		Text = tostring(subtitle or "Caricamento..."),
		Parent = group,
		Theme = { TextColor3 = "TextDark" },
	})

	local bar = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 136),
		Size = UDim2.new(1, -60, 0, 4),
		BorderSizePixel = 0,
		Parent = group,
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

	Utils.Tween(group, { GroupTransparency = 0 }, TweenInfo.new(0.3))
	Utils.Tween(scale, { Scale = self.CurrentScale }, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
	task.wait(0.35)

	Utils.Tween(fill, { Size = UDim2.fromScale(1, 1) }, TweenInfo.new(1.1, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut))
	task.wait(1.15)

	Utils.Tween(group, { GroupTransparency = 1 }, TweenInfo.new(0.25))
	Utils.Tween(scale, { Scale = self.CurrentScale * 1.05 }, TweenInfo.new(0.25))
	task.wait(0.27)

	group:Destroy()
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

	self.MinimizeButton.Text = state and "+" or "–"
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
		if assetId then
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
	if not self.Gui or not Window.Notifications then return end
	return Window.Notifications.Notify(self.Gui, ...)
end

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

----------------------------------------------------
-- CONFIG (salvataggio su file, se l'executor lo supporta)
----------------------------------------------------
local function Encode(value)
	if typeof(value) == "Color3" then
		return { __type = "Color3", hex = Utils.ToHex(value) }
	elseif typeof(value) == "EnumItem" then
		return { __type = "KeyCode", name = value.Name }
	end
	return value
end

local function Decode(value)
	if type(value) == "table" then
		if value.__type == "Color3" then
			return Utils.FromHex(value.hex)
		elseif value.__type == "KeyCode" then
			local ok, key = pcall(function()
				return Enum.KeyCode[value.name]
			end)
			return ok and key or nil
		end
	end
	return value
end

function Window:SaveConfig(name)
	if not FileSystemSupported() then
		return false, "Il tuo executor non supporta il salvataggio su file."
	end

	name = (name and name ~= "") and tostring(name) or "default"

	local data = {}
	for flag, element in pairs(self.Flags) do
		local ok, value = pcall(function()
			return element:Get()
		end)
		if ok and value ~= nil then
			data[flag] = Encode(value)
		end
	end

	local ok, err = pcall(function()
		if not isfolder(self.ConfigFolder) then
			makefolder(self.ConfigFolder)
		end
		writefile(self.ConfigFolder .. "/" .. name .. ".json", HttpService:JSONEncode(data))
	end)

	return ok, ok and name or tostring(err)
end

function Window:LoadConfig(name)
	if not FileSystemSupported() then
		return false, "Il tuo executor non supporta il salvataggio su file."
	end

	name = (name and name ~= "") and tostring(name) or "default"
	local path = self.ConfigFolder .. "/" .. name .. ".json"

	local ok, data = pcall(function()
		if not isfile(path) then return nil end
		return HttpService:JSONDecode(readfile(path))
	end)

	if not ok or type(data) ~= "table" then
		return false, "Config \"" .. name .. "\" non trovata."
	end

	for flag, value in pairs(data) do
		local element = self.Flags[flag]
		if element then
			pcall(function()
				element:Set(Decode(value))
			end)
		end
	end

	return true, name
end

function Window:ListConfigs()
	local list = {}
	if not (listfiles and isfolder) then return list end

	pcall(function()
		if not isfolder(self.ConfigFolder) then return end
		for _, path in ipairs(listfiles(self.ConfigFolder)) do
			local fileName = tostring(path):match("([^/\\]+)%.json$")
			if fileName then
				table.insert(list, fileName)
			end
		end
	end)

	table.sort(list)
	return list
end

----------------------------------------------------
-- SCHEDA IMPOSTAZIONI PRONTA
----------------------------------------------------
function Window:CreateSettingsTab(name)
	local tab = self:CreateTab({ Title = name or "Impostazioni", Icon = "⚙" })

	tab:Section("Aspetto")

	tab:Dropdown({
		Title = "Tema",
		Description = "Cambia i colori dell'interfaccia",
		Options = Theme.GetThemes(),
		Default = Theme.Current,
		Flag = "ScorpioX_Theme",
		Callback = function(value)
			if value then Theme.SetTheme(value) end
		end,
	})

	tab:Slider({
		Title = "Scala interfaccia",
		Min = 50,
		Max = 150,
		Default = math.floor(self.UserScale * 100 + 0.5),
		Step = 5,
		Suffix = "%",
		Flag = "ScorpioX_Scale",
		Callback = function(value)
			self:SetScale(value / 100)
		end,
	})

	tab:Toggle({
		Title = "Ridimensionamento automatico",
		Description = "Adatta la finestra alla dimensione dello schermo",
		Default = self.AutoScale,
		Flag = "ScorpioX_AutoScale",
		Callback = function(value)
			self:SetAutoScale(value)
		end,
	})

	tab:Section("Controlli")

	tab:Keybind({
		Title = "Tasto menu",
		Description = "Clicca e premi un tasto (Backspace = nessuno)",
		Default = self.ToggleKey,
		Changed = function(key)
			self:SetToggleKey(key)
		end,
	})

	tab:Section("Configurazioni")

	local configName = "default"

	tab:TextBox({
		Title = "Nome config",
		Placeholder = "default",
		Callback = function(text)
			configName = (text ~= "" and text) or "default"
		end,
	})

	local configList = tab:Dropdown({
		Title = "Config salvate",
		Options = self:ListConfigs(),
		Callback = function(value)
			if value then configName = value end
		end,
	})

	tab:Button({
		Title = "Salva config",
		Callback = function()
			local ok, result = self:SaveConfig(configName)
			self:Notify({
				Title = ok and "Config salvata" or "Errore",
				Content = ok and ("Salvata come \"" .. result .. "\".") or result,
				Type = ok and "Success" or "Error",
			})
			configList:Refresh(self:ListConfigs())
		end,
	})

	tab:Button({
		Title = "Carica config",
		Callback = function()
			local ok, result = self:LoadConfig(configName)
			self:Notify({
				Title = ok and "Config caricata" or "Errore",
				Content = ok and ("Caricata \"" .. result .. "\".") or result,
				Type = ok and "Success" or "Error",
			})
		end,
	})

	return tab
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
