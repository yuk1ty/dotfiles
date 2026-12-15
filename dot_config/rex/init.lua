local p = "ctrl+t>"

-- Send literal Ctrl+T to the terminal
rex.bind(p .. "ctrl+t", "pane.send_key", { key = "ctrl+t" })

-- App / UI (herdr: ?, s, shift+r, b, o, q)
rex.bind(p .. "shift+/", "client.palette.toggle")
rex.bind(p .. "s", "client.settings")
rex.bind(p .. "shift+r", "client.config.reload")
rex.bind(p .. "b", "client.sidebar.toggle")
rex.bind(p .. "o", "pane.view_activity")
rex.bind(p .. "q", "client.window.close")

-- Session / Workspace (herdr: w, g, shift+n, shift+w, shift+d, , / .)
rex.bind(p .. "w", "session.switch")
rex.bind(p .. "g", "pane.go_to")
rex.bind(p .. "shift+n", "session.new")
rex.bind(p .. "shift+w", "session.rename")
rex.bind(p .. "shift+d", "session.close")
rex.bind(p .. ",", "session.previous")
rex.bind(p .. ".", "session.next")

-- Scratch floating pane (herdr custom popup: prefix+t)
rex.bind(p .. "t", "pane.new_floating")

-- Tabs (herdr: c, shift+t, p, n, shift+x, 1..9)
rex.bind(p .. "c", "client.tab.new")
rex.bind(p .. "shift+t", "client.tab.rename")
rex.bind(p .. "p", "client.tab.previous")
rex.bind(p .. "n", "client.tab.next")
rex.bind(p .. "shift+x", "client.tab.close")

for i = 1, 9 do
  rex.bind(p .. tostring(i), "client.tab.goto", { index = i })
end

-- Panes (herdr: v, -, x, z, shift+p, e, h/j/k/l, tab/shift+tab)
rex.bind(p .. "v", "pane.split", { direction = "right" })
rex.bind(p .. "-", "pane.split", { direction = "down" })
rex.bind(p .. "x", "pane.close")
rex.bind(p .. "z", "pane.zoom")
rex.bind(p .. "shift+p", "pane.rename")
rex.bind(p .. "e", "pane.copy_mode.enter")

rex.bind(p .. "h", "pane.focus", { direction = "left" })
rex.bind(p .. "j", "pane.focus", { direction = "down" })
rex.bind(p .. "k", "pane.focus", { direction = "up" })
rex.bind(p .. "l", "pane.focus", { direction = "right" })
rex.bind(p .. "tab", "pane.focus_next")
rex.bind(p .. "shift+tab", "pane.focus_previous")

-- Resize mode (herdr: prefix+r)
rex.mode("resize", { exclusive = true })
rex.bind(p .. "r", "client.mode.enter", { name = "resize" })

rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/l", "pane.resize", { direction = "right" })
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })

rex.bind("resize/shift+h", "pane.resize", { direction = "left", amount = 15 })
rex.bind("resize/shift+j", "pane.resize", { direction = "down", amount = 15 })
rex.bind("resize/shift+k", "pane.resize", { direction = "up", amount = 15 })
rex.bind("resize/shift+l", "pane.resize", { direction = "right", amount = 15 })

rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/q", "client.mode.exit")
