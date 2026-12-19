local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))

local Atbash = {
	Name = "Atbash",
	Category = "Substitution",
	Description = "Flips the alphabet: A becomes Z, B becomes Y, and so on.",
}

function Atbash.Encrypt(text)
	return Alphabet.mapLetters(text, function(i)
		return 25 - i
	end)
end

Atbash.Decrypt = Atbash.Encrypt

return Atbash
