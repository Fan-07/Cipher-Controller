--[[
	Alphabet helpers shared by the letter ciphers.

	Everything here is plain Lua 5.1 so the test suite can run it outside Roblox.
]]

local Alphabet = {}

Alphabet.UPPER = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

-- Runs fn on every A-Z / a-z letter and keeps everything else untouched.
-- fn(index, count) gets the letter's 0-25 index and how many letters came before it (1-based),
-- and returns the new index (any integer, it gets wrapped into 0-25). Case is kept.
function Alphabet.mapLetters(text, fn)
	local out = {}
	local count = 0
	for i = 1, #text do
		local b = string.byte(text, i)
		if b >= 65 and b <= 90 then
			count = count + 1
			out[i] = string.char(fn(b - 65, count) % 26 + 65)
		elseif b >= 97 and b <= 122 then
			count = count + 1
			out[i] = string.char(fn(b - 97, count) % 26 + 97)
		else
			out[i] = string.sub(text, i, i)
		end
	end
	return table.concat(out)
end

-- Swaps letters between two 26-letter uppercase alphabets, keeping case and non-letters.
function Alphabet.substitute(text, fromAlphabet, toAlphabet)
	local map = {}
	for i = 1, 26 do
		map[string.sub(fromAlphabet, i, i)] = string.sub(toAlphabet, i, i)
	end
	return (
		string.gsub(text, "%a", function(c)
			local up = string.upper(c)
			local m = map[up]
			if not m then
				return c
			end
			if c == up then
				return m
			end
			return string.lower(m)
		end)
	)
end

-- Letters-only keyword check. Spaces are ignored so "LEMON TREE" works.
-- Returns the uppercase keyword, or nil + a message for the UI.
function Alphabet.keyword(key, label)
	label = label or "Keyword"
	if type(key) ~= "string" then
		return nil, label .. " is missing"
	end
	local clean = string.gsub(key, "%s", "")
	if clean == "" then
		return nil, "Type a " .. string.lower(label)
	end
	if not string.match(clean, "^[A-Za-z]+$") then
		return nil, label .. " can only use letters A-Z"
	end
	return string.upper(clean)
end

-- "LEMON" -> {11, 4, 12, 14, 13}
function Alphabet.shifts(word)
	local list = {}
	for i = 1, #word do
		list[i] = string.byte(word, i) - 65
	end
	return list
end

-- Removes repeated letters, keeping the first of each. "BALLOON" -> "BALON"
function Alphabet.unique(word)
	local seen, out = {}, {}
	for i = 1, #word do
		local c = string.sub(word, i, i)
		if not seen[c] then
			seen[c] = true
			out[#out + 1] = c
		end
	end
	return table.concat(out)
end

-- Keyword alphabet: unique keyword letters, then the rest of A-Z in order.
function Alphabet.keyed(word, alphabet)
	alphabet = alphabet or Alphabet.UPPER
	return Alphabet.unique(word .. alphabet)
end

-- rng(min, max) returns an integer in [min, max].
function Alphabet.shuffle(rng, s)
	local t = {}
	for i = 1, #s do
		t[i] = string.sub(s, i, i)
	end
	for i = #t, 2, -1 do
		local j = rng(1, i)
		t[i], t[j] = t[j], t[i]
	end
	return table.concat(t)
end

local WORDS = {
	"LEMON", "ORBIT", "VELVET", "MARBLE", "CIPHER", "LANTERN", "HARBOR", "PEPPER",
	"QUARTZ", "SIGNAL", "COMET", "JUNGLE", "RIVER", "TUNDRA", "PLANET", "WALNUT",
	"FALCON", "MEADOW", "ZEPHYR", "OCTAVE", "BRONZE", "CANYON", "GLACIER", "NEBULA",
}

function Alphabet.randomWord(rng)
	return WORDS[rng(1, #WORDS)]
end

return Alphabet
