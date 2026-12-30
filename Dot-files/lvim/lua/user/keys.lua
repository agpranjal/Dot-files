-- Move the cursor several lines with Shift+Arrow.
lvim.keys.normal_mode["<S-Up>"] = "5k"
lvim.keys.normal_mode["<S-Down>"] = "7j"
lvim.keys.insert_mode["<S-Up>"] = "<C-o>5k"
lvim.keys.insert_mode["<S-Down>"] = "<C-o>7j"
lvim.keys.visual_mode["<S-Up>"] = "5k"
lvim.keys.visual_mode["<S-Down>"] = "7j"

lvim.keys.normal_mode["<s-left>"] = ":BufferLineCyclePrev<cr>"
lvim.keys.normal_mode["<s-right>"] = ":BufferLineCycleNext<cr>"

lvim.keys.visual_mode["x"] = "di"
