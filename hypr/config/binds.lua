local mainMod = "SUPER"
local noctCall = "noctalia msg "
local launchPrefix = "" -- if you are not using UWSM, make this empty (e.g. "")

-- AZERTY fix: the number-row keys emit symbols (& é " ' ...) without Shift, so
-- binding to the digit characters fails. Bind by physical keycode instead.
-- Digit d -> evdev keycode: 1..9 => 10..18, 0 => 19
local function digitCode(d)
    return "code:" .. (d == 0 and 19 or (9 + d))
end

---------------------------
---- WINDOW MANAGEMENT ----
---------------------------

-- Window manipulation
hl.bind(mainMod .. " + Escape",      hl.dsp.exec_cmd("hyprctl kill"), { description = "Окна|Убить зависшее окно (клик по окну)" })
hl.bind(mainMod .. " + Q",           hl.dsp.window.close(), { description = "Окна|Закрыть окно" })
hl.bind(mainMod .. " + ALT + Space", hl.dsp.window.float({ action = "toggle" }), { description = "Окна|Плавающее ↔ в сетке" })
-- Super+D is "show desktop" (desktops.lua); maximize stays on Super+PageUp (kde.lua)
-- hl.bind(mainMod .. " + D",           hl.dsp.window.fullscreen({ mode = 1 }), { description = "Окна|Развернуть (бар остаётся)" })
hl.bind(mainMod .. " + F",           hl.dsp.window.fullscreen(), { description = "Окна|Полный экран" })
hl.bind(mainMod .. " + J",           hl.dsp.layout("togglesplit"), { description = "Окна|Сменить направление деления" })

-- Change focus
hl.bind(mainMod .. " + Left",  hl.dsp.focus({ direction = "left" }), { description = "Окна|Фокус влево" })
hl.bind(mainMod .. " + Right", hl.dsp.focus({ direction = "right" }), { description = "Окна|Фокус вправо" })
-- Super+Up is "focus mode" (desktops.lua)
-- hl.bind(mainMod .. " + Up",    hl.dsp.focus({ direction = "up" }), { description = "Окна|Фокус вверх" })
hl.bind(mainMod .. " + Down",  hl.dsp.focus({ direction = "down" }), { description = "Окна|Фокус вниз" })
hl.bind("ALT + Tab",           hl.dsp.window.cycle_next(), { description = "Окна|Следующее окно" })
hl.bind(mainMod .. " + Tab",   hl.dsp.exec_cmd(noctCall .. "window-switcher"), { description = "Noctalia|Переключатель окон" })

-- Move active window around workspaces & monitors
hl.bind(mainMod .. " + SHIFT + Up",                   hl.dsp.window.move({ direction = "u" }), { description = "Окна|Сдвинуть окно вверх" })
hl.bind(mainMod .. " + SHIFT + Right",                hl.dsp.window.move({ direction = "r" }), { description = "Окна|Сдвинуть окно вправо" })
hl.bind(mainMod .. " + SHIFT + Left",                 hl.dsp.window.move({ direction = "l" }), { description = "Окна|Сдвинуть окно влево" })
hl.bind(mainMod .. " + SHIFT + Down",                 hl.dsp.window.move({ direction = "d" }), { description = "Окна|Сдвинуть окно вниз" })
-- hl.bind(mainMod .. " + SHIFT + " .. digitCode(1),     hl.dsp.window.move({ monitor = MONITOR1 }), { description = "Мониторы|Окно на монитор 1" })  -- replaced by shared desktops (desktops.lua)
-- hl.bind(mainMod .. " + SHIFT + " .. digitCode(2),     hl.dsp.window.move({ monitor = MONITOR2 }), { description = "Мониторы|Окно на монитор 2" })  -- replaced by shared desktops (desktops.lua)
-- hl.bind(mainMod .. " + SHIFT + " .. digitCode(3),     hl.dsp.window.move({ monitor = MONITOR3 }), { description = "Мониторы|Окно на монитор 3" })  -- replaced by shared desktops (desktops.lua)
hl.bind(mainMod .. " + SHIFT + mouse_up",             hl.dsp.window.move({ monitor   = "-1" }), { description = "Мониторы|Окно на предыдущий монитор" })
hl.bind(mainMod .. " + SHIFT + mouse_down",           hl.dsp.window.move({ monitor   = "+1" }), { description = "Мониторы|Окно на следующий монитор" })
-- hl.bind(mainMod .. " + CONTROL + SHIFT + Right",      hl.dsp.window.move({ workspace = "m+1" }), { description = "Мониторы|Окно на след. стол этого монитора" })
-- hl.bind(mainMod .. " + CONTROL + SHIFT + Left",       hl.dsp.window.move({ workspace = "m-1" }), { description = "Мониторы|Окно на пред. стол этого монитора" })
-- hl.bind(mainMod .. " + CONTROL + SHIFT + mouse_up",   hl.dsp.window.move({ workspace = "m-1" }), { description = "Мониторы|Окно на пред. стол этого монитора" })
-- hl.bind(mainMod .. " + CONTROL + SHIFT + mouse_down", hl.dsp.window.move({ workspace = "m+1" }), { description = "Мониторы|Окно на след. стол этого монитора" })
-- for i = 1, NUM_WPM do
--     local key = i % 10
--     hl.bind(mainMod .. " + SHIFT + CONTROL + " .. digitCode(key), hl.dsp.window.move({ workspace = "m~" .. i }), { description = "Мониторы|Окно на стол N этого монитора" })
-- end
-- for i = 1, NUM_WPM do
--     local key = i % 10
--     hl.bind(mainMod .. " + SHIFT + ALT + " .. digitCode(key), hl.dsp.window.move({ workspace = "m~" .. i, follow = false }), { description = "Мониторы|Окно на стол N этого монитора (без перехода)" })
-- end

-- Move & Resize with mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { description = "Окна|Тащить окно мышью" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { description = "Окна|Менять размер мышью" })

-- Zoom
local function zoomfunction(value)
    local zoomvalue = hl.get_config("cursor:zoom_factor")
    if (zoomvalue + value) > 3.0 then
        hl.config({ cursor = { zoom_factor = 3.0 } })
    elseif (zoomvalue + value) < 1.0 then
        hl.config({ cursor = { zoom_factor = 1.0 } })
    else
        hl.config({ cursor = { zoom_factor = zoomvalue + value } })
    end
end
hl.bind(mainMod .. " + Minus", function() zoomfunction(-0.3) end, { repeating = true, description = "Утилиты|Лупа: уменьшить" })
hl.bind(mainMod .. " + Plus", function() zoomfunction(0.3) end, { repeating = true, description = "Утилиты|Лупа: увеличить" })

--# Zoom with keypad
hl.bind(mainMod .. " + code:82", function() zoomfunction(-0.3) end, { repeating = true, description = "Утилиты|Лупа: уменьшить" })
hl.bind(mainMod .. " + code:86", function() zoomfunction(0.3) end, { repeating = true, description = "Утилиты|Лупа: увеличить" })


------------------
---- LAUNCHER ----
------------------

-- Removed (duplicates or unused): terminal is Ctrl+Alt+T, btop is Ctrl+Esc (kde.lua)
-- hl.bind(mainMod .. " + Return",     hl.dsp.exec_cmd(launchPrefix .. TERMINAL), { description = "Приложения|Терминал" })
hl.bind(mainMod .. " + E",          hl.dsp.exec_cmd(launchPrefix .. FILE_MANAGER), { description = "Приложения|Файлы (Dolphin)" })
-- hl.bind(mainMod .. " + T",          hl.dsp.exec_cmd(launchPrefix .. EDITOR), { description = "Приложения|Текстовый редактор" })
-- hl.bind(mainMod .. " + C",          hl.dsp.exec_cmd(launchPrefix .. CALCULATOR), { description = "Приложения|Калькулятор" })
hl.bind("XF86Calculator",           hl.dsp.exec_cmd(launchPrefix .. CALCULATOR), { description = "Приложения|Калькулятор" })
-- Browser: Ctrl+Alt+I in apps.lua (launch or focus)
-- hl.bind(mainMod .. " + W",          hl.dsp.exec_cmd(launchPrefix .. BROWSER), { description = "Приложения|Браузер" })
-- hl.bind("CONTROL + SHIFT + Escape", hl.dsp.exec_cmd(launchPrefix .. TERMINAL .. " -e btop"), { description = "Приложения|Системный монитор (btop)" })
hl.bind(mainMod .. " + Z",          hl.dsp.exec_cmd(noctCall .. "settings-toggle"), { description = "Noctalia|Настройки Noctalia" })
hl.bind(mainMod .. " + X",          hl.dsp.exec_cmd(noctCall .. "panel-toggle control-center"), { description = "Noctalia|Центр управления" })
-- Super+Space switches keyboard layout (xkb grp:win_space_toggle in inputs.lua); launcher is on Super tap / Alt+Space (kde.lua)
-- hl.bind(mainMod .. " + Space",      hl.dsp.exec_cmd(noctCall .. "panel-toggle launcher"))
hl.bind(mainMod .. " + period",     hl.dsp.exec_cmd(noctCall .. "panel-toggle launcher /emo"), { description = "Noctalia|Эмодзи" })
hl.bind(mainMod .. " + L",          hl.dsp.exec_cmd(noctCall .. "session lock"), { description = "Noctalia|Заблокировать экран" })
hl.bind(mainMod .. " + ALT + C",    hl.dsp.exec_cmd(noctCall .. "panel-toggle session"), { description = "Noctalia|Меню выключения" })

---------------------------
---- HARDWARE CONTROLS ----
---------------------------

-- Audio
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(noctCall .. "volume-up"), { locked = true, repeating = true, description = "Медиа|Громкость +" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(noctCall .. "volume-down"), { locked = true, repeating = true, description = "Медиа|Громкость −" })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(noctCall .. "volume-mute"), { locked = true, description = "Медиа|Звук вкл/выкл" })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd(noctCall .. "mic-mute"), { locked = true, description = "Медиа|Микрофон вкл/выкл" })

-- Media
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd(noctCall .. "media toggle"), { locked = true, description = "Медиа|Play/Pause" })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd(noctCall .. "media toggle"), { locked = true, description = "Медиа|Play/Pause" })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd(noctCall .. "media next"), { locked = true, description = "Медиа|Следующий трек" })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd(noctCall .. "media previous"), { locked = true, description = "Медиа|Предыдущий трек" })

-- Brightness
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(noctCall .. "brightness-up"), { locked = true, repeating = true, description = "Медиа|Яркость +" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(noctCall .. "brightness-down"), { locked = true, repeating = true, description = "Медиа|Яркость −" })

-------------------
---- UTILITIES ----
-------------------

-- Screen Capture
hl.bind(mainMod .. " + P",     hl.dsp.exec_cmd("hyprpicker -a -n"), { description = "Утилиты|Пипетка цвета" })
hl.bind("Print",               hl.dsp.exec_cmd(noctCall .. "screenshot-region"), { description = "Утилиты|Скриншот области" })
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd(noctCall .. "screenshot-fullscreen"), { description = "Утилиты|Скриншот экрана" })

-- Theming and Wallpaper
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(noctCall .. "panel-toggle wallpaper"), { description = "Noctalia|Обои" })

-- Clipboard
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(noctCall .. "panel-toggle clipboard"), { description = "Noctalia|Буфер обмена" })

-- Notifications
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(noctCall .. "panel-toggle control-center notifications"), { description = "Noctalia|Уведомления" })

-------------------------------
---- WORKSPACES & MONITORS ----
-------------------------------

-- Focus on monitors
-- hl.bind(mainMod .. " + " .. digitCode(1), hl.dsp.focus({ monitor = MONITOR1 }), { description = "Мониторы|Фокус на монитор 1" })  -- replaced by shared desktops (desktops.lua)
-- hl.bind(mainMod .. " + " .. digitCode(2), hl.dsp.focus({ monitor = MONITOR2 }), { description = "Мониторы|Фокус на монитор 2" })  -- replaced by shared desktops (desktops.lua)
-- hl.bind(mainMod .. " + " .. digitCode(3), hl.dsp.focus({ monitor = MONITOR3 }), { description = "Мониторы|Фокус на монитор 3" })  -- replaced by shared desktops (desktops.lua)

-- Focus on workspace number
-- Absolute
-- for i = 1, NUM_WPM do
--     local key = i % 10
--     hl.bind(mainMod .. " + ALT + " .. digitCode(key), hl.dsp.focus({ workspace = i }), { description = "Мониторы|Стол N этого монитора" })
-- end
-- Relative
-- for i = 1, NUM_WPM do
--     local key = i % 10
--     hl.bind(mainMod .. " + CONTROL + " .. digitCode(key), hl.dsp.focus({ workspace = "m~" .. i }), { description = "Мониторы|Стол N этого монитора" })
-- end

-- Move to adjacent workspaces and next empty on a given monitor
-- hl.bind(mainMod .. " + CONTROL + Right",       hl.dsp.focus({ workspace = "m+1" }))
-- hl.bind(mainMod .. " + CONTROL + Left",        hl.dsp.focus({ workspace = "m-1" }))
-- hl.bind(mainMod .. " + CONTROL + Down",        hl.dsp.focus({ workspace = "emptym" }), { description = "Мониторы|Пустой стол на этом мониторе" })

-- Scroll through existing workspaces & monitors
-- hl.bind(mainMod .. " + mouse_down",           hl.dsp.focus({ workspace = "m-1" }), { description = "Мониторы|Пред. стол этого монитора" })
-- hl.bind(mainMod .. " + mouse_up",             hl.dsp.focus({ workspace = "m+1" }), { description = "Мониторы|След. стол этого монитора" })
-- hl.bind(mainMod .. " + CONTROL + mouse_up",   hl.dsp.focus({ workspace = "m-1" }), { description = "Мониторы|Пред. стол этого монитора" })
-- hl.bind(mainMod .. " + CONTROL + mouse_down", hl.dsp.focus({ workspace = "m+1" }), { description = "Мониторы|След. стол этого монитора" })

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special" }), { description = "Рабочие столы|Убрать окно в «карман»" })
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special(), { description = "Рабочие столы|Показать «карман» (scratchpad)" })
