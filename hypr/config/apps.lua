-- Launch-or-focus app hotkeys (ported from the old sxhkd config):
-- if the app already has a window, jump to it (switching desktop/monitor), otherwise start it.

local function launch_or_focus(classes, cmd)
    return function()
        for _, w in ipairs(hl.get_windows()) do
            local c = (w.class or ""):lower()
            for _, want in ipairs(classes) do
                if c == want then
                    local addr = w.address
                    if not addr:match("^0x") then addr = "0x" .. addr end
                    hl.dispatch(hl.dsp.focus({ window = "address:" .. addr }))
                    return
                end
            end
        end
        hl.dispatch(hl.dsp.exec_cmd(cmd))
    end
end

hl.bind("CONTROL + ALT + P", launch_or_focus({ "code", "code-oss", "com.microsoft.vscode" }, "code"),
    { description = "Приложения|VS Code (открыть или перейти)" })
hl.bind("CONTROL + ALT + I", launch_or_focus({ "vivaldi-stable", "vivaldi" }, "vivaldi"),
    { description = "Приложения|Vivaldi (открыть или перейти)" })
hl.bind("CONTROL + ALT + O", launch_or_focus({ "md.obsidian.obsidian", "obsidian" }, "obsidian"),
    { description = "Приложения|Obsidian (открыть или перейти)" })
hl.bind("CONTROL + ALT + U", launch_or_focus({ "org.telegram.desktop", "telegramdesktop", "telegram-desktop" }, "telegram-desktop"),
    { description = "Приложения|Telegram (открыть или перейти)" })
hl.bind("CONTROL + ALT + C", launch_or_focus({ "com.anthropic.claude" }, "claude-desktop"),
    { description = "Приложения|Claude (открыть или перейти)" })

-- Quake-style drop-down kitty on the focused monitor (kitten quick-access-terminal, config in kitty/quick-access-terminal.conf)
hl.bind("SUPER + Return", hl.dsp.exec_cmd("~/.config/hypr/scripts/kitty-dropdown"),
    { description = "Приложения|Выпадающий терминал (quake)" })
