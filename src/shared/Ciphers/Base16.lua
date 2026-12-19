local Base16 = {
	Name = "Base16",
	DisplayName = "Hex (Base16)",
	Category = "Encoding",
	Description = "Every byte as two hex digits, 00 to FF.",
}

function Base16.Encrypt(text)
	local out = {}
	for i = 1, #text do
		out[i] = string.format("%02X", string.byte(text, i))
	end
	return table.concat(out, " ")
end

function Base16.Decrypt(text)
	local clean = string.gsub(string.gsub(text, "0[xX]", ""), "%s", "")
	if string.match(clean, "[^%x]") then
		return nil, "Hex is only 0-9 and A-F"
	end
	if #clean % 2 ~= 0 then
		return nil, "Hex needs an even number of digits"
	end
	local out = {}
	for i = 1, #clean, 2 do
		out[#out + 1] = string.char(tonumber(string.sub(clean, i, i + 1), 16))
	end
	return table.concat(out)
end

return Base16
