--[[
	Draws text or icons as dots, like Sono's Doto titles and visualizer.

	DotText.new("Cipher", { pitch = 4, dot = 3, color = "ink" }) -> Frame
	DotText.icon("cipher", { pitch = 2.5, dot = 2, color = "ink2" }) -> Frame
	DotText.recolor(frame, "onInk", animate)
]]

local Theme = require(script.Parent:WaitForChild("Theme"))
local Font = require(script.Parent:WaitForChild("DotFont"))
local Icons = require(script.Parent:WaitForChild("Icons"))

local DotText = {}

local function makeDot(parent, x, y, size, token)
	local dot = Instance.new("Frame")
	dot.Name = "Dot"
	dot.BorderSizePixel = 0
	dot.Size = UDim2.fromOffset(size, size)
	dot.Position = UDim2.fromOffset(x, y)
	Theme.bind(dot, { BackgroundColor3 = token })
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = dot
	dot.Parent = parent
	return dot
end

local function container(name, w, h)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(w, h)
	return frame
end

local function splitRows(spec)
	local rows = {}
	for row in string.gmatch(spec .. "|", "(.-)|") do
		rows[#rows + 1] = row
	end
	return rows
end

-- opts.pitch: distance between dot centers, opts.dot: dot size, opts.color: theme token
-- opts.trim: drop the empty rows above caps and below descenders (default true)
function DotText.new(text, opts)
	opts = opts or {}
	local pitch = opts.pitch or 4
	local size = opts.dot or math.max(1, math.floor(pitch * 0.75 + 0.5))
	local token = opts.color or "ink"

	local firstRow, lastRow = Font.capTop, Font.capTop + 6 -- cap height only
	local hasDescender = string.find(text, "[gjpqy,;]") ~= nil
	if hasDescender then
		lastRow = Font.height - 1
	end
	if opts.trim == false then
		firstRow, lastRow = 0, Font.height - 1
	end

	local columns = 0
	for i = 1, #text do
		local c = string.sub(text, i, i)
		local glyph = Font.glyphs[c]
		columns = columns + (glyph and glyph[1] or Font.space)
	end
	columns = math.max(columns - 1, 1) -- no trailing gap after the last letter

	local frame = container("DotText", columns * pitch, (lastRow - firstRow + 1) * pitch)
	frame:SetAttribute("Text", text)
	local x = 0
	for i = 1, #text do
		local c = string.sub(text, i, i)
		local glyph = Font.glyphs[c]
		if glyph then
			local rows = splitRows(glyph[2])
			for r = firstRow, lastRow do
				local row = rows[r + 1] or ""
				for col = 1, #row do
					if string.sub(row, col, col) == "#" then
						makeDot(frame, (x + col - 1) * pitch, (r - firstRow) * pitch, size, token)
					end
				end
			end
			x = x + glyph[1]
		else
			x = x + Font.space
		end
	end
	return frame
end

function DotText.icon(name, opts)
	opts = opts or {}
	local pitch = opts.pitch or 2.5
	local size = opts.dot or math.max(1, math.floor(pitch * 0.8 + 0.5))
	local rows = Icons[name] or Icons.close
	local frame = container("DotIcon", 7 * pitch, 7 * pitch)
	for r, row in ipairs(rows) do
		for col = 1, #row do
			if string.sub(row, col, col) == "#" then
				makeDot(frame, math.floor((col - 1) * pitch + 0.5), math.floor((r - 1) * pitch + 0.5), size, opts.color or "ink")
			end
		end
	end
	return frame
end

function DotText.recolor(frame, token, animate)
	for _, child in ipairs(frame:GetChildren()) do
		if child.Name == "Dot" then
			Theme.bind(child, { BackgroundColor3 = token }, animate)
		end
	end
end

return DotText
