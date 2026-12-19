--[[
	Things you might want to change. Everything else is in the modules next to this one.
]]

return {
	-- Key that opens and closes the window. Set to nil to turn the shortcut off.
	ToggleKey = Enum.KeyCode.F2,

	-- Show the small "Cipher" pill in the corner of the screen (needed on phones and tablets).
	ShowLauncher = true,
	LauncherPosition = UDim2.new(0, 16, 1, -16), -- bottom left
	LauncherAnchor = Vector2.new(0, 1),

	-- Open the window as soon as the player joins.
	OpenOnJoin = false,

	-- "Dark" or "Light". Players can switch in Settings.
	Theme = "Dark",

	-- Update the output while typing. Players can switch in Settings.
	LiveOutput = true,

	-- Cipher selected when the window first opens (its Name).
	DefaultCipher = "Vigenere",

	-- How many runs History keeps.
	HistorySize = 30,

	-- Body font. BuilderSans ships with Roblox and is close to Sono's Inter.
	FontFamily = "rbxasset://fonts/families/BuilderSans.json",

	-- Draw order of the ScreenGui, raise it if other UI covers the window.
	DisplayOrder = 50,
}
