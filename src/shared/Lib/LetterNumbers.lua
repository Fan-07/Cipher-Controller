--[[
	Builds A1Z26-style ciphers. Letters in a word are joined with "-",
	words are separated by spaces, anything that isn't a letter stays as its own token.
	Digits get a # in front so they can't be mistaken for letters.
	"Hi you 2!" -> "8-9 25-15-21 #2-!"
]]

return function(offset, name)
	local Cipher = {}

	function Cipher.Encrypt(text)
		local words = {}
		for word in string.gmatch(text, "%S+") do
			local tokens = {}
			for i = 1, #word do
				local b = string.byte(word, i)
				if b >= 65 and b <= 90 then
					tokens[#tokens + 1] = tostring(b - 65 + offset)
				elseif b >= 97 and b <= 122 then
					tokens[#tokens + 1] = tostring(b - 97 + offset)
				elseif b >= 48 and b <= 57 then
					tokens[#tokens + 1] = "#" .. string.sub(word, i, i)
				else
					tokens[#tokens + 1] = string.sub(word, i, i)
				end
			end
			words[#words + 1] = table.concat(tokens, "-")
		end
		if #words == 0 then
			return nil, "Nothing to encode"
		end
		return table.concat(words, " ")
	end

	function Cipher.Decrypt(text)
		local words = {}
		for word in string.gmatch(text, "%S+") do
			local letters = {}
			-- split on "-" but keep a lone "-" token (it was a real dash)
			for token in string.gmatch(word .. "-", "(.-)%-") do
				local n = tonumber(token)
				if n and string.match(token, "^%d+$") then
					if n < offset or n > 25 + offset then
						return nil, token .. " is out of range for " .. name
					end
					letters[#letters + 1] = string.char(n - offset + 65)
				elseif string.match(token, "^#%d$") then
					letters[#letters + 1] = string.sub(token, 2)
				elseif token ~= "" then
					letters[#letters + 1] = token
				end
			end
			words[#words + 1] = table.concat(letters)
		end
		if #words == 0 then
			return nil, "Nothing to decode"
		end
		return table.concat(words, " ")
	end

	return Cipher
end
