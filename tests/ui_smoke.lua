--[[
	Builds the real UI against the Roblox mock and clicks through it.

	    lua5.1 tests/ui_smoke.lua
]]

package.path = "./tests/?.lua;" .. package.path
local Mock = require("roblox_mock")
local Shim = require("shim")

math.randomseed(7)

-- ReplicatedStorage.CipherController -> src/shared, the LocalScript -> src/client
local shared = Shim.tree("src/shared", "CipherController")
Mock.ReplicatedStorage.WaitForChild = function(_, name)
	assert(name == "CipherController")
	return shared
end
local client = Shim.tree("src/client", "CipherController")
rawset(client, "ClassName", "LocalScript")

local chunk = assert(loadfile("src/client/init.client.lua"))
setfenv(chunk, setmetatable({ script = client, require = Shim.require }, { __index = _G }))

local passed, failed = 0, 0
local function check(name, cond, detail)
	if cond then
		passed = passed + 1
	else
		failed = failed + 1
		print("  FAIL " .. name .. (detail and ("\n      " .. tostring(detail)) or ""))
	end
end

local ok, err = pcall(chunk)
check("client script runs", ok, err)
if not ok then
	print(string.format("\n%d passed, %d failed", passed, failed))
	os.exit(1)
end
Mock.flush()

local gui = Mock.playerGui:FindFirstChild("CipherController")
check("ScreenGui is in PlayerGui", gui ~= nil)
local window = gui:FindFirstChild("Window")
local main = window:FindFirstChild("Main")
local function find(root, name)
	return root:FindFirstChild(name, true)
end
local function click(button)
	assert(button, "nothing to click")
	button.MouseButton1Down:Fire()
	button.MouseButton1Up:Fire()
	button.MouseButton1Click:Fire()
	Mock.flush()
end
local function type(box, text)
	box.Text = text
	Mock.flush()
end
local function visibleView()
	local name
	for _, child in ipairs(main:GetChildren()) do
		if child.ClassName == "Frame" and child.Visible and child.Name:match("View$") then
			name = child.Name
		end
	end
	return name
end

check("window starts closed", window.Visible == false)
click(gui:FindFirstChild("Launcher"))
check("launcher opens the window", window.Visible == true)

-- F2 toggles, but not while typing in a box
Mock.UserInputService.InputBegan:Fire({ KeyCode = Enum.KeyCode.F2 }, false)
Mock.flush()
check("F2 closes", window.Visible == false)
Mock.UserInputService.InputBegan:Fire({ KeyCode = Enum.KeyCode.F2 }, true)
Mock.flush()
check("F2 while typing does nothing", window.Visible == false)
Mock.UserInputService.InputBegan:Fire({ KeyCode = Enum.KeyCode.F2 }, false)
Mock.flush()
check("F2 opens", window.Visible == true)

check("starts on the Cipher view", visibleView() == "CipherView", visibleView())
local cipherView = main:FindFirstChild("CipherView")
local input = find(cipherView, "Input"):FindFirstChild("Box", true)
local keyBox = find(cipherView, "KeyField"):FindFirstChild("Box", true)
local output = find(find(cipherView, "Output"), "Text")
local cipherName = find(cipherView, "CipherName")

check("default cipher is Vigenère", cipherName.Text == "Vigenère", cipherName.Text)
check("key row shows for keyed ciphers", find(cipherView, "KeyRow").Visible == true)

type(keyBox, "LEMON")
type(input, "ATTACKATDAWN")
check("live output encrypts", output.Text == "LXFOPVEFRNHR", output.Text)
check("counter counts", find(cipherView, "Counter").Text == "12 chars", find(cipherView, "Counter").Text)

-- frequency strip lights up
local stats = find(cipherView, "Stats")
check("frequency stats show", stats.Text:find("12 letters") ~= nil, stats.Text)

-- swap: output becomes input and mode flips to Decrypt
click(find(cipherView, "SwapButton"))
check("swap moves output into input", input.Text == "LXFOPVEFRNHR", input.Text)
check("swap decrypts back", output.Text == "ATTACKATDAWN", output.Text)
check("mode toggle shows Decrypt", find(find(cipherView, "Segmented"), "Decrypt").BackgroundTransparency == 0)

-- a bad key shows a red error and outlines the key box
type(keyBox, "L3MON")
check("bad key gives a message", output.Text:find("letters") ~= nil, output.Text)
check("error dot shows", find(cipherView, "ErrorDot").Visible == true)

-- Library: search and pick Caesar
click(find(window, "Library"))
check("Library opens", visibleView() == "LibraryView", visibleView())
local library = main:FindFirstChild("LibraryView")
local list = find(library, "List")
check("library shows every category", list:FindFirstChild("Encoding") ~= nil and list:FindFirstChild("Substitution") ~= nil)
local searchBox = find(library, "Search"):FindFirstChild("Box", true)
type(searchBox, "rail")
check("search narrows to Rail Fence", find(list, "RailFence") ~= nil and find(list, "Caesar") == nil)
type(searchBox, "zzzz")
check("search with no match says so", find(list, "Text") ~= nil and find(list, "Text").Text:find("Nothing matches") ~= nil)
type(searchBox, "")
click(find(list, "Caesar"))
check("picking a card goes back to Cipher", visibleView() == "CipherView", visibleView())
check("Caesar is selected", cipherName.Text == "Caesar", cipherName.Text)
check("Caesar card has the red dot", find(find(list, "Caesar"), "Selected").Visible == true)

-- the mode stayed on Decrypt; switch back to Encrypt by clicking the toggle
click(find(find(cipherView, "Segmented"), "Encrypt"))
type(keyBox, "3")
type(input, "abc xyz")
check("Caesar encrypts", output.Text == "def abc", output.Text)

-- random key fills the box with a valid key
click(find(cipherView, "RandomButton"))
check("random key is a number", tonumber(keyBox.Text) ~= nil, keyBox.Text)

-- keyless cipher hides the key row
click(find(window, "Library"))
click(find(list, "Base64"))
check("keyless hides the key row", find(cipherView, "KeyRow").Visible == false)
type(input, "hello world")
check("Base64 encrypts", output.Text == "aGVsbG8gd29ybGQ=", output.Text)

-- copy selects the output and shows a toast
find(cipherView, "CopyButton").MouseButton1Click:Fire()
Mock.flush(0.5)
local toast = main:FindFirstChild("Toast")
check("copy shows a toast", toast ~= nil and toast.Text:find("Ctrl%+C") ~= nil, toast and toast.Text)
check("copy selects all of the output", output.SelectionStart == 1 and output.CursorPosition == #output.Text + 1)

-- History has entries now
click(find(window, "History"))
check("History opens", visibleView() == "HistoryView", visibleView())
local history = main:FindFirstChild("HistoryView")
local entry = find(history, "Entry1")
check("history has the Base64 run", entry ~= nil)
if entry then
	-- click an older Vigenère entry and make sure it loads back
	local vig
	for _, row in ipairs(find(history, "List"):GetChildren()) do
		if row.Name:match("^Entry") and row:FindFirstChild("Text") and row:FindFirstChild("Text").Text:find("Vigen") then
			vig = row
		end
	end
	check("history kept the Vigenère run", vig ~= nil)
	if vig then
		click(vig)
		check("history entry loads into Cipher", visibleView() == "CipherView" and cipherName.Text == "Vigenère", cipherName.Text)
		check("history entry restores the output", output.Text ~= "" and not output.Text:find("letters"), output.Text)
	end
end
click(find(window, "History"))
click(find(history, "ClearButton"))
check("clear empties history", find(history, "Empty") ~= nil)

-- Settings: theme, live output, launcher
click(find(window, "Settings"))
local settings = main:FindFirstChild("SettingsView")
local before = window.BackgroundColor3
click(find(find(settings, "Theme"), "Light"))
check("Light theme repaints the window", window.BackgroundColor3 ~= before and window.BackgroundColor3.R > 0.9)
click(find(find(settings, "Theme"), "Dark"))
check("Dark theme comes back", window.BackgroundColor3.R == 0)

local liveRow = find(settings, "Live output")
for _, b in ipairs(find(liveRow, "Segmented"):GetChildren()) do
	if b.ClassName == "TextButton" and b.Name == "false" then
		click(b)
	end
end
click(find(window, "Cipher"))
type(input, "changed")
check("with live off, output waits for Run", output.Text:find("Run") ~= nil, output.Text)
check("Run button shows when live is off", find(cipherView, "RunButton").Visible == true)
click(find(cipherView, "RunButton"))
check("Run computes", output.Text ~= "" and not output.Text:find("Run"), output.Text)

click(find(window, "Settings"))
for _, b in ipairs(find(find(settings, "Corner button"), "Segmented"):GetChildren()) do
	if b.ClassName == "TextButton" and b.Name == "false" then
		click(b)
	end
end
check("launcher can be hidden", gui:FindFirstChild("Launcher").Visible == false)

-- the red dot closes the window
click(find(window, "Brand"))
check("brand dot closes", window.Visible == false)

-- BindableEvent API
local event
for _, child in pairs(rawget(client, "_children")) do
	if child.Name == "CipherControllerToggle" then
		event = child
	end
end
check("toggle event exists", event ~= nil)
if event then
	event.Event:Fire("open")
	Mock.flush()
	check("toggle event opens", window.Visible == true)
end

-- letter frequency math
local Frequency = Shim.require(client:FindFirstChild("Frequency"))
local counts, total, top, ioc = Frequency.analyze("Hello, World")
check("frequency counts letters only", total == 10 and counts[12] == 3 and top == 12, total)
check("index of coincidence", math.abs(ioc - (3 * 2 + 2 * 1) / (10 * 9)) < 1e-9, ioc)
check("no letters means no IoC", select(4, Frequency.analyze("123")) == nil)

-- nothing should be parented to a destroyed object or left without a parent by accident
local orphans = 0
for _, inst in ipairs(gui:GetDescendants()) do
	if rawget(inst, "_destroyed") then
		orphans = orphans + 1
	end
end
check("no destroyed instances left in the tree", orphans == 0, orphans)

print(string.format("\nUI smoke: %d passed, %d failed", passed, failed))
if failed > 0 then
	os.exit(1)
end
