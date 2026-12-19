--[[
	Just enough of Roblox to load the shared modules in plain Lua 5.1:
	folders and ModuleScripts built from the file system, `script`,
	WaitForChild / FindFirstChild / GetChildren / IsA, and require(moduleScript).
]]

local Shim = {}

local Node = {}
Node.__index = function(self, key)
	local method = Node[key]
	if method then
		return method
	end
	local child = rawget(self, "_children")[key]
	if child then
		return child
	end
	error(string.format("%s is not a valid member of %s", tostring(key), rawget(self, "Name")), 2)
end

function Node:WaitForChild(name)
	local child = rawget(self, "_children")[name]
	if not child then
		error("infinite yield: " .. rawget(self, "Name") .. " has no child " .. name, 2)
	end
	return child
end

function Node:FindFirstChild(name)
	return rawget(self, "_children")[name]
end

function Node:GetChildren()
	local list = {}
	for _, child in pairs(rawget(self, "_children")) do
		list[#list + 1] = child
	end
	table.sort(list, function(a, b)
		return a.Name < b.Name
	end)
	return list
end

function Node:IsA(className)
	return rawget(self, "ClassName") == className
end

local function newNode(name, className, parent, path)
	local node = setmetatable({ Name = name, ClassName = className, Parent = parent, _children = {}, _path = path }, Node)
	if parent then
		rawget(parent, "_children")[name] = node
	end
	return node
end

local function listDir(path)
	local entries = {}
	local handle = io.popen('ls -1 "' .. path .. '"')
	for line in handle:lines() do
		entries[#entries + 1] = line
	end
	handle:close()
	return entries
end

local function isDir(path)
	local handle = io.popen('test -d "' .. path .. '" && echo yes')
	local out = handle:read("*a")
	handle:close()
	return out:match("yes") ~= nil
end

-- Builds a Folder tree from a directory. .lua files become ModuleScripts.
function Shim.tree(path, name, parent)
	local folder = newNode(name, "Folder", parent, path)
	for _, entry in ipairs(listDir(path)) do
		local full = path .. "/" .. entry
		if isDir(full) then
			Shim.tree(full, entry, folder)
		elseif entry:match("%.lua$") and not entry:match("%.client%.lua$") then
			newNode(entry:gsub("%.lua$", ""), "ModuleScript", folder, full)
		end
	end
	return folder
end

local cache = {}

function Shim.require(target)
	if type(target) ~= "table" or rawget(target, "ClassName") ~= "ModuleScript" then
		return require(target)
	end
	if cache[target] ~= nil then
		return cache[target]
	end
	local chunk, err = loadfile(rawget(target, "_path"))
	if not chunk then
		error(err, 2)
	end
	local env = setmetatable({ script = target, require = Shim.require }, { __index = _G })
	setfenv(chunk, env)
	local result = chunk()
	cache[target] = result
	return result
end

return Shim
