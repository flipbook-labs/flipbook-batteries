return {
	luau = {
		languagemode = "strict",
		aliases = {
			lint = "~/.lute/typedefs/1.0.1/lint",
			std = "~/.lute/typedefs/1.0.1/std",
			lute = "~/.lute/typedefs/1.0.1/lute",
			lpm = "./.lpm",
			repo = ".",
			root = "./src",
			scripts = ".lute",
		},
	},
	lute = {
		lint = {
			ruleconfigs = {
				if_same_then_else = { off = false },
			},
		},
	},
}
