"""Drive only the test window on a dedicated, disposable Xorg dummy display."""
import ctypes as c
import os
from pathlib import Path
import subprocess
import sys

game, output = map(Path, sys.argv[1:])
output.mkdir(parents=True, exist_ok=True)
assert os.environ.get("DISPLAY", "").startswith(":")
x = c.CDLL("libX11.so.6")
xt = c.CDLL("libXtst.so.6")
x.XOpenDisplay.restype = c.c_void_p
display = c.c_void_p(x.XOpenDisplay(None))
assert display.value
script = Path(__file__).resolve().with_name("rendered.gd")
args = ["godot", "--path", str(game.resolve()), "--display-driver", "x11",
        "--resolution", "640x360", "--audio-driver", "Dummy", "--disable-vsync",
        "--rendering-method", "mobile", "--rendering-driver", "vulkan",
        "--script", str(script), "--", str(output.resolve())]
clicks = 0
finished = False
with subprocess.Popen(args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True) as proc:
    for line in proc.stdout:
        print(line, end="", flush=True)
        if line.startswith("CLICK "):
            _, px, py = line.split()
            xt.XTestFakeMotionEvent(display, 0, int(px), int(py), 0)
            for down in (1, 0):
                xt.XTestFakeButtonEvent(display, 1, down, 10)
            x.XFlush(display)
            clicks += 1
        if line.startswith("G5A_RENDERED presses=30 releases=30 "):
            finished = True
        if "ERROR:" in line or "WARNING:" in line:
            proc.terminate()
            finished = False
            break
    status = proc.wait(timeout=10)
x.XCloseDisplay(display)
if not finished or clicks != 30:
    sys.exit("incomplete rendered run")
sys.exit(status)
