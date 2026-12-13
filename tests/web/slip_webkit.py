"""Run a self-contained HTML probe in a WebKitGTK offscreen window (X display)."""
from ctypes import CDLL, c_char_p, c_void_p
from pathlib import Path
import sys
import time

gtk = CDLL("libgtk-3.so.0")
web = CDLL("libwebkit2gtk-4.1.so.0")
gtk.gtk_offscreen_window_new.restype = c_void_p
web.webkit_web_view_new.restype = c_void_p
web.webkit_web_view_get_title.restype = c_char_p
gtk.gtk_init(None, None)
window = c_void_p(gtk.gtk_offscreen_window_new())
view = c_void_p(web.webkit_web_view_new())
gtk.gtk_container_add(window, view)
gtk.gtk_widget_show_all(window)
web.webkit_web_view_load_html(view, Path(sys.argv[1]).read_bytes(), None)
deadline = time.monotonic() + 20
while time.monotonic() < deadline:
    gtk.gtk_main_iteration_do(False)
    title = web.webkit_web_view_get_title(view)
    if title:
        print(title.decode())
        break
    time.sleep(0.002)
else:
    raise SystemExit("WebKit did not finish the clipboard probe")
gtk.gtk_widget_destroy(window)
