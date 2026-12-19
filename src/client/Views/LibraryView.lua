--[[
	Library: every cipher as a card, grouped by kind, with search.
	Like Sono's Library, but for ciphers. Click a card to use it.
]]

local Client = script.Parent.Parent
local Theme = require(Client:WaitForChild("Theme"))
local Ui = require(Client:WaitForChild("Ui"))
local DotText = require(Client:WaitForChild("DotText"))

return function(ctx)
	local store, registry = ctx.store, ctx.registry

	local root = Ui.new("Frame", { Name = "LibraryView", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })

	---------------------------------------------------------------- header
	local header = Ui.new("Frame", {
		Name = "Header",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(36, 28),
		Size = UDim2.new(1, -72, 0, 44),
		Parent = root,
	})
	local title = DotText.new("Library", { pitch = 4, dot = 3 })
	title.AnchorPoint = Vector2.new(0, 0.5)
	title.Position = UDim2.fromScale(0, 0.5)
	title.Parent = header
	local count = DotText.new(tostring(registry:count()), { pitch = 2.5, dot = 2, color = "ink3" })
	count.AnchorPoint = Vector2.new(0, 0.5)
	count.Position = UDim2.new(0, title.Size.X.Offset + 14, 0.5, 4)
	count.Parent = header

	local search = Ui.field({ name = "Search", pill = true, height = 40, leftInset = 42, placeholder = "Search ciphers" })
	search.instance.AnchorPoint = Vector2.new(1, 0.5)
	search.instance.Position = UDim2.fromScale(1, 0.5)
	search.instance.Size = UDim2.fromOffset(280, 40)
	search.instance.Parent = header
	local searchIcon = DotText.icon("search", { pitch = 2, dot = 2, color = "ink3" })
	searchIcon.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.Position = UDim2.new(0, -26, 0.5, 0)
	searchIcon.Parent = search.instance

	---------------------------------------------------------------- list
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
	Ui.list("y", 22).Parent = scroll

	local cards = {} -- name -> { stroke, dot }

	local function paintSelection(animate)
		local selected = store:get("cipher")
		for name, card in pairs(cards) do
			local on = name == selected
			Theme.bind(card.stroke, { Color = on and "ink" or "line" }, animate)
			card.dot.Visible = on
		end
	end

	local function makeCard(cipher, order)
		local card = Ui.new("TextButton", {
			Name = cipher.Name,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = order,
			Theme = { BackgroundColor3 = "surface2" },
		})
		Ui.corner(Theme.radius.m).Parent = card
		local stroke = Ui.stroke("line")
		stroke.Parent = card
		Ui.padding(14, 18, 12, 18).Parent = card

		Ui.text(cipher.DisplayName, 15, "SemiBold", "ink", {
			Size = UDim2.new(1, -16, 0, 20),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = card,
		})
		Ui.text(cipher.Description, 12, "Regular", "ink2", {
			Position = UDim2.fromOffset(0, 22),
			Size = UDim2.new(1, 0, 0, 32),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = card,
		})
		Ui.text(cipher.Keyed and ("Key: " .. string.lower(cipher.Key.Label)) or "No key", 12, "Medium", "ink3", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 16),
			Parent = card,
		})
		local dot = Ui.new("Frame", {
			Name = "Selected",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 5),
			Size = UDim2.fromOffset(8, 8),
			Visible = false,
			Theme = { BackgroundColor3 = "red" },
			Parent = card,
		})
		Ui.corner("pill").Parent = dot

		Ui.hover(card, function()
			Theme.bind(card, { BackgroundColor3 = "surface3" }, true)
		end, function()
			Theme.bind(card, { BackgroundColor3 = "surface2" }, true)
		end)
		card.MouseButton1Click:Connect(function()
			store:set("cipher", cipher.Name)
			ctx.navigate("Cipher")
		end)
		cards[cipher.Name] = { stroke = stroke, dot = dot }
		return card
	end

	local firstMatch
	local function rebuild(query)
		for _, child in ipairs(scroll:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		cards = {}
		firstMatch = nil
		local groups = registry:groups(query)
		if #groups == 0 then
			Ui.text("Nothing matches \"" .. query .. "\".", 14, "Regular", "ink2", { Parent = scroll })
			return
		end
		for i, group in ipairs(groups) do
			local section = Ui.new("Frame", {
				Name = group.name,
				BackgroundTransparency = 1,
				LayoutOrder = i,
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = scroll,
			})
			Ui.list("y", 10).Parent = section
			Ui.text(group.name .. "  ·  " .. #group.ciphers, 13, "Medium", "ink2", { LayoutOrder = 0, Parent = section })
			local grid = Ui.new("Frame", {
				Name = "Grid",
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = section,
			})
			local layout = Instance.new("UIGridLayout")
			layout.CellSize = UDim2.new(1 / 3, -8, 0, 104)
			layout.CellPadding = UDim2.fromOffset(12, 12)
			layout.SortOrder = Enum.SortOrder.LayoutOrder
			layout.Parent = grid
			for j, cipher in ipairs(group.ciphers) do
				firstMatch = firstMatch or cipher
				makeCard(cipher, j).Parent = grid
			end
		end
		paintSelection(false)
	end

	local searchToken = 0
	search.box:GetPropertyChangedSignal("Text"):Connect(function()
		searchToken = searchToken + 1
		local mine = searchToken
		task.delay(0.1, function()
			if mine == searchToken then
				rebuild(search.box.Text)
				scroll.CanvasPosition = Vector2.new(0, 0)
			end
		end)
	end)
	search.box.FocusLost:Connect(function(enterPressed)
		if enterPressed and firstMatch and search.box.Text ~= "" then
			store:set("cipher", firstMatch.Name)
			ctx.navigate("Cipher")
		end
	end)

	rebuild("")
	store:watch("cipher", function()
		paintSelection(true)
	end)

	return { instance = root, shown = function() end }
end
