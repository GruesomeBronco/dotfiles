#!/usr/bin/env python3
"""Keybind cheatsheet (Super+F1).

Reads the live binds from Hyprland and shows them grouped by section.
Text comes from each bind's `description = "Section|Text"` in the config, so it follows your edits.

Default: an HTML page in a Vivaldi app window (sections as cards, live search, Esc closes).
Pressing Super+F1 again while it is open closes it.
`keybinds.py --dmenu` keeps the old Noctalia launcher list.
"""
import html, json, os, re, subprocess, sys

TITLE = "Шорткаты Hyprland"
MODS = [(64, "Super"), (4, "Ctrl"), (8, "Alt"), (1, "Shift")]
KEYS = {"mouse:272": "ЛКМ", "mouse:273": "ПКМ", "mouse_up": "Колесо↑", "mouse_down": "Колесо↓",
        "Return": "Enter", "Escape": "Esc", "Page_Up": "PgUp", "Page_Down": "PgDn", "period": ".",
        "Left": "←", "Right": "→", "Up": "↑", "Down": "↓", "SUPER_L": "(тап)", "Minus": "−", "Plus": "+",
        "code:82": "Num−", "code:86": "Num+", "Print": "PrtSc", "Delete": "Del"}
XF86 = {"AudioRaiseVolume": "Громк+", "AudioLowerVolume": "Громк−", "AudioMute": "Mute",
        "AudioMicMute": "Mic Mute", "AudioPlay": "Play", "AudioPause": "Pause", "AudioNext": "Next",
        "AudioPrev": "Prev", "MonBrightnessUp": "Ярк+", "MonBrightnessDown": "Ярк−", "Calculator": "Calc"}
ORDER = ["Окна", "Рабочие столы", "Мониторы", "Приложения", "Noctalia", "Утилиты", "Медиа"]
ICONS = {"Окна": "▢", "Рабочие столы": "◫", "Мониторы": "▭", "Приложения": "◆",
         "Noctalia": "◐", "Утилиты": "✦", "Медиа": "♪"}


def hypr(*args):
    return subprocess.run(["hyprctl", *args], capture_output=True, text=True).stdout


def key_parts(b):
    k = b["key"] or "code:%d" % b["keycode"]
    if k.startswith("code:") and 10 <= int(k[5:]) <= 19:
        k = str((int(k[5:]) - 9) % 10)
    k = KEYS.get(k, k)
    if k.startswith("XF86"):
        k = XF86.get(k[4:], k[4:])
    if k == "(тап)":
        return ["Super (тап)"]
    return [n for m, n in MODS if b["modmask"] & m] + [k]


def collapse(combos):
    """Ctrl+F1, Ctrl+F2, ... Super+1, Super+2, ... -> Ctrl+F1…F4, Super+1…4 (grouped by modifiers)"""
    out, groups = [], {}
    for c in combos:
        m = re.match(r"^(F?)(\d+)$", c[-1])
        key = (tuple(c[:-1]), m.group(1)) if m else None
        if key is None:
            out.append(c)
        else:
            groups.setdefault(key, []).append(int(m.group(2)))
    for (head, p), nums in groups.items():
        if len(nums) > 2:
            nums.sort()
            out.append(list(head) + ["%s%d…%s%d" % (p, nums[0], p, nums[-1])])
        else:
            out += [list(head) + ["%s%d" % (p, n)] for n in nums]
    return out


def load():
    groups = {}
    for b in json.loads(hypr("binds", "-j")):
        desc = b.get("description") or b["dispatcher"]
        sec, _, text = desc.partition("|") if "|" in desc else ("Другое", "", desc)
        groups.setdefault(sec, {}).setdefault(text, []).append(key_parts(b))
    secs = sorted(groups, key=lambda s: ORDER.index(s) if s in ORDER else 99)
    return [(s, [(t, collapse(c)) for t, c in groups[s].items()]) for s in secs]


def dmenu(data):
    lines = ["%s   —   %s   ·  %s" % (" / ".join("+".join(c) for c in combos), text, s)
             for s, rows in data for text, combos in rows]
    subprocess.run(["noctalia", "dmenu", "-p", "Шорткаты (поиск)"], input="\n".join(lines), text=True)


CSS = """
:root{--bg:#0b0e14;--card:#161413;--line:#2a2522;--text:#ece6da;--muted:#9a9187;
      --copper:#cc8041;--pink:#d3869b;--gold:#e6b450}
*{box-sizing:border-box}
html,body{margin:0;background:var(--bg);color:var(--text);
  font:14px/1.4 "Inter","Noto Sans",system-ui,sans-serif}
header{position:sticky;top:0;z-index:2;display:flex;gap:16px;align-items:center;
  padding:14px 20px;background:var(--bg);border-bottom:1px solid var(--line)}
h1{margin:0;font-size:16px;font-weight:600;color:var(--copper);white-space:nowrap}
#q{flex:1;max-width:420px;padding:7px 12px;border-radius:8px;border:1px solid var(--line);
  background:var(--card);color:var(--text);font:inherit;outline:none}
#q:focus{border-color:var(--copper)}
.hint{color:var(--muted);font-size:12px;margin-left:auto;white-space:nowrap}
main{columns:3 340px;column-gap:16px;padding:16px 20px 24px}
section{break-inside:avoid;margin:0 0 16px;background:var(--card);border:1px solid var(--line);
  border-radius:12px;padding:10px 14px 8px}
h2{margin:2px 0 8px;font-size:13px;letter-spacing:.06em;text-transform:uppercase;color:var(--pink)}
h2 .i{color:var(--copper);margin-right:6px}
h2 .n{color:var(--muted);font-weight:400;margin-left:6px}
.row{display:flex;justify-content:space-between;gap:12px;padding:5px 0;border-top:1px solid #1f1b19}
.row:first-of-type{border-top:0}
.k{display:flex;flex-wrap:wrap;justify-content:flex-end;gap:4px;flex-shrink:0;max-width:55%}
.combo{display:inline-flex;gap:3px;align-items:center}
.or{color:var(--muted);font-size:11px;margin:0 2px}
kbd{font:12px/1 "JetBrains Mono","Fira Code",monospace;padding:4px 6px;border-radius:5px;
  background:#1f1a17;border:1px solid #3a2a1c;border-bottom-color:var(--copper);color:var(--gold)}
.plus{color:var(--muted);font-size:11px}
.hide{display:none}
"""

JS = """
const q=document.getElementById('q');
q.focus();
q.addEventListener('input',()=>{
  const v=q.value.trim().toLowerCase();
  document.querySelectorAll('section').forEach(s=>{
    let any=false;
    s.querySelectorAll('.row').forEach(r=>{
      const hit=!v||r.dataset.s.includes(v)||s.dataset.s.includes(v);
      r.classList.toggle('hide',!hit); any=any||hit;
    });
    s.classList.toggle('hide',!any);
  });
});
document.addEventListener('keydown',e=>{
  if(e.key==='Escape'){ if(q.value){q.value='';q.dispatchEvent(new Event('input'));} else window.close(); }
});
"""


def page(data):
    e = html.escape
    out = []
    for s, rows in data:
        items = []
        for text, combos in rows:
            keys = '<span class="or">или</span>'.join(
                '<span class="combo">%s</span>' % '<span class="plus">+</span>'.join("<kbd>%s</kbd>" % e(p) for p in c)
                for c in combos)
            search = (text + " " + " ".join("+".join(c) for c in combos)).lower()
            items.append('<div class="row" data-s="%s"><span>%s</span><span class="k">%s</span></div>'
                         % (e(search), e(text), keys))
        out.append('<section data-s="%s"><h2><span class="i">%s</span>%s<span class="n">%d</span></h2>%s</section>'
                   % (e(s.lower()), ICONS.get(s, "•"), e(s), len(rows), "".join(items)))
    return ("<!doctype html><html lang=ru><head><meta charset=utf-8><title>%s</title><style>%s</style></head>"
            "<body><header><h1>⌨ Шорткаты</h1><input id=q placeholder='Поиск: окно, стол, Super+…'>"
            "<span class=hint>Esc — закрыть</span></header><main>%s</main><script>%s</script></body></html>"
            % (TITLE, CSS, "".join(out), JS))


def open_window():
    """Address of an already open cheatsheet window, if any."""
    for c in json.loads(hypr("clients", "-j") or "[]"):
        if c.get("title") == TITLE:
            return c["address"]
    return None


def main():
    data = load()
    if "--dmenu" in sys.argv:
        return dmenu(data)
    addr = open_window()
    if addr:  # toggle: second press closes it
        hypr("dispatch", 'hl.dsp.window.close({ window = "address:%s" })' % addr)
        return
    path = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "hypr-keybinds.html")
    with open(path, "w") as f:
        f.write(page(data))
    subprocess.Popen(["vivaldi", "--app=file://" + path], start_new_session=True,
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


if __name__ == "__main__":
    main()
