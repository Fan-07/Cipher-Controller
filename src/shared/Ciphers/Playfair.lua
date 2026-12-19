local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))

local Playfair = {
	Name = "Playfair",
	Category = "Polygraphic",
	Description = "Encrypts letter pairs on a 5×5 keyword grid (I and J share a cell). Doubled letters get an X between them, and only letters are kept.",
	Key = { Label = "Keyword", Placeholder = "letters only, e.g. MONARCHY" },
}

local GRID_ALPHABET = "ABCDEFGHIKLMNOPQRSTUVWXYZ" -- no J

local function grid(key)
	local word = string.gsub(Alphabet.keyword(key), "J", "I")
	local square = Alphabet.keyed(word, GRID_ALPHABET)
	local pos = {}
	for i = 1, 25 do
		pos[string.sub(square, i, i)] = { row = math.floor((i - 1) / 5), col = (i - 1) % 5 }
	end
	return square, pos
end

local function at(square, row, col)
	local i = (row % 5) * 5 + (col % 5) + 1
	return string.sub(square, i, i)
end

local function letters(text)
	local clean = string.gsub(string.upper(text), "[^A-Z]", "")
	return (string.gsub(clean, "J", "I"))
end

local function transform(square, pos, a, b, step)
	local pa, pb = pos[a], pos[b]
	if pa.row == pb.row then
		return at(square, pa.row, pa.col + step) .. at(square, pb.row, pb.col + step)
	elseif pa.col == pb.col then
		return at(square, pa.row + step, pa.col) .. at(square, pb.row + step, pb.col)
	end
	return at(square, pa.row, pb.col) .. at(square, pb.row, pa.col)
end

function Playfair.ValidateKey(key)
	local word, err = Alphabet.keyword(key)
	return word ~= nil, err
end

function Playfair.RandomKey(rng)
	return Alphabet.randomWord(rng)
end

function Playfair.Encrypt(text, key)
	local square, pos = grid(key)
	local clean = letters(text)
	if clean == "" then
		return nil, "Playfair needs at least one letter"
	end
	local pairs_, i = {}, 1
	while i <= #clean do
		local a = string.sub(clean, i, i)
		local b = string.sub(clean, i + 1, i + 1)
		local filler = a == "X" and "Q" or "X"
		if b == "" then
			b = filler
			i = i + 1
		elseif a == b then
			b = filler
			i = i + 1
		else
			i = i + 2
		end
		pairs_[#pairs_ + 1] = transform(square, pos, a, b, 1)
	end
	return table.concat(pairs_, " ")
end

function Playfair.Decrypt(text, key)
	local square, pos = grid(key)
	local clean = letters(text)
	if #clean % 2 == 1 then
		return nil, "Playfair text has an even number of letters"
	end
	local out = {}
	for i = 1, #clean, 2 do
		local a, b = string.sub(clean, i, i), string.sub(clean, i + 1, i + 1)
		if a == b then
			return nil, "A Playfair pair can't be two of the same letter (" .. a .. a .. ")"
		end
		out[#out + 1] = transform(square, pos, a, b, -1)
	end
	return table.concat(out)
end

return Playfair
