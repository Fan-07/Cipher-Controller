local Base100 = {
	Name = "Base100",
	DisplayName = "Decimal Bytes",
	Category = "Encoding",
	Description = "Every byte as its number in square brackets, like [72][105].",
}

function Base100.Encrypt(text)
	local out = {}
	for i = 1, #text do
		out[i] = "[" .. string.byte(text, i) .. "]"
	end
	return table.concat(out)
end

function Base100.Decrypt(text)
	local leftover = string.gsub(string.gsub(text, "%[%d+%]", ""), "%s", "")
	if leftover ~= "" then
		return nil, "Expected only [numbers] in brackets"
	end
	local out = {}
	for num in string.gmatch(text, "%[(%d+)%]") do
		local n = tonumber(num)
		if n > 255 then
			return nil, "[" .. num .. "] is too big for one byte"
		end
		out[#out + 1] = string.char(n)
	end
	return table.concat(out)
end

return Base100
