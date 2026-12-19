local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))
local Morse = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Morse"))

local Morbit = {
	Name = "Morbit",
	Category = "Fractionated",
	Description = "Turns the message into Morse (x between letters, xx between words), then swaps each pair of symbols for a digit 1-9 picked by the keyword's alphabetical order.",
	Key = { Label = "9 letters", Placeholder = "a 9-letter word, e.g. WISECRACK" },
}

-- the 9 symbol pairs, in table order
local PAIRS = { "..", ".-", ".x", "-.", "--", "-x", "x.", "x-", "xx" }

-- digit assigned to each pair: the alphabetical rank of the keyword letter above it
local function digits(key)
	local word = Alphabet.keyword(key)
	local order = {}
	for i = 1, 9 do
		order[i] = i
	end
	table.sort(order, function(a, b)
		local ca, cb = string.sub(word, a, a), string.sub(word, b, b)
		if ca == cb then
			return a < b
		end
		return ca < cb
	end)
	local pairToDigit, digitToPair = {}, {}
	for rank, column in ipairs(order) do
		pairToDigit[PAIRS[column]] = tostring(rank)
		digitToPair[tostring(rank)] = PAIRS[column]
	end
	return pairToDigit, digitToPair
end

function Morbit.ValidateKey(key)
	local word, err = Alphabet.keyword(key)
	if not word then
		return false, err
	end
	if #word ~= 9 then
		return false, "Key has to be exactly 9 letters (you have " .. #word .. ")"
	end
	return true
end

function Morbit.RandomKey(rng)
	local words = { "WISECRACK", "BLUEPRINT", "CHAMPIONS", "DANGEROUS", "FRAMEWORK", "LANDSCAPE", "NIGHTFALL" }
	return words[rng(1, #words)]
end

function Morbit.Encrypt(text, key)
	local words, err = Morse.words(text)
	if not words then
		return nil, err
	end
	if #words == 0 then
		return nil, "Nothing to encode"
	end
	local parts = {}
	for i, codes in ipairs(words) do
		parts[i] = table.concat(codes, "x")
	end
	local stream = table.concat(parts, "xx") .. "x"
	if #stream % 2 == 1 then
		stream = stream .. "x"
	end
	local pairToDigit = digits(key)
	local out = {}
	for i = 1, #stream, 2 do
		out[#out + 1] = pairToDigit[string.sub(stream, i, i + 1)]
	end
	return table.concat(out)
end

function Morbit.Decrypt(text, key)
	local _, digitToPair = digits(key)
	local clean = string.gsub(text, "%s", "")
	local stream = {}
	for i = 1, #clean do
		local d = string.sub(clean, i, i)
		local pair = digitToPair[d]
		if not pair then
			return nil, "Morbit text is only digits 1-9 ('" .. d .. "' isn't)"
		end
		stream[#stream + 1] = pair
	end
	local morse = string.gsub(table.concat(stream), "x+$", "")
	morse = string.gsub(morse, "xx", "x/x")
	local out = {}
	for code in string.gmatch(morse .. "x", "(.-)x") do
		if code == "/" then
			out[#out + 1] = " "
		elseif code ~= "" then
			local c = Morse.decode[code]
			if not c then
				return nil, "That doesn't decode with this key"
			end
			out[#out + 1] = c
		end
	end
	return table.concat(out)
end

return Morbit
