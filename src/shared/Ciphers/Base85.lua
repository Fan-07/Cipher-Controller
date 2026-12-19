local Base85 = {
	Name = "Base85",
	DisplayName = "Base85 (Ascii85)",
	Category = "Encoding",
	Description = "Packs 4 bytes into 5 characters from ! to u. Compact, but full of symbols.",
}

local function char(n)
	return string.char(n + 33)
end

function Base85.Encrypt(text)
	local padding = (4 - #text % 4) % 4
	local padded = text .. string.rep("\0", padding)
	local out = {}
	for i = 1, #padded, 4 do
		local b1, b2, b3, b4 = string.byte(padded, i, i + 3)
		local n = ((b1 * 256 + b2) * 256 + b3) * 256 + b4
		local group = {}
		for j = 5, 1, -1 do
			group[j] = char(n % 85)
			n = math.floor(n / 85)
		end
		out[#out + 1] = table.concat(group)
	end
	local result = table.concat(out)
	return string.sub(result, 1, #result - padding)
end

function Base85.Decrypt(text)
	-- allow the optional <~ ~> wrapper and line breaks
	text = string.gsub(text, "^%s*<~", "")
	text = string.gsub(text, "~>%s*$", "")
	text = string.gsub(text, "%s", "")
	if string.match(text, "[^!-u]") then
		return nil, "Base85 only uses characters ! through u"
	end
	if #text % 5 == 1 then
		return nil, "That Base85 is cut off (one character too many)"
	end
	local padding = (5 - #text % 5) % 5
	local padded = text .. string.rep("u", padding)
	local out = {}
	for i = 1, #padded, 5 do
		local n = 0
		for j = i, i + 4 do
			n = n * 85 + (string.byte(padded, j) - 33)
		end
		if n >= 4294967296 then
			return nil, "That isn't valid Base85"
		end
		out[#out + 1] = string.char(
			math.floor(n / 16777216) % 256,
			math.floor(n / 65536) % 256,
			math.floor(n / 256) % 256,
			n % 256
		)
	end
	local result = table.concat(out)
	return string.sub(result, 1, #result - padding)
end

return Base85
