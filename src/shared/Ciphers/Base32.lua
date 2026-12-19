local BitPack = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("BitPack"))

local CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"
local LOOKUP = BitPack.lookup(CHARS)

local Base32 = {
	Name = "Base32",
	Category = "Encoding",
	Description = "Standard RFC 4648 Base32: A-Z and 2-7, padded with =.",
}

function Base32.Encrypt(text)
	return BitPack.encode(text, CHARS, 5, 8)
end

function Base32.Decrypt(text)
	return BitPack.decode(string.upper(text), LOOKUP, 5, "Base32")
end

return Base32
