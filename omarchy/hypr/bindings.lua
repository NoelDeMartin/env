-- Personal keybinding overrides.

-- Unbind defaults before replacing them.
hl.unbind("SUPER + T")       -- was: toggle floating/tiling
hl.unbind("SUPER + F")       -- was: full screen
hl.unbind("SUPER + SHIFT + B") -- was: browser
hl.unbind("SUPER + SHIFT + F") -- was: file manager
hl.unbind("SUPER + RETURN") -- was: terminal
hl.unbind("SUPER + Q") -- was: quit
hl.unbind("SUPER + L") -- was: cycle workspace layout

-- Navigation
o.bind("CTRL + SHIFT + SPACE", "Launch apps", "omarchy-menu toggle apps")
o.bind("SHIFT + F11", "Full width", hl.dsp.window.fullscreen({ mode = "maximized" }))
o.bind("CTRL + ALT + RIGHT", "Next workspace", hl.dsp.focus({ workspace = "e+1" }))
o.bind("CTRL + ALT + LEFT", "Previous workspace", hl.dsp.focus({ workspace = "e-1" }))

-- Media
o.rebind("ALT + SPACE", "Play/Pause", "omarchy-shell media playPause")
o.bind("ALT + RIGHT", "Next track", "omarchy-shell media next")
o.bind("ALT + LEFT", "Previous track", "omarchy-shell media previous")
o.bind("CTRL + ALT + UP", "Volume up", "omarchy-audio-output-volume raise")
o.bind("CTRL + ALT + DOWN", "Volume down", "omarchy-audio-output-volume lower")

-- Dictation
if o.dictation_installed() then
  o.bind("ALT + O", "Toggle dictation", "omarchy-dictation toggle")
end

-- Apps
o.bind("SUPER + T", "Terminal", { omarchy = "terminal" })
o.bind("SUPER + RETURN", "Herdr", { launch = "xdg-terminal-exec --dir=" .. (os.getenv("HOME") or "") .. "/Work herdr" })
o.bind("SUPER + B", "Browser", { omarchy = "browser" })
o.bind("SUPER + SHIFT + B", "Browser (private)", { omarchy = "browser --private" })
o.bind("SUPER + F", "File manager", { omarchy = "nautilus" })
o.bind("SUPER + SHIFT + F", "File manager (cwd)", { omarchy = "nautilus-cwd" })
o.bind("SUPER + Q", "Sublime Text", { launch = "subl" })
o.bind("SUPER + Y", "Code Editor", { launch = "code" })
o.bind("SUPER + A", "Agent", { launch = "omarchy agent" })
o.bind("SUPER + E", "Emoji picker", "omarchy-shell shell toggle omarchy.emojis")

-- Screenshots
o.rebind("PRINT", "Screenshot", "omasnap")
o.rebind("SUPER + CTRL + ALT + C", "Screenshot", "omasnap")

-- System
o.bind("SUPER + L", "Lock system", "omarchy-system-lock")
