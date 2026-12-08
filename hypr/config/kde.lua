-- KDE-style shortcuts on top of the CachyOS preset (preset binds stay as they are)

local noct = "noctalia msg "

-- Windows
hl.bind("ALT + F4",              hl.dsp.window.close(), { description = "Окна|Закрыть окно" })
hl.bind("SUPER + Page_Up",       hl.dsp.window.fullscreen({ mode = 1 }), { description = "Окна|Развернуть (бар остаётся)" }) -- maximize
hl.bind("ALT + F3",              hl.dsp.window.float({ action = "toggle" }), { description = "Окна|Плавающее ↔ в сетке" })

-- Apps
hl.bind("CONTROL + ALT + T",     hl.dsp.exec_cmd(TERMINAL), { description = "Приложения|Терминал" })
hl.bind("CONTROL + Escape",      hl.dsp.exec_cmd(TERMINAL .. " -e btop"), { description = "Приложения|Системный монитор (btop)" }) -- system monitor

-- Launcher: tap Super alone (like the KDE menu), Alt+Space / Alt+F2 (like KRunner)
hl.bind("SUPER + SUPER_L",       hl.dsp.exec_cmd(noct .. "panel-toggle launcher"), { release = true, description = "Noctalia|Лаунчер (тап Super)" })
hl.bind("ALT + Space",           hl.dsp.exec_cmd(noct .. "panel-toggle launcher"), { description = "Noctalia|Лаунчер" })
hl.bind("ALT + F2",              hl.dsp.exec_cmd(noct .. "panel-toggle launcher"), { description = "Noctalia|Лаунчер" })

-- Session menu (logout / reboot / shutdown)
hl.bind("CONTROL + ALT + Delete", hl.dsp.exec_cmd(noct .. "panel-toggle session"), { description = "Noctalia|Меню выключения" })

-- Workspaces: see desktops.lua (shared desktops on both monitors)

-- Keybind cheatsheet (live, searchable)
hl.bind("SUPER + F1", hl.dsp.exec_cmd("~/.config/hypr/scripts/keybinds.py"), { description = "Утилиты|Шпаргалка по шорткатам" })
