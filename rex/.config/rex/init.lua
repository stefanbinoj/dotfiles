-- Rex keybindings, mirroring tmux (prefix = ctrl+s).
-- Apply changes with ctrl+s > r, or `rex config reload`.

-- Split: % side by side, " stacked (US layout)
rex.bind("ctrl+s>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+s>shift+'", "pane.split", { direction = "down" })

-- Close: ctrl+s > x for the pane, cmd+w for the whole tab (Rex's default is the pane)
rex.bind("ctrl+s>x", "pane.close")
rex.bind("cmd+w", "client.tab.close")

rex.bind("ctrl+s>r", "client.config.reload")
rex.bind("ctrl+s>space", "pane.copy_mode.enter")

-- Move across panes
rex.bind("ctrl+s>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+s>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+s>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+s>l", "pane.focus", { direction = "right" })

-- Resize panes
rex.bind("ctrl+s>left", "pane.resize", { direction = "left" })
rex.bind("ctrl+s>down", "pane.resize", { direction = "down" })
rex.bind("ctrl+s>up", "pane.resize", { direction = "up" })
rex.bind("ctrl+s>right", "pane.resize", { direction = "right" })

-- Set by hand in Rex's settings (cmd+,). Rex can't read these from this file,
-- so redo them on a new machine:
--   Terminal font         GeistMono Nerd Font (brew: font-geist-mono-nerd-font)
--   Font size             12
--   Ligatures             off
--   Font smoothing        on  (closest to Ghostty's font-thicken)
--   Padding X             16
--   Padding Y             10  (applies to top and bottom)
--   Pane header behavior  Hidden  (removes the title bar above each pane)
