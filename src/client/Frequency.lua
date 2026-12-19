--[[
	Letter frequency as a dot matrix, after Sono's visualizer: one column per letter,
	lit from the bottom, with the tallest column's top dot in red.

	Also works out the index of coincidence, a quick way to tell a simple substitution
	(about 0.066, like English) from a polyalphabetic cipher (closer to 0.038).
]]

local Theme = require(script.Parent:WaitForChild("Theme"))

local Frequency = {}

local ROWS = 6

-- Pure function, easy to test: counts, total, most common index, index of coincidence
function Frequency.analyze(text)
	local counts = {}
	for i = 1, 26 do
		counts[i] = 0
	end
	local total = 0
	for i = 1, #text do
		local b = string.byte(text, i)
		if b >= 97 and b <= 122 then
			b = b - 32
		end
		if b >= 65 and b <= 90 then
			counts[b - 64] = counts[b - 64] + 1
			total = total + 1
		end
	end
	local top, topCount = nil, 0
	local sum = 0
	for i = 1, 26 do
		if counts[i] > topCount then
			top, topCount = i, counts[i]
		end
		sum = sum + counts[i] * (counts[i] - 1)
	end
	local ioc = total > 1 and sum / (total * (total - 1)) or nil
	return counts, total, top, ioc
end

-- Builds the widget. Returns { instance, update(text) }.
function Frequency.new(opts)
	opts = opts or {}
	local pitch = opts.pitch or 11
	local size = opts.dot or 7

	local frame = Instance.new("Frame")
	frame.Name = "Frequency"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(26 * pitch, ROWS * pitch + 16)

	local dots = {}
	local tokens = {} -- current color of each dot, so only changed dots animate
	for col = 1, 26 do
		dots[col] = {}
		for row = 1, ROWS do
			local dot = Instance.new("Frame")
			dot.Name = "Dot"
			dot.BorderSizePixel = 0
			dot.Size = UDim2.fromOffset(size, size)
			dot.Position = UDim2.fromOffset((col - 1) * pitch, (ROWS - row) * pitch)
			Theme.bind(dot, { BackgroundColor3 = "dotOff" })
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(1, 0)
			corner.Parent = dot
			dot.Parent = frame
			dots[col][row] = dot
		end
		local letter = Instance.new("TextLabel")
		letter.Name = "Letter"
		letter.BackgroundTransparency = 1
		letter.Text = string.char(64 + col)
		letter.TextSize = 10
		letter.FontFace = Theme.font("Medium")
		letter.Size = UDim2.fromOffset(size, 12)
		letter.Position = UDim2.fromOffset((col - 1) * pitch, ROWS * pitch + 3)
		Theme.bind(letter, { TextColor3 = "ink3" })
		letter.Parent = frame
	end

	local function update(text)
		local counts, total, top = Frequency.analyze(text or "")
		local max = 0
		for i = 1, 26 do
			if counts[i] > max then
				max = counts[i]
			end
		end
		for col = 1, 26 do
			local height = 0
			if max > 0 and counts[col] > 0 then
				height = math.max(1, math.floor(counts[col] / max * ROWS + 0.5))
			end
			for row = 1, ROWS do
				local token = "dotOff"
				if row <= height then
					token = (col == top and row == height and total > 0) and "red" or "ink"
				end
				local id = col * 10 + row
				if tokens[id] ~= token then
					tokens[id] = token
					Theme.bind(dots[col][row], { BackgroundColor3 = token }, true)
				end
			end
		end
	end

	return { instance = frame, update = update }
end

return Frequency
