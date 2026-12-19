local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))

local Affine = {
	Name = "Affine",
	Category = "Substitution",
	Description = "Each letter x becomes (a·x + b) mod 26. 'a' must share no factor with 26.",
	Key = { Label = "a, b", Placeholder = "two numbers, e.g. 5, 8" },
}

local INVERSE = { [1] = 1, [3] = 9, [5] = 21, [7] = 15, [9] = 3, [11] = 19, [15] = 7, [17] = 23, [19] = 11, [21] = 5, [23] = 17, [25] = 25 }

local function parse(key)
	if type(key) ~= "string" then
		return nil
	end
	local a, b = string.match(key, "^%s*(%-?%d+)%s*[,;%s]%s*(%-?%d+)%s*$")
	if not a then
		return nil
	end
	return tonumber(a) % 26, tonumber(b) % 26
end

function Affine.ValidateKey(key)
	local a = parse(key)
	if a == nil then
		return false, "Type two whole numbers, like 5, 8"
	end
	if not INVERSE[a] then
		return false, "'a' can't be even or a multiple of 13 (try 1, 3, 5, 7, 9, 11...)"
	end
	return true
end

function Affine.RandomKey(rng)
	local choices = { 3, 5, 7, 9, 11, 15, 17, 19, 21, 23, 25 }
	return choices[rng(1, #choices)] .. ", " .. rng(1, 25)
end

function Affine.Encrypt(text, key)
	local a, b = parse(key)
	return Alphabet.mapLetters(text, function(x)
		return a * x + b
	end)
end

function Affine.Decrypt(text, key)
	local a, b = parse(key)
	local inv = INVERSE[a]
	return Alphabet.mapLetters(text, function(y)
		return inv * (y - b)
	end)
end

return Affine
