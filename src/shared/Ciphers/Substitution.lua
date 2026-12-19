local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))

local Substitution = {
	Name = "Substitution",
	DisplayName = "Keyword Substitution",
	Category = "Substitution",
	Description = "Swaps letters using a mixed alphabet: the keyword's letters first, then the rest of A-Z. A full 26-letter alphabet works too.",
	Key = { Label = "Keyword", Placeholder = "e.g. ZEBRAS, or a whole alphabet" },
}

function Substitution.ValidateKey(key)
	local word, err = Alphabet.keyword(key)
	if not word then
		return false, err
	end
	return true
end

function Substitution.RandomKey(rng)
	return Alphabet.shuffle(rng, Alphabet.UPPER)
end

function Substitution.Encrypt(text, key)
	return Alphabet.substitute(text, Alphabet.UPPER, Alphabet.keyed(Alphabet.keyword(key)))
end

function Substitution.Decrypt(text, key)
	return Alphabet.substitute(text, Alphabet.keyed(Alphabet.keyword(key)), Alphabet.UPPER)
end

return Substitution
