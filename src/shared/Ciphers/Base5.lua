local Base5 = {
	Name = "Base5",
	Category = "Encoding",
	Description = "Every byte written in base 5 (digits 0-4), split by spaces.",
}

function Base5.Encrypt(text)
	local out = {}
	for i = 1, #text do
		local n = string.byte(text, i)
		local digits = ""
		repeat
			digits = tostring(n % 5) .. digits
			n = math.floor(n / 5)
		until n == 0
		out[i] = digits
	end
	return table.concat(out, " ")
end

function Base5.Decrypt(text)
	local out = {}
	for token in string.gmatch(text, "%S+") do
		if string.match(token, "[^0-4]") then
			return nil, "'" .. token .. "' isn't base 5 (digits 0-4 only)"
		end
		local n = tonumber(token, 5)
		if n > 255 then
			return nil, token .. " is too big for one byte"
		end
		out[#out + 1] = string.char(n)
	end
	return table.concat(out)
end

return Base5
