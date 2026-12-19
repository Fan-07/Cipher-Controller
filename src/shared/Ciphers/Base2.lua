local Base2 = {
	Name = "Base2",
	DisplayName = "Binary",
	Category = "Encoding",
	Description = "Every byte as 8 bits of 0s and 1s.",
}

function Base2.Encrypt(text)
	local out = {}
	for i = 1, #text do
		local b = string.byte(text, i)
		local bits = {}
		for j = 7, 0, -1 do
			bits[#bits + 1] = math.floor(b / 2 ^ j) % 2
		end
		out[i] = table.concat(bits)
	end
	return table.concat(out, " ")
end

function Base2.Decrypt(text)
	local clean = string.gsub(text, "%s", "")
	if string.match(clean, "[^01]") then
		return nil, "Binary is only 0s and 1s"
	end
	if #clean % 8 ~= 0 then
		return nil, "Binary comes in groups of 8 bits (you have " .. #clean .. " bits)"
	end
	local out = {}
	for i = 1, #clean, 8 do
		out[#out + 1] = string.char(tonumber(string.sub(clean, i, i + 7), 2))
	end
	return table.concat(out)
end

return Base2
