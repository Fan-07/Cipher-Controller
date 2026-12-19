local DRYAD = {
	Name = "DRYAD",
	Category = "Substitution",
	Description = "Swaps digits 0-9 for the 10 letters of the key, in order (DRYAD-style number code). Everything else stays as is.",
	Key = { Label = "10 letters", Placeholder = "10 different letters, e.g. PLUMBERSKY" },
}

local function parse(key)
	if type(key) ~= "string" then
		return nil
	end
	local word = string.upper((string.gsub(key, "%s", "")))
	if #word ~= 10 or not string.match(word, "^[A-Z]+$") then
		return nil
	end
	local seen = {}
	for i = 1, 10 do
		local c = string.sub(word, i, i)
		if seen[c] then
			return nil
		end
		seen[c] = true
	end
	return word
end

function DRYAD.ValidateKey(key)
	if parse(key) == nil then
		return false, "Key has to be exactly 10 different letters"
	end
	return true
end

function DRYAD.RandomKey(rng)
	local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))
	return string.sub(Alphabet.shuffle(rng, Alphabet.UPPER), 1, 10)
end

function DRYAD.Encrypt(text, key)
	local word = parse(key)
	return (string.gsub(text, "%d", function(d)
		local i = tonumber(d) + 1
		return string.sub(word, i, i)
	end))
end

function DRYAD.Decrypt(text, key)
	local word = parse(key)
	return (string.gsub(text, "%a", function(c)
		local pos = string.find(word, string.upper(c), 1, true)
		if pos then
			return tostring(pos - 1)
		end
		return c
	end))
end

return DRYAD
