# Вид окна образа для dmgbuild, пути — от корня проекта
app = 'stage/Герои III.app'
format = 'ULFO'
filesystem = 'HFS+'
files = [app, ('usb/README.txt', 'README.txt')]
symlinks = {'Applications': '/Applications'}
icon = 'stage/Герои III.app/Contents/Resources/vcmi.icns'
background = 'dmg/background.png'
window_rect = ((200, 160), (660, 420))
default_view = 'icon-view'
show_status_bar = show_tab_view = show_toolbar = show_pathbar = show_sidebar = False
icon_size = 112
text_size = 13
icon_locations = {'Герои III.app': (170, 200), 'Applications': (490, 200), 'README.txt': (330, 335)}
