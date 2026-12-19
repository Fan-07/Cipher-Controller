local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))

local VigenereAutokey = {
	Name = "VigenereAutokey",
	DisplayName = "Vigenère Autokey",
	Category = "Polyalphabetic",
	Description = "Vigenère where the key is the keyword followed by the message itself, so it never repeats.",
	Key = { Label = "Keyword", Placeholder = "letters only, e.g. QUEEN" },
}

function VigenereAutokey.ValidateKey(key)
	local word, err = Alphabet.keyword(key)
	return word ~= nil, err
end

function VigenereAutokey.RandomKey(rng)
	return Alphabet.randomWord(rng)
end

function VigenereAutokey.Encrypt(text, key)
	local stream = Alphabet.shifts(Alphabet.keyword(key))
	return Alphabet.mapLetters(text, function(p, n)
		stream[#stream + 1] = p
		return p + stream[n]
	end)
end

function VigenereAutokey.Decrypt(text, key)
	local stream = Alphabet.shifts(Alphabet.keyword(key))
	return Alphabet.mapLetters(text, function(c, n)
		local p = (c - stream[n]) % 26
		stream[#stream + 1] = p
		return p
	end)
end

return VigenereAutokey
