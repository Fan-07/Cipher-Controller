local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))

local ROT13 = {
	Name = "ROT13",
	Category = "Substitution",
	Description = "Caesar with a shift of 13. Running it twice gives the original back.",
}

function ROT13.Encrypt(text)
	return Alphabet.mapLetters(text, function(i)
		return i + 13
	end)
end

ROT13.Decrypt = ROT13.Encrypt

return ROT13
