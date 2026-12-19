--[[
	Cipher Controller
	Encrypt and decode messages in 28 ciphers, with a UI styled after Sono.

	Put this LocalScript (with its child modules) in StarterPlayerScripts and the
	CipherController folder in ReplicatedStorage. The UI builds itself, no ScreenGuis needed.
	Settings are in the Config module next to this script.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("CipherController")
local Registry = require(Shared:WaitForChild("Registry"))
local Config = require(script:WaitForChild("Config"))
local App = require(script:WaitForChild("App"))

local registry = Registry.fromFolder(Shared:WaitForChild("Ciphers"))

local app = App.mount({
	config = Config,
	registry = registry,
	Registry = Registry,
})

-- Other scripts can open the window: fire this BindableEvent with "open", "close" or "toggle".
local control = Instance.new("BindableEvent")
control.Name = "CipherControllerToggle"
control.Event:Connect(function(action)
	if app[action] then
		app[action]()
	end
end)
control.Parent = script

print(string.format("[CipherController] ready with %d ciphers", registry:count()))
