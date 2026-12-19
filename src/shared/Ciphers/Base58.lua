local Radix = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Radix"))

local CHARS = "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz"

local Base58 = {
	Name = "Base58",
	Category = "Encoding",
	Description = "Bitcoin's alphabet: no 0, O, I or l, so nothing looks alike.",
}

function Base58.Encrypt(text)
	return Radix.encode(text, CHARS)
end

function Base58.Decrypt(text)
	return Radix.decode((string.gsub(text, "%s", "")), CHARS, "Base58")
end

return Base58
