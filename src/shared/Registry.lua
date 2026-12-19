--[[
	Registry: finds every cipher module and runs them safely.

	Drop a ModuleScript into ReplicatedStorage.CipherController.Ciphers and it shows up
	in the UI. No lists to edit, no buttons to name. See README "Add your own cipher".

	A cipher module returns a table:
		Name         string   unique id, no spaces            (required)
		DisplayName  string   pretty name for the UI          (optional, defaults to Name)
		Category     string   group in the library            (optional, defaults to "Other")
		Description  string   one sentence for the UI         (optional)
		Key          table    { Label = "...", Placeholder = "..." } if the cipher needs a key
		Encrypt      function (text, key) -> result | nil, "error message"
		Decrypt      function (text, key) -> result | nil, "error message"
		ValidateKey  function (key) -> ok, "error message"     (optional)
		RandomKey    function (rng) -> key                     (optional, rng(min, max) -> integer)

	Modules written for the old controller (Encrypt returning result, false / nil, true)
	still work. Add `Keyed = true` to an old keyed module so it gets a key box.
]]

local Registry = {}
Registry.__index = Registry

Registry.CATEGORY_ORDER = {
	"Substitution",
	"Polyalphabetic",
	"Transposition",
	"Polygraphic",
	"Fractionated",
	"Encoding",
	"Other",
}

local function warnf(...)
	local w = warn or function(msg)
		io.stderr:write("warning: " .. msg .. "\n")
	end
	w(string.format(...))
end

local function normalize(module, sourceName)
	if type(module) ~= "table" then
		return nil, "didn't return a table"
	end
	if type(module.Encrypt) ~= "function" or type(module.Decrypt) ~= "function" then
		return nil, "needs both Encrypt and Decrypt functions"
	end
	local cipher = setmetatable({}, { __index = module })
	cipher.Name = module.Name or sourceName
	if type(cipher.Name) ~= "string" or cipher.Name == "" then
		return nil, "has no Name"
	end
	cipher.DisplayName = module.DisplayName or cipher.Name
	cipher.Category = module.Category or "Other"
	cipher.Description = module.Description or ""
	if module.Key ~= nil or module.Keyed == true then
		local key = type(module.Key) == "table" and module.Key or {}
		cipher.Key = {
			Label = key.Label or "Key",
			Placeholder = key.Placeholder or "type a key",
		}
	end
	cipher.Keyed = cipher.Key ~= nil
	return cipher
end

-- modules: a list of cipher tables
function Registry.new(modules)
	local self = setmetatable({ _list = {}, _byName = {} }, Registry)
	for _, module in ipairs(modules) do
		self:add(module)
	end
	return self
end

-- folder: a Roblox Folder of ModuleScripts. Broken modules are skipped with a warning
-- instead of taking the whole UI down.
function Registry.fromFolder(folder)
	local modules = {}
	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("ModuleScript") then
			local ok, result = pcall(require, child)
			if ok then
				if type(result) == "table" and result.Name == nil then
					result.Name = child.Name
				end
				modules[#modules + 1] = result
			else
				warnf("[CipherController] %s failed to load: %s", child.Name, tostring(result))
			end
		end
	end
	return Registry.new(modules)
end

function Registry:add(module, sourceName)
	local cipher, err = normalize(module, sourceName)
	if not cipher then
		warnf("[CipherController] skipped cipher %s: %s", tostring(sourceName or (type(module) == "table" and module.Name)), err)
		return nil
	end
	if self._byName[cipher.Name] then
		warnf("[CipherController] two ciphers are called %s, keeping the first", cipher.Name)
		return nil
	end
	self._byName[cipher.Name] = cipher
	self._list[#self._list + 1] = cipher
	table.sort(self._list, function(a, b)
		return Registry.sortKey(a.DisplayName) < Registry.sortKey(b.DisplayName)
	end)
	return cipher
end

-- natural order, so Base5 comes before Base32
function Registry.sortKey(name)
	return (string.gsub(string.lower(name), "%d+", function(n)
		return string.format("%08d", tonumber(n))
	end))
end

function Registry:get(name)
	return self._byName[name]
end

function Registry:list()
	return self._list
end

function Registry:count()
	return #self._list
end

local function matches(cipher, query)
	if query == nil or query == "" then
		return true
	end
	query = string.lower(query)
	for _, field in ipairs({ cipher.Name, cipher.DisplayName, cipher.Category, cipher.Description }) do
		if string.find(string.lower(field), query, 1, true) then
			return true
		end
	end
	return false
end

-- Returns { { name = "Substitution", ciphers = {...} }, ... } in a fixed order,
-- leaving out empty groups. query filters by name, category or description.
function Registry:groups(query)
	local buckets = {}
	for _, cipher in ipairs(self._list) do
		if matches(cipher, query) then
			local bucket = buckets[cipher.Category]
			if not bucket then
				bucket = {}
				buckets[cipher.Category] = bucket
			end
			bucket[#bucket + 1] = cipher
		end
	end
	local groups = {}
	local placed = {}
	for _, name in ipairs(Registry.CATEGORY_ORDER) do
		if buckets[name] then
			groups[#groups + 1] = { name = name, ciphers = buckets[name] }
			placed[name] = true
		end
	end
	-- custom categories go after the built-in ones, alphabetically
	local extra = {}
	for name in pairs(buckets) do
		if not placed[name] then
			extra[#extra + 1] = name
		end
	end
	table.sort(extra)
	for _, name in ipairs(extra) do
		groups[#groups + 1] = { name = name, ciphers = buckets[name] }
	end
	return groups
end

-- Checks the key without running anything. Returns ok, message.
function Registry.checkKey(cipher, key)
	if not cipher.Keyed then
		return true
	end
	if key == nil or string.gsub(key, "%s", "") == "" then
		return false, cipher.Key.Label .. " is empty"
	end
	if type(cipher.ValidateKey) == "function" then
		local ok, valid, message = pcall(cipher.ValidateKey, key)
		if not ok then
			return false, "Couldn't check the key"
		end
		if not valid then
			return false, message or ("That " .. string.lower(cipher.Key.Label) .. " doesn't work here")
		end
	end
	return true
end

local function cleanError(err)
	err = tostring(err)
	-- drop "ReplicatedStorage.CipherController.Ciphers.X:12: " style prefixes
	return (string.gsub(err, "^.-:%d+: ", ""))
end

-- Runs a cipher. mode is "Encrypt" or "Decrypt".
-- Returns ok, resultOrMessage, note. `note` is an optional heads-up for a successful
-- result (like "the output has bytes that aren't text").
function Registry.run(cipher, mode, text, key)
	if text == nil or text == "" then
		return false, mode == "Encrypt" and "Type something to encrypt" or "Paste something to decrypt"
	end
	local keyOk, keyMessage = Registry.checkKey(cipher, key)
	if not keyOk then
		return false, keyMessage
	end

	local fn = cipher[mode]
	local ok, result, extra = pcall(fn, text, key)
	if not ok then
		return false, "Something broke inside " .. cipher.DisplayName .. ": " .. cleanError(result)
	end
	if result == nil or extra == true then
		if type(extra) == "string" then
			return false, extra
		end
		return false, "That doesn't look like " .. cipher.DisplayName .. (mode == "Decrypt" and " text" or " input")
	end
	result = tostring(result)
	if result == "" then
		return false, "Came out empty. Check the input"
	end

	local note
	if utf8 and utf8.len(result) == nil then
		note = "Some bytes aren't readable text, so they may look odd"
	end
	return true, result, note
end

return Registry
