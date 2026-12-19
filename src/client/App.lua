--[[
	The window: Sono's shell (black rail on the left, rounded panel on the right)
	plus the corner launcher, the shortcut key, dragging and scaling.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent
local Theme = require(Client:WaitForChild("Theme"))
local Ui = require(Client:WaitForChild("Ui"))
local DotText = require(Client:WaitForChild("DotText"))
local Store = require(Client:WaitForChild("Store"))
local Views = Client:WaitForChild("Views")

local WIDTH, HEIGHT = 940, 640

local App = {}

function App.mount(options)
	local config = options.config
	local registry = options.registry
	local Registry = options.Registry

	Theme.setFontFamily(config.FontFamily or "rbxasset://fonts/families/BuilderSans.json")

	local first = registry:get(config.DefaultCipher) or registry:list()[1]
	local store = Store.new({
		view = "Cipher",
		cipher = first and first.Name or nil,
		mode = "Encrypt",
		live = config.LiveOutput ~= false,
		theme = config.Theme == "Light" and "Light" or "Dark",
		reducedMotion = false,
		launcher = config.ShowLauncher ~= false,
		open = false,
		history = {},
	})

	local rand = Random.new()
	local ctx = {
		store = store,
		registry = registry,
		Registry = Registry,
		config = config,
		rng = function(a, b)
			return rand:NextInteger(a, b)
		end,
	}

	---------------------------------------------------------------- history
	local pending
	local historyToken = 0
	function ctx.flushHistory()
		if not pending then
			return
		end
		local entry = pending
		pending = nil
		local history = store:get("history")
		local top = history[1]
		if top and top.cipher == entry.cipher and top.mode == entry.mode and top.input == entry.input and top.key == entry.key then
			return
		end
		local list = { entry }
		for i = 1, math.min(#history, (config.HistorySize or 30) - 1) do
			list[#list + 1] = history[i]
		end
		store:set("history", list)
	end
	function ctx.clearHistory()
		pending = nil
		historyToken = historyToken + 1
		store:set("history", {})
	end
	-- live output would flood history, so an entry only lands after a short pause
	function ctx.queueHistory(entry)
		entry.time = os.time()
		pending = entry
		historyToken = historyToken + 1
		local mine = historyToken
		task.delay(1.5, function()
			if mine == historyToken then
				ctx.flushHistory()
			end
		end)
	end

	---------------------------------------------------------------- gui
	local player = Players.LocalPlayer
	local gui = Ui.new("ScreenGui", {
		Name = "CipherController",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = config.DisplayOrder or 50,
	})

	local window = Ui.new("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(WIDTH, HEIGHT),
		Visible = false,
		Active = true,
		Theme = { BackgroundColor3 = "bg" },
		Parent = gui,
	})
	Ui.corner(Theme.radius.l).Parent = window
	Ui.stroke("line").Parent = window
	local windowScale = Instance.new("UIScale")
	windowScale.Parent = window

	---------------------------------------------------------------- rail
	local rail = Ui.new("Frame", {
		Name = "Rail",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, Theme.rail, 1, 0),
		Active = true,
		Parent = window,
	})

	local brand = Ui.new("TextButton", {
		Name = "Brand",
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 22),
		Size = UDim2.fromOffset(44, 44),
		Parent = rail,
	})
	local mark = Ui.new("Frame", {
		Name = "Mark",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		Theme = { BackgroundColor3 = "red" },
		Parent = brand,
	})
	Ui.corner("pill").Parent = mark
	local closeIcon = DotText.icon("close", { pitch = 2, dot = 2, color = "ink" })
	closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	closeIcon.Position = UDim2.fromScale(0.5, 0.5)
	closeIcon.Visible = false
	closeIcon.Parent = brand
	-- the red dot turns into a close button on hover
	Ui.hover(brand, function()
		mark.Visible = false
		closeIcon.Visible = true
	end, function()
		mark.Visible = true
		closeIcon.Visible = false
	end)
	brand.MouseButton1Click:Connect(function()
		store:set("open", false)
	end)

	local destinations = {}
	local function destination(name, icon, y, anchorBottom)
		local button = Ui.new("TextButton", {
			Name = name,
			AutoButtonColor = false,
			Text = "",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, anchorBottom and 1 or 0),
			Position = anchorBottom and UDim2.new(0.5, 0, 1, -y) or UDim2.new(0.5, 0, 0, y),
			Size = UDim2.fromOffset(72, 58),
			Parent = rail,
		})
		local pill = Ui.new("Frame", {
			Name = "Pill",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 4),
			Size = UDim2.fromOffset(56, 32),
			BackgroundTransparency = 1,
			Theme = { BackgroundColor3 = "surface2" },
			Parent = button,
		})
		Ui.corner("pill").Parent = pill
		local glyph = DotText.icon(icon, { pitch = 2.5, dot = 2, color = "ink2" })
		glyph.AnchorPoint = Vector2.new(0.5, 0.5)
		glyph.Position = UDim2.fromScale(0.5, 0.5)
		glyph.Parent = pill
		local label = Ui.text(name, 12, "Medium", "ink2", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 38),
			Size = UDim2.fromOffset(72, 16),
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = button,
		})
		local entry = { pill = pill, glyph = glyph, label = label, hovered = false }
		destinations[name] = entry
		Ui.hover(button, function()
			entry.hovered = true
			if store:get("view") ~= name then
				Theme.tween(pill, 0.24, { BackgroundTransparency = 0 })
			end
		end, function()
			entry.hovered = false
			if store:get("view") ~= name then
				Theme.tween(pill, 0.24, { BackgroundTransparency = 1 })
			end
		end)
		button.MouseButton1Click:Connect(function()
			ctx.navigate(name)
		end)
	end
	destination("Cipher", "cipher", 22 + 44 + 18)
	destination("Library", "library", 22 + 44 + 18 + 64)
	destination("History", "history", 22 + 44 + 18 + 128)
	destination("Settings", "settings", 18, true)

	---------------------------------------------------------------- main panel
	local main = Ui.new("Frame", {
		Name = "Main",
		Position = UDim2.fromOffset(Theme.rail, 8),
		Size = UDim2.new(1, -Theme.rail - 8, 1, -16),
		ClipsDescendants = true,
		Theme = { BackgroundColor3 = "surface" },
		Parent = window,
	})
	Ui.corner(Theme.radius.l).Parent = main
	ctx.toast = Ui.toastHost(main)

	local views = {}
	function ctx.navigate(name)
		store:set("view", name)
	end
	function ctx.loadHistory(entry)
		ctx.navigate("Cipher")
		views.Cipher.load(entry)
	end

	for _, name in ipairs({ "Cipher", "Library", "History", "Settings" }) do
		local build = require(Views:WaitForChild(name .. "View"))
		local view = build(ctx)
		view.instance.Visible = false
		view.instance.Parent = main
		views[name] = view
	end

	store:watch("view", function(name)
		for viewName, view in pairs(views) do
			local on = viewName == name
			if on and not view.instance.Visible then
				view.instance.Visible = true
				view.instance.Position = UDim2.fromOffset(0, 10)
				Theme.tween(view.instance, 0.28, { Position = UDim2.fromOffset(0, 0) })
				view.shown()
			elseif not on then
				view.instance.Visible = false
			end
		end
		for destName, dest in pairs(destinations) do
			local on = destName == name
			Theme.bind(dest.pill, { BackgroundColor3 = on and "ink" or "surface2" }, true)
			Theme.tween(dest.pill, 0.24, { BackgroundTransparency = (on or dest.hovered) and 0 or 1 })
			DotText.recolor(dest.glyph, on and "onInk" or "ink2", true)
			Theme.bind(dest.label, { TextColor3 = on and "ink" or "ink2" }, true)
		end
	end)

	---------------------------------------------------------------- launcher
	local launcher = Ui.new("TextButton", {
		Name = "Launcher",
		AutoButtonColor = false,
		Text = "",
		AnchorPoint = config.LauncherAnchor or Vector2.new(0, 1),
		Position = config.LauncherPosition or UDim2.new(0, 16, 1, -16),
		Size = UDim2.fromOffset(0, 40),
		AutomaticSize = Enum.AutomaticSize.X,
		Theme = { BackgroundColor3 = "surface" },
		Parent = gui,
	})
	Ui.corner("pill").Parent = launcher
	Ui.stroke("line").Parent = launcher
	Ui.padding(0, 18, 0, 14).Parent = launcher
	Ui.list("x", 10).Parent = launcher
	local launcherDot = Ui.new("Frame", { Name = "Dot", Size = UDim2.fromOffset(10, 10), LayoutOrder = 1, Theme = { BackgroundColor3 = "red" }, Parent = launcher })
	Ui.corner("pill").Parent = launcherDot
	Ui.text("Cipher", 14, "SemiBold", "ink", {
		Size = UDim2.fromOffset(0, 40),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		Parent = launcher,
	})
	launcher.MouseButton1Click:Connect(function()
		store:set("open", not store:get("open"))
	end)
	store:watch("launcher", function(show)
		launcher.Visible = show
	end)

	---------------------------------------------------------------- scale to fit the screen
	local baseScale = 1
	local function fit()
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local size = camera.ViewportSize
		baseScale = math.clamp(math.min((size.X - 24) / WIDTH, (size.Y - 24) / HEIGHT), 0.45, 1)
		if store:get("open") then
			windowScale.Scale = baseScale
		end
	end
	local function watchCamera()
		local camera = workspace.CurrentCamera
		if camera then
			camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
		end
		fit()
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
	watchCamera()

	---------------------------------------------------------------- open / close
	local openToken = 0
	store:watch("open", function(open)
		openToken = openToken + 1
		local mine = openToken
		Theme.bind(launcherDot, { BackgroundColor3 = open and "ink3" or "red" }, true)
		if open then
			window.Visible = true
			windowScale.Scale = baseScale * 0.96
			Theme.tween(windowScale, 0.3, { Scale = baseScale })
			views[store:get("view")].shown()
		elseif window.Visible then
			local t = Theme.tween(windowScale, 0.18, { Scale = baseScale * 0.96 })
			t.Completed:Connect(function()
				if mine == openToken then
					window.Visible = false
				end
			end)
		end
	end)

	---------------------------------------------------------------- dragging by the rail
	local dragging, dragStart, startPos
	rail.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = window.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	---------------------------------------------------------------- shortcut
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed or not config.ToggleKey then
			return
		end
		if input.KeyCode == config.ToggleKey then
			store:set("open", not store:get("open"))
		end
	end)

	---------------------------------------------------------------- settings
	store:watch("theme", function(name)
		Theme.set(name)
	end)
	store:watch("reducedMotion", function(value)
		Theme.reducedMotion = value
	end)

	gui.Parent = player:WaitForChild("PlayerGui")
	if config.OpenOnJoin then
		store:set("open", true)
	end

	return {
		gui = gui,
		store = store,
		open = function()
			store:set("open", true)
		end,
		close = function()
			store:set("open", false)
		end,
		toggle = function()
			store:set("open", not store:get("open"))
		end,
	}
end

return App
