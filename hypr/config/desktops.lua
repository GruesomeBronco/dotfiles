-- Shared desktops across both monitors, like KDE virtual desktops.
-- Desktop N = workspace N on the main monitor + workspace 10+N on the laptop screen.
-- Switching a desktop switches both monitors at once; focus stays on the monitor you were on.

local DESKTOPS = 4
local MONITORS = {
    { name = "HDMI-A-1", offset = 0  },  -- Samsung (main)
    { name = "eDP-1",    offset = 10 },  -- laptop
}

for n = 1, DESKTOPS do
    for _, m in ipairs(MONITORS) do
        hl.workspace_rule({ workspace = tostring(m.offset + n), monitor = m.name, default = (n == 1), persistent = true })
    end
end

local function offset_of(monitor_name)
    for _, m in ipairs(MONITORS) do
        if m.name == monitor_name then return m.offset end
    end
    return 0
end

local function current_desktop()
    local ws = hl.get_active_workspace()
    if not ws or not ws.id then return 1 end
    local n = ws.id % 10
    if n < 1 or n > DESKTOPS then return 1 end
    return n
end

local syncing = false

local function go_to_desktop(n)
    syncing = true
    local active = hl.get_active_monitor()
    local active_name = active and active.name or MONITORS[1].name
    -- other monitors first, the active one last, so focus stays where it was
    for _, m in ipairs(MONITORS) do
        if m.name ~= active_name and hl.get_monitor(m.name) then
            hl.dispatch(hl.dsp.focus({ workspace = m.offset + n }))
        end
    end
    hl.dispatch(hl.dsp.focus({ workspace = offset_of(active_name) + n }))
    syncing = false
end

local function move_window_to_desktop(n, follow)
    local active = hl.get_active_monitor()
    local off = offset_of(active and active.name or MONITORS[1].name)
    if follow == false then
        hl.dispatch(hl.dsp.window.move({ workspace = off + n, follow = false }))
    else
        hl.dispatch(hl.dsp.window.move({ workspace = off + n }))
        go_to_desktop(n)  -- keep the other monitor in sync too
    end
end

local function step(delta)
    local n = (current_desktop() - 1 + delta) % DESKTOPS + 1
    go_to_desktop(n)
end

local function step_with_window(delta)
    local n = (current_desktop() - 1 + delta) % DESKTOPS + 1
    move_window_to_desktop(n)
end

for n = 1, DESKTOPS do
    hl.bind("CONTROL + F" .. n,          function() go_to_desktop(n) end, { description = "Рабочие столы|Перейти на стол 1–4" }) -- KDE: Ctrl+F1..F4
    hl.bind("SUPER + CONTROL + F" .. n,  function() move_window_to_desktop(n) end, { description = "Рабочие столы|Перенести окно на стол 1–4" }) -- move window to desktop
end
-- Super+1..4 / Super+Shift+1..4 (code:10..13 = digit row, works on any layout)
for n = 1, DESKTOPS do
    hl.bind("SUPER + code:" .. (9 + n),         function() go_to_desktop(n) end, { description = "Рабочие столы|Перейти на стол 1–4" })
    hl.bind("SUPER + SHIFT + code:" .. (9 + n), function() move_window_to_desktop(n) end, { description = "Рабочие столы|Перенести окно на стол 1–4" })
end

-- Super+Numpad 1..4 (code:87,88,89,83 = KP_1..KP_4, works with NumLock on or off)
local NUMPAD = { 87, 88, 89, 83 }
for n = 1, DESKTOPS do
    hl.bind("SUPER + code:" .. NUMPAD[n], function() go_to_desktop(n) end, { description = "Рабочие столы|Перейти на стол 1–4 (Numpad)" })
end

-- Ctrl+Alt+Left/Right: previous/next desktop (Super+Ctrl+arrows left unbound)
hl.bind("CONTROL + ALT + Right", function() step(1) end, { description = "Рабочие столы|Следующий стол" })
hl.bind("CONTROL + ALT + Left",  function() step(-1) end, { description = "Рабочие столы|Предыдущий стол" })

-- Super+Alt+1..4: send the window to desktop N and stay here
for n = 1, DESKTOPS do
    hl.bind("SUPER + ALT + code:" .. (9 + n), function() move_window_to_desktop(n, false) end, { description = "Рабочие столы|Отправить окно на стол 1–4 (без перехода)" })
end

-- Ctrl+Alt+Shift+Left/Right: take the window to the previous/next desktop
hl.bind("CONTROL + ALT + SHIFT + Right", function() step_with_window(1) end, { description = "Рабочие столы|Окно на следующий стол" })
hl.bind("CONTROL + ALT + SHIFT + Left",  function() step_with_window(-1) end, { description = "Рабочие столы|Окно на предыдущий стол" })

-- Super+wheel: scroll through desktops
hl.bind("SUPER + mouse_up",   function() step(1) end, { description = "Рабочие столы|Следующий стол (колесо)" })
hl.bind("SUPER + mouse_down", function() step(-1) end, { description = "Рабочие столы|Предыдущий стол (колесо)" })

-- Keep monitors in sync whatever changed the desktop (dock click, Alt+Tab, window switcher, focusing
-- a window on another desktop): when a monitor lands on desktop N, the other monitors follow to N.
-- Uses the workspace from the event itself: hl.get_active_workspace() is not updated yet at that point.
hl.on("workspace.active", function(ws)
    if syncing or not ws or not ws.id then return end
    local n = ws.id % 10
    if ws.id < 1 or ws.id > 20 or n < 1 or n > DESKTOPS then return end
    local here = ws.monitor and ws.monitor.name
    syncing = true
    for _, m in ipairs(MONITORS) do
        local mon = hl.get_monitor(m.name)
        if m.name ~= here and mon and mon.active_workspace and mon.active_workspace.id ~= m.offset + n then
            local target = hl.get_workspace(m.offset + n)
            if target then mon:set_workspace(target) end  -- switch that monitor without moving focus
        end
    end
    syncing = false
end)

-- Show desktop (Super+D, like Windows/KDE): both monitors jump to an empty workspace
-- (10 on the main monitor, 20 on the laptop); press again to come back to the desktop you were on.
-- Hyprland has no real minimize, so windows stay where they are, just out of view.
for _, m in ipairs(MONITORS) do
    hl.workspace_rule({ workspace = tostring(m.offset + 10), monitor = m.name })
end

local shown_from = nil
hl.bind("SUPER + D", function()
    local ws = hl.get_active_workspace()
    local on_empty = ws and ws.id and ws.id % 10 == 0
    if on_empty and shown_from then
        go_to_desktop(shown_from)
        shown_from = nil
    else
        shown_from = current_desktop()
        go_to_desktop(10)
    end
end, { description = "Рабочие столы|Показать рабочий стол (повтор — вернуться)" })

-- Super+Up: maximize the active window (bar stays) and send the other windows of this desktop
-- to the same desktop on the other monitor (workspace N <-> 10+N). Press again on the same
-- window: restore its size and bring those windows back.
local function addr_of(w)
    local a = w.address
    if not a:match("^0x") then a = "0x" .. a end
    return "address:" .. a
end

local focus_state = nil  -- { addr, ws, moved = { addr, ... } }

local function focus_mode()
    local w = hl.get_active_window()
    if not w or not w.workspace or not w.workspace.id then return end
    local addr = addr_of(w)

    if focus_state and focus_state.addr == addr then
        if w.fullscreen and w.fullscreen ~= 0 then
            hl.dispatch(hl.dsp.window.fullscreen({ mode = 1 }))
        end
        local alive = {}
        for _, o in ipairs(hl.get_windows()) do alive[addr_of(o)] = true end
        for _, a in ipairs(focus_state.moved) do
            if alive[a] then
                hl.dispatch(hl.dsp.window.move({ workspace = focus_state.ws, follow = false, window = a }))
            end
        end
        focus_state = nil
        return
    end

    local ws = w.workspace.id
    local target = nil
    if ws >= 1 and ws <= 10 then target = ws + 10 elseif ws >= 11 and ws <= 20 then target = ws - 10 end

    local moved = {}
    if target then
        for _, o in ipairs(hl.get_windows()) do
            local a = addr_of(o)
            if a ~= addr and o.mapped and not o.pinned and o.workspace and o.workspace.id == ws then
                hl.dispatch(hl.dsp.window.move({ workspace = target, follow = false, window = a }))
                table.insert(moved, a)
            end
        end
    end
    if not w.fullscreen or w.fullscreen == 0 then
        hl.dispatch(hl.dsp.window.fullscreen({ mode = 1 }))
    end
    focus_state = { addr = addr, ws = ws, moved = moved }
end

hl.bind("SUPER + Up", focus_mode, { description = "Окна|Развернуть, остальные на другой монитор (повтор вернёт)" })

-- Default desktops for some apps (soft): a NEW window of the app opens on desktop N of the monitor
-- you are on and that desktop is shown; afterwards the window can be moved anywhere.
-- Floating windows (dialogs, pop-ups, Bitwarden, Super+F1 cheatsheet) are left alone.
local APP_DESKTOPS = {
    ["com.anthropic.claude"]  = 1,
    ["vivaldi-stable"]        = 2,
    ["md.obsidian.obsidian"]  = 3,
    ["code"]                  = 4,
    ["code-oss"]              = 4,
    ["com.microsoft.vscode"]  = 4,
}

hl.on("window.open", function(w)
    if not w or w.floating then return end
    local n = APP_DESKTOPS[(w.class or ""):lower()]
    if not n then return end
    local mon = hl.get_active_monitor()
    local ws = offset_of(mon and mon.name or MONITORS[1].name) + n
    if w.workspace and w.workspace.id == ws then return end
    local a = w.address
    if not a:match("^0x") then a = "0x" .. a end
    hl.dispatch(hl.dsp.window.move({ workspace = ws, follow = false, window = "address:" .. a }))
    go_to_desktop(n)
    hl.dispatch(hl.dsp.focus({ window = "address:" .. a }))
end)
