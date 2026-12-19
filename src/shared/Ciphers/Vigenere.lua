local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))

local Vigenere = {
	Name = "Vigenere",
	DisplayName = "Vigenère",
	Category = "Polyalphabetic",
	Description = "Shifts each letter by the matching letter of a repeating keyword.",
	Key = { Label = "Keyword", Placeholder = "letters only, e.g. LEMON" },
}

function Vigenere.ValidateKey(key)
	local word, err = Alphabet.keyword(key)
	return word ~= nil, err
end

function Vigenere.RandomKey(rng)
	return Alphabet.randomWord(rng)
end

local function run(text, key, sign)
	local shifts = Alphabet.shifts(Alphabet.keyword(key))
	return Alphabet.mapLetters(text, function(i, n)
		return i + sign * shifts[(n - 1) % #shifts + 1]
	end)
end

function Vigenere.Encrypt(text, key)
	return run(text, key, 1)
end

function Vigenere.Decrypt(text, key)
	return run(text, key, -1)
end

return Vigenere
