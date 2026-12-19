--[[
	Sono's design tokens, ported to Roblox.

	Theme.bind(instance, { BackgroundColor3 = "surface", TextColor3 = "ink" }) paints an
	instance with palette colors and repaints it (with a fade) when the theme changes.
]]

local TweenService = game:GetService("TweenService")
local Signal = require(script.Parent:WaitForChild("Signal"))

local function hex(s)
	return Color3.fromRGB(tonumber(s:sub(2, 3), 16), tonumber(s:sub(4, 5), 16), tonumber(s:sub(6, 7), 16))
end

local Theme = {}

Theme.palettes = {
	Dark = {
		bg = hex("#000000"),
		surface = hex("#121212"),
		surface2 = hex("#1b1b1b"),
		surface3 = hex("#262626"),
		line = hex("#2b2b2b"),
		ink = hex("#ffffff"),
		ink2 = hex("#a1a1a1"),
		ink3 = hex("#5f5f5f"),
		onInk = hex("#000000"),
		red = hex("#ff3b30"),
		dotOff = hex("#232323"),
	},
	Light = {
		bg = hex("#ececec"),
		surface = hex("#f8f8f8"),
		surface2 = hex("#ffffff"),
		surface3 = hex("#e2e2e2"),
		line = hex("#d6d6d6"),
		ink = hex("#000000"),
		ink2 = hex("#5a5a5a"),
		ink3 = hex("#9b9b9b"),
		onInk = hex("#ffffff"),
		red = hex("#d71921"),
		dotOff = hex("#d3d3d3"),
	},
}

Theme.radius = { s = 12, m = 20, l = 28, pill = 999 }
Theme.rail = 88

-- cubic-bezier(0.2, 0, 0, 1) is close to Quint Out
Theme.ease = { style = Enum.EasingStyle.Quint, direction = Enum.EasingDirection.Out }

Theme.name = "Dark"
Theme.colors = Theme.palettes.Dark
Theme.reducedMotion = false
Theme.Changed = Signal.new()

local fontFamily = "rbxasset://fonts/families/BuilderSans.json"

function Theme.setFontFamily(family)
	fontFamily = family
end

-- weight: "Regular" | "Medium" | "SemiBold" | "Bold"
function Theme.font(weight)
	return Font.new(fontFamily, Enum.FontWeight[weight or "Regular"])
end

function Theme.tweenInfo(seconds)
	if Theme.reducedMotion then
		seconds = 0
	end
	return TweenInfo.new(seconds, Theme.ease.style, Theme.ease.direction)
end

function Theme.tween(instance, seconds, goals)
	local tween = TweenService:Create(instance, Theme.tweenInfo(seconds), goals)
	tween:Play()
	return tween
end

local bound = setmetatable({}, { __mode = "k" })

local function paint(instance, map, animate)
	local goals = {}
	for property, token in pairs(map) do
		goals[property] = Theme.colors[token]
	end
	if animate then
		Theme.tween(instance, 0.24, goals)
	else
		for property, value in pairs(goals) do
			instance[property] = value
		end
	end
end

-- animate = true fades to the new colors (use it for state changes like selected/hover)
function Theme.bind(instance, map, animate)
	local existing = bound[instance]
	if existing then
		for property, token in pairs(map) do
			existing[property] = token
		end
	else
		bound[instance] = map
	end
	paint(instance, map, animate)
	return instance
end

function Theme.color(token)
	return Theme.colors[token]
end

function Theme.set(name)
	if not Theme.palettes[name] or name == Theme.name then
		return
	end
	Theme.name = name
	Theme.colors = Theme.palettes[name]
	for instance, map in pairs(bound) do
		if instance.Parent then
			paint(instance, map, true)
		end
	end
	Theme.Changed:Fire(name)
end

return Theme
