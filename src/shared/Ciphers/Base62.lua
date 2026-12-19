local Radix = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Radix"))

local CHARS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"

local Base62 = {
	Name = "Base62",
	Category = "Encoding",
	Description = "Digits plus upper and lower case letters, nothing else.",
}

function Base62.Encrypt(text)
	return Radix.encode(text, CHARS)
end

function Base62.Decrypt(text)
	return Radix.decode((string.gsub(text, "%s", "")), CHARS, "Base62")
end

return Base62
