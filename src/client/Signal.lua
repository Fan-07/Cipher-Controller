-- Tiny signal: Connect / Fire / Disconnect, no Roblox objects needed.
local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ _handlers = {} }, Signal)
end

function Signal:Connect(fn)
	local handlers = self._handlers
	handlers[#handlers + 1] = fn
	return {
		Disconnect = function()
			for i, h in ipairs(handlers) do
				if h == fn then
					table.remove(handlers, i)
					return
				end
			end
		end,
	}
end

function Signal:Fire(...)
	-- copy so handlers can disconnect while firing
	local list = {}
	for i, h in ipairs(self._handlers) do
		list[i] = h
	end
	for _, h in ipairs(list) do
		h(...)
	end
end

return Signal
