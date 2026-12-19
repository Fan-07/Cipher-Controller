--[[
	Cipher: the main screen. Pick a mode, type, see the result live.

	┌ Cipher ·····························  [Encrypt | Decrypt] ┐
	│ Vigenère                               (swap) [Library]  │
	│ Shifts each letter by…                                   │
	│ ┌ message ──────────────────────────────────────────────┐│
	│ └───────────────────────────────────────────── 42 chars ┘│
	│ ( Keyword  LEMON                         )   [Random]    │
	│ ::::::::::::::::::::::::::  letter frequency  IoC 0.066  │
	│ ┌ output ───────────────────────────────────── [Copy] ──┐│
	│ └───────────────────────────────────────────────────────┘│
]]

local Client = script.Parent.Parent
local Theme = require(Client:WaitForChild("Theme"))
local Ui = require(Client:WaitForChild("Ui"))
local DotText = require(Client:WaitForChild("DotText"))
local Frequency = require(Client:WaitForChild("Frequency"))

local PAD_X, PAD_TOP, PAD_BOTTOM = 36, 28, 24
local GAP = 16

return function(ctx)
	local store, registry, Registry = ctx.store, ctx.registry, ctx.Registry

	local root = Ui.new("Frame", {
		Name = "CipherView",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	})
	local body = Ui.new("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(PAD_X, PAD_TOP),
		Size = UDim2.new(1, -PAD_X * 2, 1, -(PAD_TOP + PAD_BOTTOM)),
		Parent = root,
	})

	---------------------------------------------------------------- header
	local header = Ui.new("Frame", { Name = "Header", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44), Parent = body })
	local title = DotText.new("Cipher", { pitch = 4, dot = 3 })
	title.AnchorPoint = Vector2.new(0, 0.5)
	title.Position = UDim2.fromScale(0, 0.5)
	title.Parent = header

	local modeToggle = Ui.segmented({
		{ value = "Encrypt", label = "Encrypt" },
		{ value = "Decrypt", label = "Decrypt" },
	}, store:get("mode"), function(value)
		store:set("mode", value)
	end)
	modeToggle.instance.AnchorPoint = Vector2.new(1, 0.5)
	modeToggle.instance.Position = UDim2.fromScale(1, 0.5)
	modeToggle.instance.Parent = header

	---------------------------------------------------------------- cipher info row
	local info = Ui.new("Frame", { Name = "Info", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), Parent = body })
	local nameLabel = Ui.text("", 15, "SemiBold", "ink", {
		Name = "CipherName",
		Size = UDim2.new(1, -230, 0, 20),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = info,
	})
	local descLabel = Ui.text("", 13, "Regular", "ink2", {
		Name = "Description",
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, -230, 0, 20),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = info,
	})
	local infoButtons = Ui.new("Frame", {
		Name = "Actions",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(220, 40),
		Parent = info,
	})
	local actionsLayout = Ui.list("x", 8, "right")
	actionsLayout.Parent = infoButtons

	---------------------------------------------------------------- input
	local input = Ui.field({ name = "Input", multiline = true, height = 128, placeholder = "Type or paste a message", rightInset = 18 })
	input.instance.Parent = body
	local counter = Ui.text("", 12, "Medium", "ink3", {
		Name = "Counter",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -14, 1, -8),
		Size = UDim2.fromOffset(120, 16),
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 2,
		Parent = input.instance,
	})

	---------------------------------------------------------------- key row
	local keyRow = Ui.new("Frame", { Name = "KeyRow", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48), Parent = body })
	local keyField = Ui.field({ name = "KeyField", pill = true, height = 48, leftInset = 110, placeholder = "" })
	keyField.instance.Size = UDim2.new(1, -132, 0, 48)
	keyField.instance.Parent = keyRow
	local keyLabel = Ui.text("Key", 13, "SemiBold", "ink2", {
		Name = "KeyLabel",
		Position = UDim2.fromOffset(-92, 0),
		Size = UDim2.new(0, 84, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = keyField.instance,
	})
	local randomButton = Ui.button("Random", { style = "tonal", icon = "dice" }, function()
		local cipher = registry:get(store:get("cipher"))
		if cipher and cipher.RandomKey then
			local ok, key = pcall(cipher.RandomKey, ctx.rng)
			if ok and key then
				keyField.box.Text = tostring(key)
			end
		end
	end)
	randomButton.instance.AnchorPoint = Vector2.new(1, 0.5)
	randomButton.instance.Position = UDim2.fromScale(1, 0.5)
	randomButton.instance.Parent = keyRow

	---------------------------------------------------------------- frequency
	local freqRow = Ui.new("Frame", { Name = "FrequencyRow", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 82), Parent = body })
	local freq = Frequency.new({ pitch = 11, dot = 7 })
	freq.instance.Position = UDim2.fromOffset(4, 6)
	freq.instance.Parent = freqRow
	local freqTitle = Ui.text("Letters in the output", 13, "SemiBold", "ink", {
		Position = UDim2.new(0, 26 * 11 + 28, 0, 8),
		Size = UDim2.new(1, -(26 * 11 + 28), 0, 18),
		Parent = freqRow,
	})
	local freqStats = Ui.text("", 13, "Regular", "ink2", {
		Name = "Stats",
		Position = UDim2.new(0, 26 * 11 + 28, 0, 28),
		Size = UDim2.new(1, -(26 * 11 + 28), 0, 40),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = freqRow,
	})

	---------------------------------------------------------------- output card
	local output = Ui.new("Frame", {
		Name = "Output",
		Size = UDim2.new(1, 0, 0, 140),
		Theme = { BackgroundColor3 = "surface2" },
		Parent = body,
	})
	Ui.corner(Theme.radius.m).Parent = output
	local outputStroke = Ui.stroke("line")
	outputStroke.Parent = output

	local outputScroll = Ui.new("ScrollingFrame", {
		Name = "Scroll",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -150, 1, 0),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Theme = { ScrollBarImageColor3 = "surface3" },
		Parent = output,
	})
	Ui.padding(18, 8, 18, 22).Parent = outputScroll
	-- a read-only TextBox so the text can be selected and copied with Ctrl+C
	local outputBox = Ui.new("TextBox", {
		Name = "Text",
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		TextEditable = false,
		MultiLine = true,
		TextWrapped = true,
		Text = "",
		TextSize = 16,
		FontFace = Theme.font("Regular"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, 0, 0, 20),
		AutomaticSize = Enum.AutomaticSize.Y,
		Theme = { TextColor3 = "ink" },
		Parent = outputScroll,
	})
	local errorDot = Ui.new("Frame", {
		Name = "ErrorDot",
		Size = UDim2.fromOffset(8, 8),
		Position = UDim2.fromOffset(22, 25),
		Visible = false,
		Theme = { BackgroundColor3 = "red" },
		Parent = output,
	})
	Ui.corner("pill").Parent = errorDot
	local noteLabel = Ui.text("", 12, "Regular", "ink3", {
		Name = "Note",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 22, 1, -10),
		Size = UDim2.new(1, -170, 0, 16),
		Visible = false,
		Parent = output,
	})

	local outputActions = Ui.new("Frame", {
		Name = "Actions",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 16),
		Size = UDim2.fromOffset(130, 80),
		Parent = output,
	})
	local outputLayout = Ui.list("y", 8)
	outputLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	outputLayout.Parent = outputActions

	---------------------------------------------------------------- state
	local state = {
		lastOk = false,
		lastResult = nil,
		keys = {}, -- remembers the key typed for each cipher
		stale = false,
	}

	local function currentCipher()
		return registry:get(store:get("cipher"))
	end

	local function setOutput(kind, text, note)
		-- kind: "result" | "error" | "idle" | "stale"
		errorDot.Visible = kind == "error"
		local pad = outputScroll:FindFirstChildOfClass("UIPadding")
		pad.PaddingLeft = UDim.new(0, kind == "error" and 40 or 22)
		outputBox.Text = text
		Theme.bind(outputBox, { TextColor3 = (kind == "error" and "red") or (kind == "result" and "ink") or "ink3" }, true)
		noteLabel.Visible = note ~= nil
		noteLabel.Text = note or ""
	end

	local function updateFrequency()
		local text = state.lastOk and state.lastResult or ""
		freq.update(text)
		local _, total, top, ioc = Frequency.analyze(text)
		if total == 0 then
			freqStats.Text = "Run something to see which letters show up most."
		else
			local parts = { total .. (total == 1 and " letter" or " letters") }
			if top then
				parts[#parts + 1] = "most common " .. string.char(64 + top)
			end
			if ioc then
				parts[#parts + 1] = string.format("IoC %.3f", ioc)
			end
			freqStats.Text = table.concat(parts, "  ·  ")
				.. (ioc and (ioc > 0.055 and "\nLooks like plain language or a simple swap." or "\nEvenly spread, like a polyalphabetic cipher.") or "")
		end
	end

	local function compute()
		local cipher = currentCipher()
		state.stale = false
		if not cipher then
			state.lastOk = false
			setOutput("error", "Pick a cipher in the Library")
			updateFrequency()
			return
		end
		local text = input.box.Text
		local key = cipher.Keyed and keyField.box.Text or nil
		if text == "" then
			state.lastOk = false
			state.lastResult = nil
			setOutput("idle", store:get("mode") == "Encrypt" and "Your encrypted text shows up here." or "Your decrypted text shows up here.")
			updateFrequency()
			return
		end
		local ok, result, note = Registry.run(cipher, store:get("mode"), text, key)
		state.lastOk = ok
		state.lastResult = ok and result or nil
		if ok then
			setOutput("result", result, note)
			ctx.queueHistory({
				cipher = cipher.Name,
				mode = store:get("mode"),
				input = text,
				key = key,
				output = result,
			})
		else
			setOutput("error", result)
		end
		updateFrequency()
	end

	local runToken = 0
	local function schedule()
		if not store:get("live") then
			if not state.stale and input.box.Text ~= "" then
				state.stale = true
				setOutput("stale", "Press Run to update.")
			end
			return
		end
		runToken = runToken + 1
		local mine = runToken
		task.delay(0.12, function()
			if mine == runToken then
				compute()
			end
		end)
	end

	---------------------------------------------------------------- actions
	local swapButton = Ui.iconButton("swap", { tonal = true, name = "SwapButton" }, function()
		if state.lastOk and state.lastResult then
			input.box.Text = state.lastResult
			store:set("mode", store:get("mode") == "Encrypt" and "Decrypt" or "Encrypt")
			ctx.toast("Swapped: output is now the input")
		else
			ctx.toast("Nothing to swap yet")
		end
	end)
	swapButton.LayoutOrder = 1
	swapButton.Parent = infoButtons
	local libraryButton = Ui.button("Library", { style = "tonal", small = false, icon = "library" }, function()
		ctx.navigate("Library")
	end)
	libraryButton.instance.LayoutOrder = 2
	libraryButton.instance.Parent = infoButtons

	local copyButton
	copyButton = Ui.button("Copy", { style = "tonal", small = true, icon = "copy" }, function()
		if not (state.lastOk and state.lastResult) then
			ctx.toast("Nothing to copy yet")
			return
		end
		-- Roblox doesn't let games write to the clipboard, so select the text for the player
		outputBox:CaptureFocus()
		outputBox.SelectionStart = 1
		outputBox.CursorPosition = #outputBox.Text + 1
		ctx.flushHistory()
		copyButton.setIcon("check")
		ctx.toast("Selected. Press Ctrl+C (or Cmd+C) to copy")
		task.delay(1.6, function()
			copyButton.setIcon("copy")
		end)
	end)
	copyButton.instance.LayoutOrder = 1
	copyButton.instance.Parent = outputActions

	local runButton = Ui.button("Run", { small = true, icon = "play" }, function()
		compute()
		ctx.flushHistory()
	end)
	runButton.instance.LayoutOrder = 2
	runButton.instance.Parent = outputActions

	---------------------------------------------------------------- layout
	local function layout()
		local cipher = currentCipher()
		local keyed = cipher ~= nil and cipher.Keyed
		keyRow.Visible = keyed
		local y = 0
		local function place(frame, height)
			frame.Position = UDim2.fromOffset(0, y)
			if height then
				frame.Size = UDim2.new(1, 0, 0, height)
			end
			y = y + frame.Size.Y.Offset + GAP
		end
		place(header)
		place(info)
		place(input.instance)
		if keyed then
			place(keyRow)
		end
		place(freqRow)
		local remaining = body.AbsoluteSize.Y - y
		output.Position = UDim2.fromOffset(0, y)
		output.Size = UDim2.new(1, 0, 0, math.max(96, remaining))
	end
	body:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)

	---------------------------------------------------------------- wiring
	local function showCipher(name)
		local cipher = registry:get(name)
		if cipher then
			nameLabel.Text = cipher.DisplayName
			descLabel.Text = cipher.Description ~= "" and cipher.Description or cipher.Category
			if cipher.Keyed then
				keyLabel.Text = cipher.Key.Label
				keyField.box.PlaceholderText = cipher.Key.Placeholder
				keyField.box.Text = state.keys[cipher.Name] or ""
				randomButton.instance.Visible = cipher.RandomKey ~= nil
			end
		else
			nameLabel.Text = "No cipher picked"
			descLabel.Text = "Open the Library to choose one"
		end
		layout()
		schedule()
	end

	input.box:GetPropertyChangedSignal("Text"):Connect(function()
		local n = #input.box.Text
		counter.Text = n == 0 and "" or (n .. (n == 1 and " char" or " chars"))
		schedule()
	end)

	keyField.box:GetPropertyChangedSignal("Text"):Connect(function()
		local cipher = currentCipher()
		if not cipher or not cipher.Keyed then
			return
		end
		state.keys[cipher.Name] = keyField.box.Text
		local ok = Registry.checkKey(cipher, keyField.box.Text)
		keyField.setInvalid(not ok and keyField.box.Text ~= "")
		schedule()
	end)

	store:watch("mode", function(mode)
		modeToggle.set(mode)
		input.box.PlaceholderText = mode == "Encrypt" and "Type a message to encrypt" or "Paste text to decrypt"
		schedule()
	end)
	store:watch("cipher", showCipher)
	store:watch("live", function(live)
		runButton.instance.Visible = not live
		if live then
			schedule()
		end
	end)

	setOutput("idle", "Your encrypted text shows up here.")
	updateFrequency()

	local api = { instance = root }

	-- Fills the screen from a history entry.
	function api.load(entry)
		if entry.key then
			state.keys[entry.cipher] = entry.key
		end
		store:set("cipher", entry.cipher)
		store:set("mode", entry.mode)
		showCipher(entry.cipher)
		input.box.Text = entry.input
		compute()
	end

	-- called when the view becomes visible
	function api.shown()
		layout()
	end

	api.layout = layout
	return api
end
