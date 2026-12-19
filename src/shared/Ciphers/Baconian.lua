local Baconian = {
	Name = "Baconian",
	Category = "Encoding",
	Description = "Every letter becomes five A's and B's (A = AAAAA, B = AAAAB ...). Words are split by a slash.",
}

local function code(n)
	local s = ""
	for bit = 4, 0, -1 do
		s = s .. (math.floor(n / 2 ^ bit) % 2 == 1 and "B" or "A")
	end
	return s
end

local DECODE = {}
for i = 0, 25 do
	DECODE[code(i)] = string.char(65 + i)
end

function Baconian.Encrypt(text)
	local words = {}
	for word in string.gmatch(string.upper(text), "%S+") do
		local groups = {}
		for i = 1, #word do
			local b = string.byte(word, i)
			if b >= 65 and b <= 90 then
				groups[#groups + 1] = code(b - 65)
			end
		end
		if #groups > 0 then
			words[#words + 1] = table.concat(groups, " ")
		end
	end
	if #words == 0 then
		return nil, "Baconian only encodes letters"
	end
	return table.concat(words, " / ")
end

function Baconian.Decrypt(text)
	local out = {}
	for word in string.gmatch(string.upper(text), "[^/]+") do
		local letters = string.gsub(word, "[^AB]", "")
		if string.match(word, "[^AB%s]") then
			return nil, "Baconian text is only A, B, spaces and /"
		end
		if #letters % 5 ~= 0 then
			return nil, "Letters come in groups of 5 A's and B's"
		end
		local chunk = {}
		for i = 1, #letters, 5 do
			local group = string.sub(letters, i, i + 4)
			if not DECODE[group] then
				return nil, group .. " isn't a Baconian letter"
			end
			chunk[#chunk + 1] = DECODE[group]
		end
		if #chunk > 0 then
			out[#out + 1] = table.concat(chunk)
		end
	end
	if #out == 0 then
		return nil, "No Baconian found"
	end
	return table.concat(out, " ")
end

return Baconian
