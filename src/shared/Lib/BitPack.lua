--[[
	Bit packing for Base32 / Base64. The buffer is trimmed after every
	character so it never grows past a few bits (the old Base32 let it grow
	forever and lost precision after ~6 bytes).
]]

local BitPack = {}

function BitPack.encode(text, alphabet, bitsPerChar, blockChars)
	local out = {}
	local buffer, bits = 0, 0
	local size = 2 ^ bitsPerChar
	for i = 1, #text do
		buffer = buffer * 256 + string.byte(text, i)
		bits = bits + 8
		while bits >= bitsPerChar do
			bits = bits - bitsPerChar
			local index = math.floor(buffer / 2 ^ bits) % size
			out[#out + 1] = string.sub(alphabet, index + 1, index + 1)
			buffer = buffer % 2 ^ bits
		end
	end
	if bits > 0 then
		local index = (buffer * 2 ^ (bitsPerChar - bits)) % size
		out[#out + 1] = string.sub(alphabet, index + 1, index + 1)
	end
	local result = table.concat(out)
	if blockChars then
		local extra = (blockChars - #result % blockChars) % blockChars
		result = result .. string.rep("=", extra)
	end
	return result
end

-- lookup maps character -> value. Padding "=" and whitespace are ignored.
function BitPack.decode(text, lookup, bitsPerChar, name)
	text = string.gsub(text, "[%s=]", "")
	local out = {}
	local buffer, bits = 0, 0
	for i = 1, #text do
		local c = string.sub(text, i, i)
		local value = lookup[c]
		if value == nil then
			return nil, "'" .. c .. "' isn't a " .. name .. " character"
		end
		buffer = buffer * 2 ^ bitsPerChar + value
		bits = bits + bitsPerChar
		if bits >= 8 then
			bits = bits - 8
			out[#out + 1] = string.char(math.floor(buffer / 2 ^ bits) % 256)
			buffer = buffer % 2 ^ bits
		end
	end
	return table.concat(out)
end

function BitPack.lookup(alphabet)
	local t = {}
	for i = 1, #alphabet do
		t[string.sub(alphabet, i, i)] = i - 1
	end
	return t
end

return BitPack
