local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))

local Columnar = {
	Name = "ColumnarTransposition",
	DisplayName = "Columnar Transposition",
	Category = "Transposition",
	Description = "Writes the message in rows under the keyword, then reads the columns in the keyword's alphabetical order. No padding, so it decodes back exactly.",
	Key = { Label = "Keyword", Placeholder = "letters only, e.g. ZEBRAS" },
}

-- column numbers in the order they're read: ties go left to right
local function readOrder(word)
	local cols = {}
	for i = 1, #word do
		cols[i] = i
	end
	table.sort(cols, function(a, b)
		local ca, cb = string.sub(word, a, a), string.sub(word, b, b)
		if ca == cb then
			return a < b
		end
		return ca < cb
	end)
	return cols
end

function Columnar.ValidateKey(key)
	local word, err = Alphabet.keyword(key)
	if not word then
		return false, err
	end
	if #word < 2 then
		return false, "Keyword needs at least 2 letters"
	end
	return true
end

function Columnar.RandomKey(rng)
	return Alphabet.randomWord(rng)
end

function Columnar.Encrypt(text, key)
	local word = Alphabet.keyword(key)
	local width = #word
	local out = {}
	for _, col in ipairs(readOrder(word)) do
		for pos = col, #text, width do
			out[#out + 1] = string.sub(text, pos, pos)
		end
	end
	return table.concat(out)
end

function Columnar.Decrypt(text, key)
	local word = Alphabet.keyword(key)
	local width = #word
	local n = #text
	local fullRows = math.floor(n / width)
	local extra = n % width -- the first `extra` columns are one longer

	local grid = {}
	local pos = 1
	for _, col in ipairs(readOrder(word)) do
		local height = fullRows + (col <= extra and 1 or 0)
		for row = 0, height - 1 do
			grid[row * width + col] = string.sub(text, pos, pos)
			pos = pos + 1
		end
	end
	return table.concat(grid, "", 1, n)
end

return Columnar
