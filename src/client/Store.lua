-- App state with per-key change listeners.
local Signal = require(script.Parent:WaitForChild("Signal"))

local Store = {}
Store.__index = Store

function Store.new(initial)
	local self = setmetatable({ _state = {}, _signals = {}, Changed = Signal.new() }, Store)
	for k, v in pairs(initial) do
		self._state[k] = v
	end
	return self
end

function Store:get(key)
	return self._state[key]
end

function Store:set(key, value)
	if self._state[key] == value then
		return
	end
	self._state[key] = value
	local signal = self._signals[key]
	if signal then
		signal:Fire(value)
	end
	self.Changed:Fire(key, value)
end

-- Calls fn(value) now and every time `key` changes.
function Store:watch(key, fn)
	local signal = self._signals[key]
	if not signal then
		signal = Signal.new()
		self._signals[key] = signal
	end
	fn(self._state[key])
	return signal:Connect(fn)
end

return Store
