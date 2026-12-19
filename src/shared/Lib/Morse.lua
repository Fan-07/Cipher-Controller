-- International Morse table shared by MorseCode and Morbit.
local Morse = {}

Morse.encode = {
	A = ".-", B = "-...", C = "-.-.", D = "-..", E = ".", F = "..-.", G = "--.",
	H = "....", I = "..", J = ".---", K = "-.-", L = ".-..", M = "--", N = "-.",
	O = "---", P = ".--.", Q = "--.-", R = ".-.", S = "...", T = "-", U = "..-",
	V = "...-", W = ".--", X = "-..-", Y = "-.--", Z = "--..",
	["0"] = "-----", ["1"] = ".----", ["2"] = "..---", ["3"] = "...--", ["4"] = "....-",
	["5"] = ".....", ["6"] = "-....", ["7"] = "--...", ["8"] = "---..", ["9"] = "----.",
	["."] = ".-.-.-", [","] = "--..--", ["?"] = "..--..", ["'"] = ".----.", ["!"] = "-.-.--",
	["/"] = "-..-.", ["("] = "-.--.", [")"] = "-.--.-", ["&"] = ".-...", [":"] = "---...",
	[";"] = "-.-.-.", ["="] = "-...-", ["+"] = ".-.-.", ["-"] = "-....-", ["_"] = "..--.-",
	['"'] = ".-..-.", ["$"] = "...-..-", ["@"] = ".--.-.",
}

Morse.decode = {}
for char, code in pairs(Morse.encode) do
	Morse.decode[code] = char
end

-- Splits text into words of morse codes. Returns a list of words (each a list of codes),
-- or nil + message if a character has no Morse code.
function Morse.words(text)
	local words = {}
	for word in string.gmatch(string.upper(text), "%S+") do
		local codes = {}
		for i = 1, #word do
			local c = string.sub(word, i, i)
			local code = Morse.encode[c]
			if not code then
				return nil, "Morse has no code for '" .. c .. "'"
			end
			codes[#codes + 1] = code
		end
		words[#words + 1] = codes
	end
	return words
end

return Morse
