local Morse = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Morse"))

local MorseCode = {
	Name = "MorseCode",
	DisplayName = "Morse Code",
	Category = "Encoding",
	Description = "Dots and dashes. Letters are split by spaces and words by a slash.",
}

function MorseCode.Encrypt(text)
	local words, err = Morse.words(text)
	if not words then
		return nil, err
	end
	if #words == 0 then
		return nil, "Nothing to encode"
	end
	local out = {}
	for i, codes in ipairs(words) do
		out[i] = table.concat(codes, " ")
	end
	return table.concat(out, " / ")
end

function MorseCode.Decrypt(text)
	-- accept / or | as word breaks, and _ as a dash
	text = string.gsub(text, "|", "/")
	text = string.gsub(text, "_", "-")
	text = string.gsub(text, "/", " / ")
	local out = {}
	for token in string.gmatch(text, "%S+") do
		if token == "/" then
			if #out > 0 and out[#out] ~= " " then
				out[#out + 1] = " "
			end
		else
			local c = Morse.decode[token]
			if not c then
				return nil, "'" .. token .. "' isn't a Morse letter"
			end
			out[#out + 1] = c
		end
	end
	local result = string.gsub(table.concat(out), "%s+$", "")
	if result == "" then
		return nil, "No Morse found"
	end
	return result
end

return MorseCode
