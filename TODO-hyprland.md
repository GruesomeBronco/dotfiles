# Hyprland + Noctalia — что ещё сделать

## Тема и цвета
- [x] Палитра медь `#cc8041` + розовый `#d3869b`: своя палитра Ember Graphite (`noctalia/palettes/EmberGraphite.json`)
- [x] Шаблон Noctalia `hyprland` включён, рамки окон в цветах палитры
- [ ] Обои для тёмной темы: оставить только 2 (выбор за мной), остальные кандидаты удалить
- [ ] **Светлую тему переделать кардинально** (позже). Сейчас в EmberGraphite.json светлый вариант
      черновой: кремовый фон `#f4efe6`, медь `#a8612a`; бар при `theme-mode-set light` остался тёмным
- [ ] Потом: смена светлая/тёмная по времени (таймер systemd + `noctalia msg theme-mode-set`)
      и обои по папкам через `[wallpaper] directory_light` / `directory_dark`
- [ ] yazi: синие акценты (иконки папок `#03a9f4`, вкладки, режим, рамки) перевести в медь/розовый (`yazi/theme.toml`)
- [ ] Подобрать темы в той же гамме для приложений, которые Noctalia не красит:
      VS Code, Vivaldi, Telegram, Obsidian

Сейчас Noctalia перекрашивает: себя, kitty, GTK 3/4, Qt/KDE, btop, alacritty.

## Шорткаты
- [ ] Перелопатить бинды (шпаргалка: Super+F1; файлы: `hypr/config/binds.lua`, `kde.lua`, `desktops.lua`, `apps.lua`)
- [x] Super+1…4 → общие рабочие столы, Super+Shift+1…4 → перенести окно туда; Ctrl+Alt+←/→ листать столы
- [x] Почистить секцию «Мониторы» в `binds.lua`: Super+1/2/3 (фокус на монитор, имена пустые),
      Super+Alt/Ctrl+1…3 и Super+Shift+(Ctrl/Alt)+1…3 (столы одного монитора)
- [x] Свободны Super+T, Super+C, Super+W, Super+`: решено ничего не вешать
- [ ] Новым биндам добавлять `{ description = "Секция|Что делает" }`, чтобы были в шпаргалке

## Прочее
- [x] Мышь: ощущение «тормозов» было из-за рендера через AMD; после переключения на NVIDIA (`AQ_DRM_DEVICES`) ушло. `sensitivity = 0`, `adaptive`
- [ ] Проверить сон/пробуждение с NVIDIA как основной картой (`~/.zprofile`, `AQ_DRM_DEVICES`)
- [ ] Проверить, что без внешнего монитора ноут не греется (рисует AMD)
- [ ] Удалить бэкапы, когда всё устаканится:
      `~/.config/hypr.bak-*`, `~/.dotfiles-backup-*`
