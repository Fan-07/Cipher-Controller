<h1 align="center">Cipher Controller</h1>

<p align="center">a Roblox cipher tool with 28 ciphers and a UI that builds itself.<br>type a message, pick a cipher, watch it scramble as you type.</p>

Cipher Controller started as a LocalScript that drove four hand-made ScreenGuis. Now it draws its own window. The look is borrowed from [Sono](https://github.com/Fan-07/sono): a black rail on the left, a rounded panel, pill buttons, dot-matrix titles and one red dot. Drop the scripts into your game and it works. You don't name any GUIs, build any buttons or edit any lists.

## Get it

**With Rojo** (recommended). Clone this repo and run `rojo serve`, or `rojo build -o CipherController.rbxm` and drag the file into Studio. `default.project.json` already puts everything in the right place. `rokit install` gets you the exact tool versions.

**By hand** in Studio, recreate this tree. Every `.lua` file becomes a ModuleScript with the same name, minus `.lua`:

| put this | here | as |
|---|---|---|
| `src/shared/` | ReplicatedStorage | a Folder called `CipherController` (with `Registry`, plus `Lib` and `Ciphers` folders) |
| `src/client/init.client.lua` | StarterPlayer › StarterPlayerScripts | a **LocalScript** called `CipherController` |
| everything else in `src/client/` | inside that LocalScript | ModuleScripts (and a `Views` folder) |

Press play, then **F2** or the little **Cipher** pill in the bottom left.

## The window

Four places, all in the rail on the left, same as Sono.

| screen | what happens there |
|---|---|
| **Cipher** | Encrypt / Decrypt toggle, the message box, the key (with a **Random** button), live output, **Copy** and **Swap** |
| **Library** | all 28 ciphers as cards, grouped by kind, with search. press Enter in search to take the first match |
| **History** | your last 30 runs. click one to load it back (cipher, mode, key and all) |
| **Settings** | dark / light, live output on or off, reduced motion, show or hide the corner pill |

Under the message there's a **letter frequency** strip, a dot-matrix bar chart of the output in the same style as Sono's visualizer. The most common letter gets the red dot. It also shows the **index of coincidence**: around 0.066 means normal language or a simple swap (Caesar, Atbash, substitution), and around 0.038 means something polyalphabetic like Vigenère. It's handy when you're trying to crack something.

Some details worth knowing:

- Errors come out in plain words, in red, in the output box ("Shift has to be a whole number, like 3 or -5"). Bad keys outline the key box in red. Nothing crashes the UI, because every cipher runs inside `pcall`.
- Each cipher remembers its own key while you switch around.
- **Copy** selects the whole output for you. Roblox doesn't let games write to the clipboard, so you still press Ctrl+C (Cmd+C on Mac). On phones the normal copy menu shows up.
- **Swap** moves the output into the input and flips the mode, so you can check a round trip in one click.
- Drag the window by its rail. It scales down to fit small screens and phones.
- Click the red dot at the top of the rail to close.

## Ciphers

| cipher | kind | key | what it does |
|---|---|---|---|
| Affine | Substitution | two numbers, e.g. `5, 8` | each letter x becomes (a·x + b) mod 26. a must share no factor with 26 |
| Atbash | Substitution | none | flips the alphabet: A↔Z, B↔Y… |
| Caesar | Substitution | a whole number | slides every letter along the alphabet |
| DRYAD | Substitution | 10 different letters | swaps digits 0-9 for the key's letters |
| Keyword Substitution | Substitution | a keyword or a full alphabet | keyword letters first, then the rest of A-Z |
| ROT13 | Substitution | none | Caesar 13, its own inverse |
| ROT47 | Substitution | none | rotates every visible ASCII character, so numbers and symbols too |
| Beaufort | Polyalphabetic | keyword | key minus letter. encrypt and decrypt are the same step |
| Beaufort Autokey | Polyalphabetic | keyword | Beaufort keyed by the keyword and then the message |
| Vigenère | Polyalphabetic | keyword | shifts by a repeating keyword |
| Vigenère Autokey | Polyalphabetic | keyword | Vigenère keyed by the keyword and then the message |
| Columnar Transposition | Transposition | keyword | rows under the keyword, columns read in alphabetical order. no padding |
| Rail Fence | Transposition | rails, 2-30 | zigzag across rails, read rail by rail |
| Playfair | Polygraphic | keyword | letter pairs on a 5×5 grid. I/J share a cell, doubled letters get an X |
| Morbit | Fractionated | a 9-letter word | Morse, then symbol pairs become digits 1-9 |
| A0Z25 / A1Z26 | Encoding | none | letters as numbers. digits are written `#5` so they don't get mixed up |
| Baconian | Encoding | none | every letter as five A's and B's |
| Binary, Base5, Hex, Base32, Base58, Base62, Base64, Base85, Decimal Bytes | Encoding | none | byte encodings. all of them handle any text, including emoji and long messages |
| Morse Code | Encoding | none | dots and dashes, `/` between words |

## Add your own cipher

Make a ModuleScript in `ReplicatedStorage.CipherController.Ciphers`. That's it. It shows up in the Library next time you play.

```lua
local Alphabet = require(script.Parent.Parent:WaitForChild("Lib"):WaitForChild("Alphabet"))

return {
	Name = "Reverse",                -- unique, no spaces
	DisplayName = "Reverse Words",   -- optional, shown in the UI
	Category = "Transposition",      -- optional: Substitution, Polyalphabetic, Transposition,
	                                 -- Polygraphic, Fractionated, Encoding, or your own
	Description = "Flips the order of every word.",

	-- leave Key out for a keyless cipher
	Key = { Label = "Times", Placeholder = "how many times, e.g. 1" },
	ValidateKey = function(key)      -- optional: return false, "message" to show in red
		return tonumber(key) ~= nil, "Times has to be a number"
	end,
	RandomKey = function(rng)        -- optional: powers the Random button. rng(min, max) -> integer
		return tostring(rng(1, 3))
	end,

	Encrypt = function(text, key)
		-- return the result, or nil, "a friendly error"
		return (text:gsub("%S+", string.reverse))
	end,
	Decrypt = function(text, key)
		return (text:gsub("%S+", string.reverse))
	end,
}
```

`Lib` has helpers for letter ciphers: `Alphabet.mapLetters` (shift letters and keep case and punctuation), `Alphabet.keyword` (check a keyword), `Alphabet.substitute`, `Radix` and `BitPack` for byte encodings, and `Morse` for the Morse table.

Modules written for the old version (`return result, false` / `return nil, true`) still load. Add `Keyed = true` to an old keyed one so it gets a key box.

## Config

`src/client/Config.lua`:

| setting | default | does |
|---|---|---|
| `ToggleKey` | `Enum.KeyCode.F2` | opens and closes the window. `nil` turns it off |
| `ShowLauncher` | `true` | the Cipher pill in the corner (players can hide it in Settings) |
| `LauncherPosition` | bottom left | where the pill sits |
| `OpenOnJoin` | `false` | open as soon as the player spawns |
| `Theme` | `"Dark"` | or `"Light"` |
| `LiveOutput` | `true` | update while typing, or wait for **Run** |
| `DefaultCipher` | `"Vigenere"` | selected the first time |
| `HistorySize` | `30` | how many runs History keeps |
| `FontFamily` | BuilderSans | any Roblox font family |
| `DisplayOrder` | `50` | raise it if other UI covers the window |

Other scripts can open the window too. Fire the BindableEvent the LocalScript creates:

```lua
local event = player.PlayerScripts:WaitForChild("CipherController"):WaitForChild("CipherControllerToggle")
event:Fire("open")   -- or "close", "toggle"
```

## Tests

Every cipher is checked against known answers (Wikipedia's Vigenère, Playfair, Rail Fence and Affine examples, the RFC Base32/Base64 vectors and so on). They also get round trips with random keys, fuzzing with random bytes, and bad input that has to come back as a message instead of a crash. The UI gets built against a small fake of the Roblox API, which errors on any property Roblox doesn't have, and then clicked through: open, type, switch cipher, swap, copy, history, themes.

```sh
lua5.1 tests/run.lua        # ~1,600 cipher checks
lua5.1 tests/ui_smoke.lua   # builds and clicks through the UI
```

GitHub Actions runs both on every push.

| folder | what's in it |
|---|---|
| `src/shared/Ciphers` | one ModuleScript per cipher |
| `src/shared/Lib` | helpers the ciphers share |
| `src/shared/Registry.lua` | finds the ciphers, checks keys, runs them safely |
| `src/client` | the UI: `App` (window, rail, launcher), `Views/` (the four screens), `Ui` (buttons, toggles, fields), `Theme` (Sono's colors), `DotText` + `DotFont` (dot-matrix lettering) |
| `tests` | the test suites and the Roblox fake |
| `tools/dotfont.py` | rebuilds `DotFont.lua` from the Doto font |

## Coming from v1

You don't need `AllGUI`, `ModeGUI`, `Cipher1GUI` or `Cipher2GUI` anymore, so delete them. The old `CipherModules` folder gets replaced by `CipherController.Ciphers`. Bugs fixed along the way:

- Morbit printed `?` for most letters.
- Base32, Base58 and Base62 garbled anything longer than about 6 characters.
- Caesar crashed on keys like `2.5`.
- Columnar Transposition left `X` padding in the decoded text.
- The optional modules never reported bad input.

The dot-matrix lettering is sampled from [Doto](https://github.com/oliverlalan/Doto) (SIL Open Font License, see `licenses/Doto-OFL.txt`). It's the same font Sono uses for its titles.
