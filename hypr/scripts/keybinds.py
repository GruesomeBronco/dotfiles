#!/usr/bin/env python3
"""Keybind cheatsheet: reads the live binds from Hyprland and shows them in the Noctalia launcher.
Text comes from each bind's `description = "Section|Text"` in the config, so it follows your edits."""
import json, subprocess

MODS = [(64, "Super"), (4, "Ctrl"), (8, "Alt"), (1, "Shift")]
KEYS = {"mouse:272": "ЛКМ", "mouse:273": "ПКМ", "mouse_up": "Колесо↑", "mouse_down": "Колесо↓",
        "Return": "Enter", "Escape": "Esc", "Page_Up": "PgUp", "Page_Down": "PgDn", "period": ".",
        "Left": "←", "Right": "→", "Up": "↑", "Down": "↓", "SUPER_L": "(тап)", "Minus": "−", "Plus": "+",
        "code:82": "Num−", "code:86": "Num+", "Print": "PrtSc"}
ORDER = ["Окна", "Рабочие столы", "Мониторы", "Приложения", "Noctalia", "Утилиты", "Медиа"]

def key_name(b):
    k = b["key"] or "code:%d" % b["keycode"]
    if k.startswith("code:") and 10 <= int(k[5:]) <= 19:
        k = str((int(k[5:]) - 9) % 10)
    k = KEYS.get(k, k)
    if k.startswith("XF86"):
        k = k[4:]
    mods = [n for m, n in MODS if b["modmask"] & m]
    if k == "(тап)":
        return "Super (тап)"
    return "+".join(mods + [k])

binds = json.loads(subprocess.run(["hyprctl", "binds", "-j"], capture_output=True, text=True).stdout)
groups = {}
for b in binds:
    desc = b.get("description") or b["dispatcher"]
    sec, _, text = desc.partition("|") if "|" in desc else ("Другое", "", desc)
    groups.setdefault((sec, text), []).append(key_name(b))

def collapse(keys):
    # Ctrl+F1, Ctrl+F2 ... -> Ctrl+F1…F4 ; Super+Alt+1..3 -> Super+Alt+1…3
    if len(keys) > 2:
        import re
        m = [re.match(r"^(.*?)(F?)(\d+)$", k) for k in keys]
        if all(m) and len({(x.group(1), x.group(2)) for x in m}) == 1:
            nums = sorted(int(x.group(3)) for x in m)
            return ["%s%s%d…%s%d" % (m[0].group(1), m[0].group(2), nums[0], m[0].group(2), nums[-1])]
    return keys

lines = []
secs = sorted({s for s, _ in groups}, key=lambda s: ORDER.index(s) if s in ORDER else 99)
for s in secs:
    for (sec, text), keys in groups.items():
        if sec != s:
            continue
        lines.append("%s   —   %s   ·  %s" % (" / ".join(collapse(keys)), text, s))

subprocess.run(["noctalia", "dmenu", "-p", "Шорткаты (поиск)"], input="\n".join(lines), text=True)
