local LetterNumbers = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("LetterNumbers"))

local codec = LetterNumbers(0, "A0Z25")

return {
	Name = "A0Z25",
	Category = "Encoding",
	Description = "A = 0, B = 1 ... Z = 25. Letters joined by dashes, words by spaces.",
	Encrypt = codec.Encrypt,
	Decrypt = codec.Decrypt,
}
