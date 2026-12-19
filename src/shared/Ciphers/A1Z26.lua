local LetterNumbers = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("LetterNumbers"))

local codec = LetterNumbers(1, "A1Z26")

return {
	Name = "A1Z26",
	Category = "Encoding",
	Description = "A = 1, B = 2 ... Z = 26. Letters joined by dashes, words by spaces.",
	Encrypt = codec.Encrypt,
	Decrypt = codec.Decrypt,
}
