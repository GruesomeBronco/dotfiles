# Hyprland + Noctalia — что ещё сделать

## Тема и цвета
- [ ] Палитра медь `#cc8041` + розовый `#d3869b` вместо синевы
- [ ] Обои: положить в `~/Pictures/Wallpapers`, указать папку в Noctalia (`[wallpaper] directory`)
- [ ] Схема генерации палитры: попробовать **M3 Content** вместо M3 Tonal Spot
      (Super+Z → Appearance → Wallpaper Generation Scheme)
- [ ] Включить шаблон Noctalia `hyprland`, чтобы рамки окон тоже брали цвета из обоев
      (сейчас бирюзовые из `hypr/config/colors.lua`)
- [ ] Подобрать темы в той же гамме для приложений, которые Noctalia не красит:
      VS Code, Vivaldi, Telegram, Obsidian

Сейчас Noctalia перекрашивает: себя, kitty, GTK 3/4, Qt/KDE, btop, alacritty.

## Шорткаты
- [ ] Перелопатить бинды (шпаргалка: Super+F1; файлы: `hypr/config/binds.lua`, `kde.lua`, `desktops.lua`, `apps.lua`)
- [ ] Super+1…4 → общие рабочие столы, Super+Shift+1…4 → перенести окно туда
- [ ] Почистить секцию «Мониторы» в `binds.lua`: Super+1/2/3 (фокус на монитор, имена пустые),
      Super+Alt/Ctrl+1…3 и Super+Shift+(Ctrl/Alt)+1…3 (столы одного монитора)
- [ ] Свободны: Super+T, Super+C, Super+W, Super+`
- [ ] Новым биндам добавлять `{ description = "Секция|Что делает" }`, чтобы были в шпаргалке

## Прочее
- [ ] Мышь: подобрать `sensitivity` в `hypr/config/inputs.lua` (быстрее/медленнее, чем в KDE)
- [ ] Проверить сон/пробуждение с NVIDIA как основной картой (`~/.zprofile`, `AQ_DRM_DEVICES`)
- [ ] Проверить, что без внешнего монитора ноут не греется (рисует AMD)
- [ ] Удалить бэкапы, когда всё устаканится:
      `~/.config/hypr.bak-*`, `~/.dotfiles-backup-*`
