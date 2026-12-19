local ROT47 = {
	Name = "ROT47",
	Category = "Substitution",
	Description = "Rotates every visible ASCII character (! to ~) by 47, so numbers and symbols change too.",
}

function ROT47.Encrypt(text)
	return (string.gsub(text, "[!-~]", function(c)
		return string.char(33 + (string.byte(c) - 33 + 47) % 94)
	end))
end

ROT47.Decrypt = ROT47.Encrypt

return ROT47
