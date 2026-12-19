local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))

local Beaufort = {
	Name = "Beaufort",
	Category = "Polyalphabetic",
	Description = "Like Vigenère, but subtracts the letter from the key. Encrypting and decrypting are the same step.",
	Key = { Label = "Keyword", Placeholder = "letters only, e.g. FORTIFY" },
}

function Beaufort.ValidateKey(key)
	local word, err = Alphabet.keyword(key)
	return word ~= nil, err
end

function Beaufort.RandomKey(rng)
	return Alphabet.randomWord(rng)
end

function Beaufort.Encrypt(text, key)
	local shifts = Alphabet.shifts(Alphabet.keyword(key))
	return Alphabet.mapLetters(text, function(i, n)
		return shifts[(n - 1) % #shifts + 1] - i
	end)
end

Beaufort.Decrypt = Beaufort.Encrypt

return Beaufort
