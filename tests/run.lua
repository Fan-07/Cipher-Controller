--[[
	Test suite for every cipher + the registry.

	    lua5.1 tests/run.lua

	Exits non-zero if anything fails.
]]

package.path = "./tests/?.lua;" .. package.path
local Shim = require("shim")

local root = Shim.tree("src/shared", "CipherController")
local Registry = Shim.require(root.Registry)
local registry = Registry.fromFolder(root.Ciphers)

math.randomseed(1234)
local rng = function(a, b)
	return math.random(a, b)
end

local passed, failed = 0, 0
local failures = {}

local function check(name, cond, detail)
	if cond then
		passed = passed + 1
	else
		failed = failed + 1
		failures[#failures + 1] = name .. (detail and ("\n      " .. detail) or "")
	end
end

local function show(s)
	return string.format("%q", tostring(s))
end

local function run(cipherName, mode, text, key)
	local cipher = registry:get(cipherName)
	assert(cipher, "no cipher " .. cipherName)
	return Registry.run(cipher, mode, text, key)
end

local function expect(cipherName, mode, text, key, want)
	local ok, got = run(cipherName, mode, text, key)
	check(
		string.format("%s %s %s", cipherName, mode, show(text)),
		ok and got == want,
		"want " .. show(want) .. ", got " .. show(got)
	)
end

local function expectError(cipherName, mode, text, key, label)
	local ok, msg = run(cipherName, mode, text, key)
	check(string.format("%s rejects %s", cipherName, label), not ok and type(msg) == "string" and msg ~= "", "got " .. show(msg))
end

---------------------------------------------------------------------------
-- known answers (from Wikipedia / standard references)
---------------------------------------------------------------------------
expect("Caesar", "Encrypt", "Hello, World!", "3", "Khoor, Zruog!")
expect("Caesar", "Decrypt", "Khoor, Zruog!", "3", "Hello, World!")
expect("Caesar", "Encrypt", "abc", "-1", "zab")
expect("ROT13", "Encrypt", "Hello", nil, "Uryyb")
expect("ROT47", "Encrypt", "Hello", nil, "w6==@")
expect("Atbash", "Encrypt", "Hello", nil, "Svool")
expect("Affine", "Encrypt", "AFFINE CIPHER", "5, 8", "IHHWVC SWFRCP")
expect("Vigenere", "Encrypt", "ATTACKATDAWN", "LEMON", "LXFOPVEFRNHR")
expect("Vigenere", "Encrypt", "attack at dawn", "lemon", "lxfopv ef rnhr")
expect("VigenereAutokey", "Encrypt", "ATTACKATDAWN", "QUEENLY", "QNXEPVYTWTWP")
expect("Beaufort", "Encrypt", "DEFENDTHEEASTWALLOFTHECASTLE", "FORTIFICATION", "CKMPVCPVWPIWUJOGIUAPVWRIWUUK")
expect("RailFence", "Encrypt", "WEAREDISCOVEREDFLEEATONCE", "3", "WECRLTEERDSOEEFEAOCAIVDEN")
expect("ColumnarTransposition", "Encrypt", "WEAREDISCOVEREDFLEEATONCE", "ZEBRAS", "EVLNACDTESEAROFODEECWIREE")
expect("Substitution", "Encrypt", "Flee at once", "ZEBRAS", "Siaa zq lkba")
expect("DRYAD", "Encrypt", "Grid 2024", "PLUMBERSKY", "Grid UPUB")
expect("DRYAD", "Decrypt", "UPUB", "PLUMBERSKY", "2024")
expect("MorseCode", "Encrypt", "SOS help", nil, "... --- ... / .... . .-.. .--.")
expect("MorseCode", "Decrypt", "... --- ... / .... . .-.. .--.", nil, "SOS HELP")
-- first 10 digits worked out by hand from the WISECRACK table, the rest is a regression check
expect("Morbit", "Encrypt", "ONCE UPON A TIME", "WISECRACK", "27435881512827465679378")
expect("Baconian", "Encrypt", "Hi", nil, "AABBB ABAAA")
expect("A1Z26", "Encrypt", "Hi you!", nil, "8-9 25-15-21-!")
expect("A1Z26", "Encrypt", "R2D2", nil, "18-#2-4-#2")
expect("A1Z26", "Decrypt", "18-#2-4-#2", nil, "R2D2")
expect("A1Z26", "Decrypt", "8-9 25-15-21-!", nil, "HI YOU!")
expect("A0Z25", "Encrypt", "az", nil, "0-25")
expect("Base2", "Encrypt", "Hi", nil, "01001000 01101001")
expect("Base5", "Encrypt", "A", nil, "230")
expect("Base16", "Encrypt", "Hi", nil, "48 69")
expect("Base16", "Decrypt", "0x48 0x69", nil, "Hi")
expect("Base32", "Encrypt", "foobar", nil, "MZXW6YTBOI======")
expect("Base32", "Encrypt", "f", nil, "MY======")
expect("Base64", "Encrypt", "Man", nil, "TWFu")
expect("Base64", "Encrypt", "Ma", nil, "TWE=")
expect("Base64", "Encrypt", "M", nil, "TQ==")
expect("Base64", "Decrypt", "aGVsbG8gd29ybGQ=", nil, "hello world")
expect("Base58", "Encrypt", "Hello World!", nil, "2NEpo7TZRRrLZSi2U")
expect("Base58", "Encrypt", "\0\0abc", nil, "11ZiCa")
expect("Base62", "Encrypt", "hello", nil, "7tQLFHz")
expect("Base85", "Encrypt", "hello", nil, "BOu!rDZ")
expect("Base85", "Decrypt", "<~BOu!rDZ~>", nil, "hello")
expect("Base100", "Encrypt", "Hi", nil, "[72][105]")

do
	local ok, got = run("Playfair", "Encrypt", "Hide the gold in the tree stump", "PLAYFAIR EXAMPLE")
	got = ok and got:gsub(" ", "") or got
	check("Playfair known answer", got == "BMODZBXDNABEKUDMUIXMMOUVIF", "got " .. show(got))
	local ok2, back = run("Playfair", "Decrypt", "BM OD ZB XD NA BE KU DM UI XM MO UV IF", "PLAYFAIR EXAMPLE")
	check("Playfair decrypt", ok2 and back == "HIDETHEGOLDINTHETREXESTUMP", "got " .. show(back))
end

---------------------------------------------------------------------------
-- round trips: decrypt(encrypt(x)) == x (or a normalized x for lossy ciphers)
---------------------------------------------------------------------------
local SAMPLES = {
	"Hello, World!",
	"The quick brown fox jumps over the lazy dog. 1234567890",
	"a",
	"ZZZ zzz",
	"Meet me where the river bends; bring the blue umbrella.",
	string.rep("Long message ", 40),
}

local BYTES = { "\0", "\0\0\1", "\255\254\253", "abc\0def", "\226\156\147 unicode \240\159\148\146" }

local function collapse(s)
	return (s:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", ""))
end

local NORMALIZE = {
	MorseCode = function(s)
		return collapse(s:upper())
	end,
	Morbit = function(s)
		return collapse(s:upper())
	end,
	A1Z26 = function(s)
		return collapse(s:upper())
	end,
	A0Z25 = function(s)
		return collapse(s:upper())
	end,
	Baconian = function(s)
		return collapse(s:upper():gsub("[^A-Z%s]", ""))
	end,
}

-- these only work on some inputs
local SKIP = {
	Playfair = true, -- adds X fillers, tested above
	DRYAD = true, -- digits only, tested below
	Morbit = { ["Meet me where the river bends; bring the blue umbrella."] = false },
}

local BYTE_SAFE = {
	Base2 = true, Base5 = true, Base16 = true, Base32 = true, Base58 = true,
	Base62 = true, Base64 = true, Base85 = true, Base100 = true, ROT47 = false,
}

for _, cipher in ipairs(registry:list()) do
	if SKIP[cipher.Name] ~= true then
		local normalize = NORMALIZE[cipher.Name] or function(s)
			return s
		end
		local inputs = {}
		for _, s in ipairs(SAMPLES) do
			inputs[#inputs + 1] = s
		end
		if BYTE_SAFE[cipher.Name] then
			for _, s in ipairs(BYTES) do
				inputs[#inputs + 1] = s
			end
		end
		for trial = 1, 3 do
			local key = cipher.Keyed and cipher.RandomKey(rng) or nil
			if cipher.Keyed then
				local keyOk, why = Registry.checkKey(cipher, key)
				check(cipher.Name .. " random key is valid: " .. show(key), keyOk, why)
			end
			for _, input in ipairs(inputs) do
				local ok, encrypted = Registry.run(cipher, "Encrypt", input, key)
				if ok then
					local ok2, decrypted = Registry.run(cipher, "Decrypt", encrypted, key)
					check(
						string.format("%s round trip (key %s) %s", cipher.Name, show(key), show(input):sub(1, 40)),
						ok2 and decrypted == normalize(input),
						"encrypted " .. show(encrypted):sub(1, 80) .. "\n      decrypted " .. show(decrypted):sub(1, 80)
					)
				else
					check(string.format("%s encrypts %s", cipher.Name, show(input):sub(1, 40)), false, encrypted)
				end
			end
		end
	end
end

-- DRYAD works on digits
for _ = 1, 20 do
	local key = registry:get("DRYAD").RandomKey(rng)
	local digits = tostring(math.random(0, 999999999))
	local _, enc = run("DRYAD", "Encrypt", digits, key)
	local _, dec = run("DRYAD", "Decrypt", enc, key)
	check("DRYAD round trip " .. digits .. " / " .. key, dec == digits, "got " .. show(dec))
end

-- fuzz the byte encoders with random binary
for _, name in ipairs({ "Base2", "Base5", "Base16", "Base32", "Base58", "Base62", "Base64", "Base85", "Base100" }) do
	for _ = 1, 40 do
		local len = math.random(1, 60)
		local bytes = {}
		for i = 1, len do
			bytes[i] = string.char(math.random(0, 255))
		end
		local input = table.concat(bytes)
		local _, enc = run(name, "Encrypt", input)
		local ok, dec = run(name, "Decrypt", enc)
		check(name .. " fuzz len " .. len, ok and dec == input, "got " .. show(dec):sub(1, 60))
	end
end

-- fuzz the letter ciphers with random printable text and random keys
for _, name in ipairs({ "Caesar", "Affine", "Substitution", "Vigenere", "VigenereAutokey", "Beaufort", "BeaufortAutokey", "ColumnarTransposition", "RailFence", "ROT13", "ROT47", "Atbash" }) do
	local cipher = registry:get(name)
	for _ = 1, 40 do
		local len = math.random(1, 80)
		local chars = {}
		for i = 1, len do
			chars[i] = string.char(math.random(32, 126))
		end
		local input = table.concat(chars)
		local key = cipher.Keyed and cipher.RandomKey(rng) or nil
		local _, enc = Registry.run(cipher, "Encrypt", input, key)
		local ok, dec = Registry.run(cipher, "Decrypt", enc, key)
		check(name .. " fuzz " .. show(input):sub(1, 30), ok and dec == input, "key " .. show(key) .. " got " .. show(dec))
	end
end

---------------------------------------------------------------------------
-- errors come back as friendly messages, never crashes
---------------------------------------------------------------------------
expectError("Caesar", "Encrypt", "hi", "2.5", "a decimal shift")
expectError("Caesar", "Encrypt", "hi", "abc", "a word as a shift")
expectError("Caesar", "Encrypt", "hi", "", "an empty key")
expectError("Vigenere", "Encrypt", "hi", "abc123", "a keyword with digits")
expectError("Affine", "Encrypt", "hi", "2, 3", "an even 'a'")
expectError("Affine", "Encrypt", "hi", "5", "a single number")
expectError("DRYAD", "Encrypt", "123", "ABCDEFGHIA", "repeated letters")
expectError("DRYAD", "Encrypt", "123", "ABC", "a short key")
expectError("Morbit", "Encrypt", "hi", "SHORT", "a short key")
expectError("Morbit", "Decrypt", "1230", "WISECRACK", "a zero")
expectError("RailFence", "Encrypt", "hi", "1", "one rail")
expectError("ColumnarTransposition", "Encrypt", "hi", "A", "a 1-letter keyword")
expectError("Playfair", "Decrypt", "ABC", "KEY", "an odd number of letters")
expectError("MorseCode", "Decrypt", "...---...---", nil, "unknown morse")
expectError("MorseCode", "Encrypt", "~", nil, "a character with no code")
expectError("Baconian", "Decrypt", "AABB", nil, "a short group")
expectError("Baconian", "Decrypt", "BBBBB", nil, "a group past Z")
expectError("Base2", "Decrypt", "0101", nil, "4 bits")
expectError("Base2", "Decrypt", "01020101", nil, "a 2")
expectError("Base5", "Decrypt", "9", nil, "digit 9")
expectError("Base5", "Decrypt", "4444", nil, "a value over 255")
expectError("Base16", "Decrypt", "4G", nil, "a G")
expectError("Base32", "Decrypt", "MZ1W", nil, "a 1")
expectError("Base58", "Decrypt", "0OIl", nil, "lookalike characters")
expectError("Base64", "Decrypt", "@@@@", nil, "@ signs")
expectError("Base85", "Decrypt", "hello world v", nil, "a v")
expectError("Base100", "Decrypt", "[72] hi", nil, "stray text")
expectError("Base100", "Decrypt", "[999]", nil, "a value over 255")
expectError("A1Z26", "Decrypt", "27", nil, "27")
expectError("Vigenere", "Encrypt", "", "KEY", "empty text")

---------------------------------------------------------------------------
-- registry
---------------------------------------------------------------------------
check("registry found 28 ciphers", registry:count() == 28, "found " .. registry:count())

do
	local groups = registry:groups()
	local names = {}
	for _, g in ipairs(groups) do
		names[#names + 1] = g.name
	end
	check(
		"groups come in a fixed order",
		table.concat(names, ",") == "Substitution,Polyalphabetic,Transposition,Polygraphic,Fractionated,Encoding",
		table.concat(names, ",")
	)

	local found = {}
	for _, g in ipairs(registry:groups("vig")) do
		for _, c in ipairs(g.ciphers) do
			found[c.Name] = true
		end
	end
	check("search 'vig' finds Vigenere", found.Vigenere and found.VigenereAutokey and not found.Base64)
	local enc = {}
	for _, c in ipairs(groups[#groups].ciphers) do
		enc[#enc + 1] = c.Name
	end
	local joined = table.concat(enc, ",")
	check("numbers sort naturally", joined:find("Base5,Base16") ~= nil or joined:find("Base5,Base32") ~= nil, joined)
	check("search with no match is empty", #registry:groups("zzzz-nothing") == 0)
end

do
	local custom = Registry.new({
		{ Name = "Legacy", Keyed = true, Encrypt = function(t, k) return t .. k, false end, Decrypt = function() return nil, true end },
		{ Name = "Boom", Category = "Mine", Encrypt = function() error("kaboom") end, Decrypt = function(t) return t end },
		{ Name = "NoDecrypt", Encrypt = function(t) return t end },
	})
	check("broken modules are skipped", custom:count() == 2, "count " .. custom:count())
	local legacy = custom:get("Legacy")
	check("legacy Keyed flag gives a key box", legacy.Keyed and legacy.Key.Label == "Key")
	local ok, out = Registry.run(legacy, "Encrypt", "ab", "c")
	check("legacy (result, false) still works", ok and out == "abc", show(out))
	local ok2, msg = Registry.run(legacy, "Decrypt", "ab", "c")
	check("legacy (nil, true) gives a message", not ok2 and msg:find("Legacy") ~= nil, show(msg))
	local ok3, msg3 = Registry.run(custom:get("Boom"), "Encrypt", "x")
	check("a crashing cipher is caught", not ok3 and msg3:find("kaboom") ~= nil, show(msg3))
	local groups = custom:groups()
	check("custom categories land after built-ins", groups[#groups].name == "Other" or groups[#groups].name == "Mine")
end

---------------------------------------------------------------------------
print(string.format("\n%d passed, %d failed", passed, failed))
if failed > 0 then
	for _, f in ipairs(failures) do
		print("  FAIL " .. f)
	end
	os.exit(1)
end
