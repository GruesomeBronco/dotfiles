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

local function go_to_desktop(n)
    local active = hl.get_active_monitor()
    local active_name = active and active.name or MONITORS[1].name
    -- other monitors first, the active one last, so focus stays where it was
    for _, m in ipairs(MONITORS) do
        if m.name ~= active_name and hl.get_monitor(m.name) then
            hl.dispatch(hl.dsp.focus({ workspace = m.offset + n }))
        end
    end
    hl.dispatch(hl.dsp.focus({ workspace = offset_of(active_name) + n }))
end

local function move_window_to_desktop(n)
    local active = hl.get_active_monitor()
    local off = offset_of(active and active.name or MONITORS[1].name)
    hl.dispatch(hl.dsp.window.move({ workspace = off + n }))
end

local function step(delta)
    local n = (current_desktop() - 1 + delta) % DESKTOPS + 1
    go_to_desktop(n)
end

-- Drop the preset's per-monitor workspace binds that clash with these
for _, k in ipairs({ "SUPER + CONTROL + Right", "SUPER + CONTROL + Left" }) do hl.unbind(k) end

for n = 1, DESKTOPS do
    hl.bind("CONTROL + F" .. n,          function() go_to_desktop(n) end, { description = "Рабочие столы|Перейти на стол 1–4" }) -- KDE: Ctrl+F1..F4
    hl.bind("SUPER + CONTROL + F" .. n,  function() move_window_to_desktop(n) end, { description = "Рабочие столы|Перенести окно на стол 1–4" }) -- move window to desktop
end
-- Super+1..4 / Super+Shift+1..4 (code:10..13 = digit row, works on any layout)
for n = 1, DESKTOPS do
    hl.bind("SUPER + code:" .. (9 + n),         function() go_to_desktop(n) end, { description = "Рабочие столы|Перейти на стол 1–4" })
    hl.bind("SUPER + SHIFT + code:" .. (9 + n), function() move_window_to_desktop(n) end, { description = "Рабочие столы|Перенести окно на стол 1–4" })
end

-- Ctrl+Alt+Left/Right: previous/next desktop (Super+Ctrl+arrows left unbound)
hl.bind("CONTROL + ALT + Right", function() step(1) end, { description = "Рабочие столы|Следующий стол" })
hl.bind("CONTROL + ALT + Left",  function() step(-1) end, { description = "Рабочие столы|Предыдущий стол" })
