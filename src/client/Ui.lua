--[[
	Small component kit that copies Sono's controls:
	filled / tonal pill buttons, icon buttons, the segmented toggle, fields and toasts.
]]

local Theme = require(script.Parent:WaitForChild("Theme"))
local DotText = require(script.Parent:WaitForChild("DotText"))

local Ui = {}

-- Ui.new("Frame", { Size = ..., Theme = { BackgroundColor3 = "surface" }, Parent = x }, { children })
-- Keys starting with "On" connect events: OnMouseButton1Click = function() end
function Ui.new(className, props, children)
	local instance = Instance.new(className)
	local theme, parent
	for key, value in pairs(props or {}) do
		if key == "Theme" then
			theme = value
		elseif key == "Parent" then
			parent = value
		elseif type(value) == "function" and string.sub(key, 1, 2) == "On" then
			instance[string.sub(key, 3)]:Connect(value)
		else
			instance[key] = value
		end
	end
	if theme then
		Theme.bind(instance, theme)
	end
	for _, child in ipairs(children or {}) do
		child.Parent = instance
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

function Ui.corner(radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius == "pill" and UDim.new(1, 0) or UDim.new(0, radius or Theme.radius.m)
	return corner
end

function Ui.stroke(token, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = thickness or 1
	Theme.bind(stroke, { Color = token or "line" })
	return stroke
end

function Ui.padding(top, right, bottom, left)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, top or 0)
	pad.PaddingRight = UDim.new(0, right or top or 0)
	pad.PaddingBottom = UDim.new(0, bottom or top or 0)
	pad.PaddingLeft = UDim.new(0, left or right or top or 0)
	return pad
end

function Ui.list(direction, gap, align)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = direction == "x" and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
	layout.Padding = UDim.new(0, gap or 0)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	if direction == "x" then
		layout.VerticalAlignment = Enum.VerticalAlignment.Center
	end
	if align == "center" then
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	elseif align == "right" then
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	end
	return layout
end

-- Plain text. props can override anything; `color` is a theme token.
function Ui.text(text, size, weight, color, props)
	local label = Ui.new("TextLabel", {
		Name = "Text",
		BackgroundTransparency = 1,
		Text = text or "",
		TextSize = size or 14,
		FontFace = Theme.font(weight or "Regular"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Size = UDim2.new(1, 0, 0, (size or 14) + 6),
		Theme = { TextColor3 = color or "ink" },
	})
	for key, value in pairs(props or {}) do
		label[key] = value
	end
	return label
end

function Ui.hover(instance, onEnter, onLeave)
	instance.MouseEnter:Connect(onEnter)
	instance.MouseLeave:Connect(onLeave)
end

-- Sono's press feedback: shrink a little and square the corners a bit.
local function pressable(button, corner)
	local scale = Instance.new("UIScale")
	scale.Parent = button
	button.MouseButton1Down:Connect(function()
		Theme.tween(scale, 0.16, { Scale = 0.97 })
		if corner then
			Theme.tween(corner, 0.22, { CornerRadius = UDim.new(0, 14) })
		end
	end)
	local function release()
		Theme.tween(scale, 0.16, { Scale = 1 })
		if corner then
			Theme.tween(corner, 0.22, { CornerRadius = UDim.new(1, 0) })
		end
	end
	button.MouseButton1Up:Connect(release)
	button.MouseLeave:Connect(release)
end

--[[
	Pill button.
	opts.style: "filled" (ink, default) or "tonal" (surface3)
	opts.small: 32px tall instead of 40
	opts.icon: dot icon name shown before the text
]]
function Ui.button(text, opts, onClick)
	opts = opts or {}
	local tonal = opts.style == "tonal"
	local height = opts.small and 32 or 40
	local bgToken = tonal and "surface3" or "ink"
	local fgToken = tonal and "ink" or "onInk"

	local button = Ui.new("TextButton", {
		Name = opts.name or (text .. "Button"),
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.fromOffset(0, height),
		AutomaticSize = Enum.AutomaticSize.X,
		Theme = { BackgroundColor3 = bgToken },
	})
	local corner = Ui.corner("pill")
	corner.Parent = button
	Ui.padding(0, opts.small and 14 or 20).Parent = button
	Ui.list("x", 8).Parent = button

	local icon
	if opts.icon then
		icon = DotText.icon(opts.icon, { pitch = opts.small and 2 or 2.25, dot = 2, color = fgToken })
		icon.LayoutOrder = 1
		icon.Parent = button
	end
	local label = Ui.text(text, opts.small and 13 or 14, "SemiBold", fgToken, {
		Name = "Label",
		Size = UDim2.fromOffset(0, height),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
	})
	label.Parent = button

	Ui.hover(button, function()
		Theme.tween(button, 0.16, { BackgroundTransparency = 0.12 })
	end, function()
		Theme.tween(button, 0.16, { BackgroundTransparency = 0 })
	end)
	pressable(button, corner)
	local enabled = true
	if onClick then
		button.MouseButton1Click:Connect(function()
			if enabled then
				onClick()
			end
		end)
	end

	local api = { instance = button, label = label }
	function api.setText(t)
		label.Text = t
	end
	function api.setIcon(name)
		if icon then
			icon:Destroy()
		end
		icon = DotText.icon(name, { pitch = opts.small and 2 or 2.25, dot = 2, color = fgToken })
		icon.LayoutOrder = 1
		icon.Parent = button
	end
	function api.setEnabled(value)
		enabled = value
		button.BackgroundTransparency = value and 0 or 0.65
		label.TextTransparency = value and 0 or 0.4
	end
	return api
end

-- Round icon button (40×40). opts.tonal gives it a surface3 background.
function Ui.iconButton(iconName, opts, onClick)
	opts = opts or {}
	local button = Ui.new("TextButton", {
		Name = opts.name or (iconName .. "IconButton"),
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.fromOffset(opts.size or 40, opts.size or 40),
		BackgroundTransparency = opts.tonal and 0 or 1,
		Theme = { BackgroundColor3 = "surface3" },
	})
	Ui.corner("pill").Parent = button
	local icon = DotText.icon(iconName, { pitch = 2.25, dot = 2, color = opts.tonal and "ink" or "ink2" })
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.Parent = button
	Ui.hover(button, function()
		Theme.tween(button, 0.16, { BackgroundTransparency = 0 })
		DotText.recolor(icon, "ink", true)
	end, function()
		if not opts.tonal then
			Theme.tween(button, 0.16, { BackgroundTransparency = 1 })
			DotText.recolor(icon, "ink2", true)
		end
	end)
	pressable(button)
	if onClick then
		button.MouseButton1Click:Connect(onClick)
	end
	return button
end

--[[
	Segmented control, Sono/Pixel style.
	options: { { value = "Encrypt", label = "Encrypt" }, ... }
	Returns { instance, set(value) }. onChange(value) fires on clicks only.
]]
function Ui.segmented(options, initial, onChange)
	local frame = Ui.new("Frame", {
		Name = "Segmented",
		Size = UDim2.fromOffset(0, 42),
		AutomaticSize = Enum.AutomaticSize.X,
		Theme = { BackgroundColor3 = "surface2" },
	})
	Ui.corner("pill").Parent = frame
	Ui.stroke("line").Parent = frame
	Ui.padding(4).Parent = frame
	Ui.list("x", 2).Parent = frame

	local buttons = {}
	local current

	local function paint(animate)
		for value, b in pairs(buttons) do
			local on = value == current
			Theme.bind(b.button, { BackgroundColor3 = on and "ink" or "surface2" }, animate)
			b.button.BackgroundTransparency = on and 0 or 1
			Theme.bind(b.label, { TextColor3 = on and "onInk" or "ink2" }, animate)
		end
	end

	for i, option in ipairs(options) do
		local button = Ui.new("TextButton", {
			Name = tostring(option.value),
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = i,
			Size = UDim2.fromOffset(0, 32),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Theme = { BackgroundColor3 = "surface2" },
			Parent = frame,
		})
		Ui.corner("pill").Parent = button
		Ui.padding(0, 16).Parent = button
		local label = Ui.text(option.label, 14, "Medium", "ink2", {
			Size = UDim2.fromOffset(0, 32),
			AutomaticSize = Enum.AutomaticSize.X,
		})
		label.Parent = button
		buttons[option.value] = { button = button, label = label }
		button.MouseButton1Click:Connect(function()
			if current ~= option.value then
				current = option.value
				paint(true)
				if onChange then
					onChange(option.value)
				end
			end
		end)
	end

	current = initial
	paint(false)

	return {
		instance = frame,
		set = function(value)
			if value ~= current then
				current = value
				paint(true)
			end
		end,
	}
end

--[[
	Text field: Sono's 48px rounded box with a line border that turns ink on focus.
	opts.multiline, opts.placeholder, opts.height, opts.pill, opts.readOnly
	Returns { instance, box, stroke, setInvalid(bool) }
]]
function Ui.field(opts)
	opts = opts or {}
	local frame = Ui.new("Frame", {
		Name = opts.name or "Field",
		Size = UDim2.new(1, 0, 0, opts.height or 48),
		Theme = { BackgroundColor3 = "surface2" },
	})
	Ui.corner(opts.pill and "pill" or Theme.radius.m).Parent = frame
	local stroke = Ui.stroke("line")
	stroke.Parent = frame

	local holder = frame
	if opts.multiline then
		holder = Ui.new("ScrollingFrame", {
			Name = "Scroll",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 4,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Theme = { ScrollBarImageColor3 = "surface3" },
			Parent = frame,
		})
		Ui.padding(14, opts.rightInset or 18, 14, opts.leftInset or 18).Parent = holder
	else
		Ui.padding(0, opts.rightInset or 18, 0, opts.leftInset or 18).Parent = frame
	end

	local box = Ui.new("TextBox", {
		Name = "Box",
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = "",
		PlaceholderText = opts.placeholder or "",
		TextSize = opts.textSize or 15,
		FontFace = Theme.font(opts.weight or "Regular"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = opts.multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
		MultiLine = opts.multiline or false,
		TextWrapped = opts.multiline or false,
		TextEditable = not opts.readOnly,
		Size = opts.multiline and UDim2.new(1, 0, 0, 20) or UDim2.fromScale(1, 1),
		AutomaticSize = opts.multiline and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
		Theme = { TextColor3 = "ink", PlaceholderColor3 = "ink3" },
		Parent = holder,
	})

	local invalid = false
	local function paintStroke(animate)
		local token = invalid and "red" or (box:IsFocused() and not opts.readOnly and "ink" or "line")
		Theme.bind(stroke, { Color = token }, animate)
	end
	box.Focused:Connect(function()
		paintStroke(true)
	end)
	box.FocusLost:Connect(function()
		paintStroke(true)
	end)

	return {
		instance = frame,
		box = box,
		stroke = stroke,
		setInvalid = function(value)
			if value ~= invalid then
				invalid = value
				paintStroke(true)
			end
		end,
	}
end

-- A toast host: call toast("Copied") to show a message at the bottom of `parent`.
function Ui.toastHost(parent)
	local current
	return function(message)
		if current then
			current:Destroy()
		end
		local toast = Ui.new("TextLabel", {
			Name = "Toast",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -16),
			Size = UDim2.fromOffset(0, 44),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = message,
			TextSize = 14,
			FontFace = Theme.font("Medium"),
			ZIndex = 50,
			Theme = { BackgroundColor3 = "ink", TextColor3 = "onInk" },
			Parent = parent,
		})
		Ui.corner(Theme.radius.s).Parent = toast
		Ui.padding(0, 20).Parent = toast
		current = toast
		-- rise in like Sono's toast
		toast.Position = UDim2.new(0.5, 0, 1, -4)
		toast.TextTransparency = 1
		toast.BackgroundTransparency = 1
		Theme.tween(toast, 0.26, { Position = UDim2.new(0.5, 0, 1, -16), TextTransparency = 0, BackgroundTransparency = 0 })
		task.delay(2.4, function()
			if current == toast then
				local t = Theme.tween(toast, 0.2, { TextTransparency = 1, BackgroundTransparency = 1 })
				t.Completed:Wait()
				if current == toast then
					toast:Destroy()
					current = nil
				end
			end
		end)
	end
end

return Ui
