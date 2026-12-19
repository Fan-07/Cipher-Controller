local RailFence = {
	Name = "RailFence",
	DisplayName = "Rail Fence",
	Category = "Transposition",
	Description = "Writes the message in a zigzag across several rails, then reads each rail left to right.",
	Key = { Label = "Rails", Placeholder = "a number from 2 to 30" },
}

local function rails(key)
	local n = tonumber(key)
	if not n or n ~= math.floor(n) or n < 2 or n > 30 then
		return nil
	end
	return n
end

-- which rail each position lands on
local function pattern(length, count)
	local list = {}
	local cycle = 2 * (count - 1)
	for i = 1, length do
		local p = (i - 1) % cycle
		list[i] = p < count and p + 1 or cycle - p + 1
	end
	return list
end

function RailFence.ValidateKey(key)
	if rails(key) == nil then
		return false, "Rails has to be a whole number from 2 to 30"
	end
	return true
end

function RailFence.RandomKey(rng)
	return tostring(rng(2, 6))
end

function RailFence.Encrypt(text, key)
	local count = rails(key)
	local rows = {}
	for r = 1, count do
		rows[r] = {}
	end
	for i, r in ipairs(pattern(#text, count)) do
		local row = rows[r]
		row[#row + 1] = string.sub(text, i, i)
	end
	local out = {}
	for r = 1, count do
		out[r] = table.concat(rows[r])
	end
	return table.concat(out)
end

function RailFence.Decrypt(text, key)
	local count = rails(key)
	local pat = pattern(#text, count)
	local sizes = {}
	for r = 1, count do
		sizes[r] = 0
	end
	for _, r in ipairs(pat) do
		sizes[r] = sizes[r] + 1
	end
	local rows, pos = {}, 1
	for r = 1, count do
		rows[r] = { text = string.sub(text, pos, pos + sizes[r] - 1), next = 1 }
		pos = pos + sizes[r]
	end
	local out = {}
	for i, r in ipairs(pat) do
		local row = rows[r]
		out[i] = string.sub(row.text, row.next, row.next)
		row.next = row.next + 1
	end
	return table.concat(out)
end

return RailFence
