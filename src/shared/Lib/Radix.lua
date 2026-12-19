--[[
	Big-number base conversion for Base58 / Base62.

	The old versions turned the whole message into one Lua number, which only holds
	about 6 bytes exactly, so longer text came back as garbage. This keeps the number
	as an array of digits instead, so any length works.
]]

local Radix = {}

function Radix.encode(text, alphabet)
	local base = #alphabet
	local digits = {} -- little-endian, base `base`
	for i = 1, #text do
		local carry = string.byte(text, i)
		for j = 1, #digits do
			carry = carry + digits[j] * 256
			digits[j] = carry % base
			carry = math.floor(carry / base)
		end
		while carry > 0 do
			digits[#digits + 1] = carry % base
			carry = math.floor(carry / base)
		end
	end

	local out = {}
	-- every leading zero byte becomes one "zero" character
	local zero = string.sub(alphabet, 1, 1)
	for i = 1, #text do
		if string.byte(text, i) ~= 0 then
			break
		end
		out[#out + 1] = zero
	end
	for j = #digits, 1, -1 do
		out[#out + 1] = string.sub(alphabet, digits[j] + 1, digits[j] + 1)
	end
	return table.concat(out)
end

function Radix.decode(text, alphabet, name)
	local base = #alphabet
	local lookup = {}
	for i = 1, base do
		lookup[string.sub(alphabet, i, i)] = i - 1
	end

	local bytes = {} -- little-endian base 256
	for i = 1, #text do
		local c = string.sub(text, i, i)
		local value = lookup[c]
		if value == nil then
			return nil, "'" .. c .. "' isn't a " .. name .. " character"
		end
		local carry = value
		for j = 1, #bytes do
			carry = carry + bytes[j] * base
			bytes[j] = carry % 256
			carry = math.floor(carry / 256)
		end
		while carry > 0 do
			bytes[#bytes + 1] = carry % 256
			carry = math.floor(carry / 256)
		end
	end

	local out = {}
	local zero = string.sub(alphabet, 1, 1)
	for i = 1, #text do
		if string.sub(text, i, i) ~= zero then
			break
		end
		out[#out + 1] = "\0"
	end
	for j = #bytes, 1, -1 do
		out[#out + 1] = string.char(bytes[j])
	end
	return table.concat(out)
end

return Radix
