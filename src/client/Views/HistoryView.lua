-- History: the last runs. Click one to load it back into Cipher.

local Client = script.Parent.Parent
local Theme = require(Client:WaitForChild("Theme"))
local Ui = require(Client:WaitForChild("Ui"))
local DotText = require(Client:WaitForChild("DotText"))

local function ago(t)
	local s = os.time() - t
	if s < 10 then
		return "just now"
	elseif s < 60 then
		return s .. "s ago"
	elseif s < 3600 then
		return math.floor(s / 60) .. "m ago"
	end
	return math.floor(s / 3600) .. "h ago"
end

local function oneLine(s, max)
	s = string.gsub(s, "%s+", " ")
	if #s > max then
		s = string.sub(s, 1, max) .. "…"
	end
	return s
end

return function(ctx)
	local store, registry = ctx.store, ctx.registry

	local root = Ui.new("Frame", { Name = "HistoryView", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
	local header = Ui.new("Frame", {
		Name = "Header",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(36, 28),
		Size = UDim2.new(1, -72, 0, 44),
		Parent = root,
	})
	local title = DotText.new("History", { pitch = 4, dot = 3 })
	title.AnchorPoint = Vector2.new(0, 0.5)
	title.Position = UDim2.fromScale(0, 0.5)
	title.Parent = header
	local clear = Ui.button("Clear", { style = "tonal", small = true }, function()
		ctx.clearHistory()
		ctx.toast("History cleared")
	end)
	clear.instance.AnchorPoint = Vector2.new(1, 0.5)
	clear.instance.Position = UDim2.fromScale(1, 0.5)
	clear.instance.Parent = header

	local scroll = Ui.new("ScrollingFrame", {
		Name = "List",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 92),
		Size = UDim2.new(1, 0, 1, -92),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Theme = { ScrollBarImageColor3 = "surface3" },
		Parent = root,
	})
	Ui.padding(0, 36, 28, 36).Parent = scroll
	Ui.list("y", 10).Parent = scroll

	local function rebuild(history)
		for _, child in ipairs(scroll:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		clear.instance.Visible = #history > 0
		if #history == 0 then
			local empty = Ui.new("Frame", {
				Name = "Empty",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 120),
				Parent = scroll,
			})
			Ui.text("Nothing here yet", 15, "SemiBold", "ink", { Parent = empty })
			Ui.text("Whatever you encrypt or decrypt shows up here, so you can get back to it.", 13, "Regular", "ink2", {
				Position = UDim2.fromOffset(0, 24),
				Parent = empty,
			})
			return
		end
		for i, entry in ipairs(history) do
			local cipher = registry:get(entry.cipher)
			local row = Ui.new("TextButton", {
				Name = "Entry" .. i,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, 72),
				Theme = { BackgroundColor3 = "surface2" },
				Parent = scroll,
			})
			Ui.corner(Theme.radius.m).Parent = row
			Ui.stroke("line").Parent = row
			Ui.padding(14, 20, 14, 20).Parent = row
			local name = (cipher and cipher.DisplayName or entry.cipher) .. "  ·  " .. entry.mode .. (entry.key and ("  ·  key " .. oneLine(entry.key, 20)) or "")
			Ui.text(name, 14, "SemiBold", "ink", { Size = UDim2.new(1, -90, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
			Ui.text(ago(entry.time), 12, "Medium", "ink3", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.fromOffset(80, 20),
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = row,
			})
			local line = Ui.text("", 13, "Regular", "ink2", {
				Position = UDim2.fromOffset(0, 24),
				Size = UDim2.new(1, 0, 0, 20),
				TextTruncate = Enum.TextTruncate.AtEnd,
				RichText = false,
				Parent = row,
			})
			line.Text = oneLine(entry.input, 60) .. "   →   " .. oneLine(entry.output, 80)
			Ui.hover(row, function()
				Theme.bind(row, { BackgroundColor3 = "surface3" }, true)
			end, function()
				Theme.bind(row, { BackgroundColor3 = "surface2" }, true)
			end)
			row.MouseButton1Click:Connect(function()
				ctx.loadHistory(entry)
			end)
		end
	end

	store:watch("history", rebuild)

	return {
		instance = root,
		shown = function()
			rebuild(store:get("history")) -- refresh the "ago" labels
		end,
	}
end
