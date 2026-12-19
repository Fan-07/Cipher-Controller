local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))

local BeaufortAutokey = {
	Name = "BeaufortAutokey",
	DisplayName = "Beaufort Autokey",
	Category = "Polyalphabetic",
	Description = "Beaufort where the key is the keyword followed by the message itself.",
	Key = { Label = "Keyword", Placeholder = "letters only, e.g. QUEEN" },
}

function BeaufortAutokey.ValidateKey(key)
	local word, err = Alphabet.keyword(key)
	return word ~= nil, err
end

function BeaufortAutokey.RandomKey(rng)
	return Alphabet.randomWord(rng)
end

function BeaufortAutokey.Encrypt(text, key)
	local stream = Alphabet.shifts(Alphabet.keyword(key))
	return Alphabet.mapLetters(text, function(p, n)
		stream[#stream + 1] = p
		return stream[n] - p
	end)
end

function BeaufortAutokey.Decrypt(text, key)
	local stream = Alphabet.shifts(Alphabet.keyword(key))
	return Alphabet.mapLetters(text, function(c, n)
		local p = (stream[n] - c) % 26
		stream[#stream + 1] = p
		return p
	end)
end

return BeaufortAutokey
