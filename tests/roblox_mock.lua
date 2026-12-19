--[[
	A small fake of the Roblox API, enough to build the whole UI in plain Lua 5.1.
	Setting a property a class doesn't have is an error, just like in Roblox, so typos
	and wrong properties get caught by the smoke test.
]]

local Mock = {}

---------------------------------------------------------------- signals
local function newSignal()
	local s = { handlers = {} }
	function s:Connect(fn)
		table.insert(self.handlers, fn)
		local handlers = self.handlers
		return {
			Disconnect = function()
				for i, h in ipairs(handlers) do
					if h == fn then
						table.remove(handlers, i)
						return
					end
				end
			end,
		}
	end
	function s:Once(fn)
		local c
		c = self:Connect(function(...)
			c.Disconnect()
			fn(...)
		end)
		return c
	end
	function s:Wait() end
	function s:Fire(...)
		local list = {}
		for i, h in ipairs(self.handlers) do
			list[i] = h
		end
		for _, h in ipairs(list) do
			h(...)
		end
	end
	return s
end
Mock.newSignal = newSignal

---------------------------------------------------------------- datatypes
local function enumItem(enumType, name)
	return setmetatable({ Name = name, EnumType = enumType }, {
		__tostring = function()
			return "Enum." .. enumType .. "." .. name
		end,
	})
end

Enum = setmetatable({}, {
	__index = function(t, enumType)
		local items = setmetatable({}, {
			__index = function(items, name)
				local item = enumItem(enumType, name)
				rawset(items, name, item)
				return item
			end,
		})
		rawset(t, enumType, items)
		return items
	end,
})

local Vector2mt = {}
Vector2mt.__index = Vector2mt
Vector2mt.__sub = function(a, b)
	return Vector2.new(a.X - b.X, a.Y - b.Y)
end
Vector2mt.__add = function(a, b)
	return Vector2.new(a.X + b.X, a.Y + b.Y)
end
Vector2mt.__eq = function(a, b)
	return a.X == b.X and a.Y == b.Y
end
Vector2 = {
	new = function(x, y)
		return setmetatable({ X = x or 0, Y = y or 0, _type = "Vector2" }, Vector2mt)
	end,
}

UDim = {
	new = function(s, o)
		return { Scale = s or 0, Offset = o or 0, _type = "UDim" }
	end,
}
UDim2 = {
	new = function(xs, xo, ys, yo)
		return { X = UDim.new(xs, xo), Y = UDim.new(ys, yo), _type = "UDim2" }
	end,
	fromOffset = function(x, y)
		return UDim2.new(0, x or 0, 0, y or 0)
	end,
	fromScale = function(x, y)
		return UDim2.new(x or 0, 0, y or 0, 0)
	end,
}

local Color3mt = {
	__eq = function(a, b)
		return a.R == b.R and a.G == b.G and a.B == b.B
	end,
}
Color3 = {
	fromRGB = function(r, g, b)
		return setmetatable({ R = r / 255, G = g / 255, B = b / 255, _type = "Color3" }, Color3mt)
	end,
}

Font = {
	new = function(family, weight)
		return { Family = family, Weight = weight, _type = "Font" }
	end,
}
TweenInfo = {
	new = function(t, style, dir)
		return { Time = t, EasingStyle = style, EasingDirection = dir }
	end,
}

Random = {
	new = function()
		return {
			NextInteger = function(_, a, b)
				return math.random(a, b)
			end,
		}
	end,
}

math.clamp = function(x, lo, hi)
	return math.max(lo, math.min(hi, x))
end

function warn(...)
	io.stderr:write("warn: " .. table.concat({ ... }, " ") .. "\n")
end

---------------------------------------------------------------- task scheduler
local queue = {}
Mock.clock = 0
task = {
	delay = function(seconds, fn, ...)
		local args = { ... }
		table.insert(queue, {
			due = Mock.clock + (seconds or 0),
			fn = function()
				fn(unpack(args))
			end,
		})
	end,
	spawn = function(fn, ...)
		fn(...)
	end,
	wait = function() end,
}
-- moves the fake clock forward (default 1 second) and runs whatever came due,
-- including things scheduled while running
function Mock.flush(seconds)
	Mock.clock = Mock.clock + (seconds or 1)
	local guard = 0
	while true do
		local index
		for i, item in ipairs(queue) do
			if item.due <= Mock.clock and (not index or item.due < queue[index].due) then
				index = i
			end
		end
		if not index then
			break
		end
		guard = guard + 1
		assert(guard < 10000, "task queue never empties")
		table.remove(queue, index).fn()
	end
end

---------------------------------------------------------------- instances
local GUI = {
	"Name", "Parent", "Size", "Position", "AnchorPoint", "BackgroundColor3", "BackgroundTransparency",
	"BorderSizePixel", "Visible", "ZIndex", "LayoutOrder", "AutomaticSize", "ClipsDescendants", "Active",
	"Rotation", "SizeConstraint",
}
local TEXT = {
	"Text", "TextSize", "FontFace", "TextColor3", "TextTransparency", "TextXAlignment", "TextYAlignment",
	"TextWrapped", "TextTruncate", "RichText", "TextScaled",
}
local function merge(...)
	local set = {}
	for _, list in ipairs({ ... }) do
		for _, k in ipairs(list) do
			set[k] = true
		end
	end
	return set
end

local CLASSES = {
	Frame = { props = merge(GUI), gui = true },
	TextLabel = { props = merge(GUI, TEXT), gui = true },
	TextButton = { props = merge(GUI, TEXT, { "AutoButtonColor" }), gui = true, button = true },
	TextBox = {
		props = merge(GUI, TEXT, { "ClearTextOnFocus", "PlaceholderText", "PlaceholderColor3", "MultiLine", "TextEditable", "SelectionStart", "CursorPosition" }),
		gui = true,
		box = true,
	},
	ScrollingFrame = {
		props = merge(GUI, { "CanvasSize", "AutomaticCanvasSize", "ScrollBarThickness", "ScrollingDirection", "ScrollBarImageColor3", "CanvasPosition" }),
		gui = true,
	},
	ScreenGui = { props = merge({ "Name", "Parent", "ResetOnSpawn", "IgnoreGuiInset", "ZIndexBehavior", "DisplayOrder", "Enabled" }) },
	UICorner = { props = merge({ "Name", "Parent", "CornerRadius" }) },
	UIStroke = { props = merge({ "Name", "Parent", "ApplyStrokeMode", "Thickness", "Color", "Transparency" }) },
	UIPadding = { props = merge({ "Name", "Parent", "PaddingTop", "PaddingRight", "PaddingBottom", "PaddingLeft" }) },
	UIListLayout = { props = merge({ "Name", "Parent", "FillDirection", "Padding", "SortOrder", "VerticalAlignment", "HorizontalAlignment" }) },
	UIGridLayout = { props = merge({ "Name", "Parent", "CellSize", "CellPadding", "SortOrder" }) },
	UIScale = { props = merge({ "Name", "Parent", "Scale" }) },
	BindableEvent = { props = merge({ "Name", "Parent" }), events = { "Event" } },
	Folder = { props = merge({ "Name", "Parent" }) },
	PlayerGui = { props = merge({ "Name", "Parent" }) },
	Camera = { props = merge({ "Name", "Parent", "ViewportSize" }) },
}

local GUI_EVENTS = { "InputBegan", "InputChanged", "InputEnded", "MouseEnter", "MouseLeave" }
local BUTTON_EVENTS = { "MouseButton1Click", "MouseButton1Down", "MouseButton1Up" }
local BOX_EVENTS = { "Focused", "FocusLost" }

local Instance_ = {}
Mock.all = {}

local methods = {}

function methods:GetChildren()
	local list = {}
	for i, c in ipairs(rawget(self, "_children")) do
		list[i] = c
	end
	return list
end
function methods:GetDescendants()
	local list = {}
	local function walk(node)
		for _, c in ipairs(rawget(node, "_children")) do
			list[#list + 1] = c
			walk(c)
		end
	end
	walk(self)
	return list
end
function methods:FindFirstChild(name, recursive)
	for _, c in ipairs(rawget(self, "_children")) do
		if c.Name == name then
			return c
		end
	end
	if recursive then
		for _, c in ipairs(rawget(self, "_children")) do
			local found = c:FindFirstChild(name, true)
			if found then
				return found
			end
		end
	end
end
function methods:FindFirstChildOfClass(className)
	for _, c in ipairs(rawget(self, "_children")) do
		if c.ClassName == className then
			return c
		end
	end
end
function methods:WaitForChild(name)
	local c = self:FindFirstChild(name)
	assert(c, "WaitForChild would hang: " .. tostring(self.Name) .. " has no " .. name)
	return c
end
function methods:IsA(className)
	if className == "GuiObject" then
		return CLASSES[self.ClassName] ~= nil and CLASSES[self.ClassName].gui == true
	end
	return self.ClassName == className
end
function methods:Destroy()
	self.Parent = nil
	rawset(self, "_destroyed", true)
end
function methods:GetPropertyChangedSignal(prop)
	local signals = rawget(self, "_propSignals")
	if not signals[prop] then
		signals[prop] = newSignal()
	end
	return signals[prop]
end
function methods:SetAttribute(k, v)
	rawget(self, "_attributes")[k] = v
end
function methods:GetAttribute(k)
	return rawget(self, "_attributes")[k]
end
function methods:CaptureFocus()
	Mock.focused = self
	self.Focused:Fire()
end
function methods:ReleaseFocus()
	if Mock.focused == self then
		Mock.focused = nil
		self.FocusLost:Fire(false)
	end
end
function methods:IsFocused()
	return Mock.focused == self
end
function methods:GetFullName()
	local parts = {}
	local node = self
	while node do
		table.insert(parts, 1, node.Name)
		node = rawget(node, "_props").Parent
	end
	return table.concat(parts, ".")
end

local mt = {}
mt.__index = function(self, key)
	if methods[key] then
		return methods[key]
	end
	local events = rawget(self, "_events")
	if events[key] then
		return events[key]
	end
	if key == "AbsoluteSize" then
		return Vector2.new(800, 560)
	end
	local props = rawget(self, "_props")
	if props[key] ~= nil then
		return props[key]
	end
	local child = methods.FindFirstChild(self, key)
	if child then
		return child
	end
	local class = CLASSES[rawget(self, "ClassName")]
	if class and class.props[key] then
		return nil
	end
	error(string.format("%s is not a valid member of %s", tostring(key), rawget(self, "ClassName")), 2)
end
mt.__newindex = function(self, key, value)
	local class = CLASSES[rawget(self, "ClassName")]
	if not class.props[key] then
		error(string.format("%s is not a valid property of %s", tostring(key), rawget(self, "ClassName")), 2)
	end
	local props = rawget(self, "_props")
	if key == "Parent" then
		local old = props.Parent
		if old then
			local siblings = rawget(old, "_children")
			for i, c in ipairs(siblings) do
				if c == self then
					table.remove(siblings, i)
					break
				end
			end
		end
		if value then
			table.insert(rawget(value, "_children"), self)
		end
	end
	local changed = props[key] ~= value
	props[key] = value
	if changed then
		local signal = rawget(self, "_propSignals")[key]
		if signal then
			signal:Fire()
		end
	end
end
mt.__tostring = function(self)
	return rawget(self, "_props").Name or rawget(self, "ClassName")
end

function Instance_.new(className)
	local class = CLASSES[className]
	assert(class, "mock doesn't know class " .. className)
	local inst = setmetatable({
		ClassName = className,
		_props = { Name = className },
		_children = {},
		_events = {},
		_propSignals = {},
		_attributes = {},
	}, mt)
	local events = rawget(inst, "_events")
	for _, e in ipairs(class.events or {}) do
		events[e] = newSignal()
	end
	if class.gui then
		for _, e in ipairs(GUI_EVENTS) do
			events[e] = newSignal()
		end
		events.Changed = newSignal()
	end
	if class.button then
		for _, e in ipairs(BUTTON_EVENTS) do
			events[e] = newSignal()
		end
	end
	if class.box then
		for _, e in ipairs(BOX_EVENTS) do
			events[e] = newSignal()
		end
	end
	table.insert(Mock.all, inst)
	return inst
end
Instance = Instance_

---------------------------------------------------------------- services
local TweenService = {
	Create = function(_, inst, _, goals)
		local tween = { Completed = newSignal() }
		-- like Roblox, values land now-ish but Completed fires after the tween's time
		function tween:Play()
			for k, v in pairs(goals) do
				inst[k] = v
			end
			local completed = self.Completed
			task.delay(0.3, function()
				completed:Fire(Enum.PlaybackState.Completed)
			end)
		end
		return tween
	end,
}

local playerGui = Instance_.new("PlayerGui")
playerGui.Name = "PlayerGui"
local player = { Name = "Tester", WaitForChild = function(_, name)
	assert(name == "PlayerGui")
	return playerGui
end }
Mock.playerGui = playerGui

local UserInputService = { InputBegan = newSignal(), InputChanged = newSignal() }
Mock.UserInputService = UserInputService

local replicatedStorage = { _children = {} }
Mock.ReplicatedStorage = replicatedStorage

local camera = Instance_.new("Camera")
camera.ViewportSize = Vector2.new(1920, 1080)
workspace = setmetatable({ CurrentCamera = camera }, {
	__index = {
		GetPropertyChangedSignal = function()
			return newSignal()
		end,
	},
})

game = {
	GetService = function(_, name)
		if name == "TweenService" then
			return TweenService
		elseif name == "Players" then
			return { LocalPlayer = player }
		elseif name == "UserInputService" then
			return UserInputService
		elseif name == "ReplicatedStorage" then
			return Mock.ReplicatedStorage
		end
		error("mock has no service " .. name)
	end,
}

return Mock
