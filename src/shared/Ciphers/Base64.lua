local BitPack = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("BitPack"))

local CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local LOOKUP = BitPack.lookup(CHARS)
-- also read the URL-safe variant
LOOKUP["-"] = 62
LOOKUP["_"] = 63

local Base64 = {
	Name = "Base64",
	Category = "Encoding",
	Description = "The classic: A-Z, a-z, 0-9, + and /, padded with =. Reads the URL-safe version too.",
}

function Base64.Encrypt(text)
	return BitPack.encode(text, CHARS, 6, 4)
end

function Base64.Decrypt(text)
	return BitPack.decode(text, LOOKUP, 6, "Base64")
end

return Base64
