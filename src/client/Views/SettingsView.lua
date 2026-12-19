-- Settings: theme, live output, motion and the corner button.

local Client = script.Parent.Parent
local Theme = require(Client:WaitForChild("Theme"))
local Ui = require(Client:WaitForChild("Ui"))
local DotText = require(Client:WaitForChild("DotText"))

return function(ctx)
	local store = ctx.store

	local root = Ui.new("Frame", { Name = "SettingsView", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
	local title = DotText.new("Settings", { pitch = 4, dot = 3 })
	title.Position = UDim2.fromOffset(36, 36)
	title.Parent = root

	local list = Ui.new("ScrollingFrame", {
		Name = "Rows",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 92),
		Size = UDim2.new(1, 0, 1, -92),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 4,
		Theme = { ScrollBarImageColor3 = "surface3" },
		Parent = root,
	})
	Ui.padding(0, 36, 28, 36).Parent = list
	Ui.list("y", 10).Parent = list

	local order = 0
	local function row(label, sub, control)
		order = order + 1
		local frame = Ui.new("Frame", {
			Name = label,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 72),
			Theme = { BackgroundColor3 = "surface2" },
			Parent = list,
		})
		Ui.corner(Theme.radius.m).Parent = frame
		Ui.stroke("line").Parent = frame
		Ui.padding(0, 16, 0, 22).Parent = frame
		Ui.text(label, 15, "SemiBold", "ink", { Position = UDim2.fromOffset(0, 15), Size = UDim2.new(1, -260, 0, 20), Parent = frame })
		Ui.text(sub, 13, "Regular", "ink2", {
			Position = UDim2.fromOffset(0, 37),
			Size = UDim2.new(1, -260, 0, 18),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = frame,
		})
		control.AnchorPoint = Vector2.new(1, 0.5)
		control.Position = UDim2.fromScale(1, 0.5)
		control.Parent = frame
	end

	local function toggle(key, options)
		local seg = Ui.segmented(options, store:get(key), function(value)
			store:set(key, value)
		end)
		store:watch(key, seg.set)
		return seg.instance
	end

	row("Theme", "Same two looks as Sono.", toggle("theme", {
		{ value = "Dark", label = "Dark" },
		{ value = "Light", label = "Light" },
	}))
	row("Live output", "Update the result while you type, or wait for Run.", toggle("live", {
		{ value = true, label = "On" },
		{ value = false, label = "Off" },
	}))
	row("Motion", "Turn animations down if they get in the way.", toggle("reducedMotion", {
		{ value = false, label = "Full" },
		{ value = true, label = "Reduced" },
	}))
	row("Corner button", "The small Cipher pill that opens this window.", toggle("launcher", {
		{ value = true, label = "Show" },
		{ value = false, label = "Hide" },
	}))

	local keyName = ctx.config.ToggleKey and ctx.config.ToggleKey.Name or "none"
	local keyChip = Ui.text(keyName, 14, "SemiBold", "ink", {
		Name = "KeyChip",
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		TextXAlignment = Enum.TextXAlignment.Center,
		BackgroundTransparency = 0,
	})
	Theme.bind(keyChip, { BackgroundColor3 = "surface3" })
	Ui.corner("pill").Parent = keyChip
	Ui.padding(0, 16).Parent = keyChip
	row("Shortcut", "Opens and closes Cipher. Change it in Config.", keyChip)

	order = order + 1
	Ui.text(ctx.registry:count() .. " ciphers loaded  ·  Cipher Controller 2.0  ·  look borrowed from Sono", 12, "Regular", "ink3", {
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 30),
		Parent = list,
	})

	return { instance = root, shown = function() end }
end
