local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))

local Caesar = {
	Name = "Caesar",
	Category = "Substitution",
	Description = "Slides every letter a fixed number of places along the alphabet.",
	Key = { Label = "Shift", Placeholder = "a whole number, e.g. 3" },
}

local function parse(key)
	local n = tonumber(key)
	if not n or n ~= math.floor(n) then
		return nil
	end
	return n
end

function Caesar.ValidateKey(key)
	if parse(key) == nil then
		return false, "Shift has to be a whole number, like 3 or -5"
	end
	return true
end

function Caesar.RandomKey(rng)
	return tostring(rng(1, 25))
end

function Caesar.Encrypt(text, key)
	local shift = parse(key)
	return Alphabet.mapLetters(text, function(i)
		return i + shift
	end)
end

function Caesar.Decrypt(text, key)
	local shift = parse(key)
	return Alphabet.mapLetters(text, function(i)
		return i - shift
	end)
end

return Caesar
