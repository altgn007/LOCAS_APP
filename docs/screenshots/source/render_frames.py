"""Renders splash.html?t=... frames with headless Edge, 4 at a time."""
import subprocess, sys, os
from concurrent.futures import ThreadPoolExecutor

EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
here = os.path.dirname(os.path.abspath(__file__))
fps, duration, scale = int(sys.argv[1]), float(sys.argv[2]), sys.argv[3]
out = os.path.join(here, "frames")
os.makedirs(out, exist_ok=True)
url = "file:///" + os.path.join(here, "splash.html").replace("\\", "/")

def render(i):
    t = i / fps
    subprocess.run([
        EDGE, "--headless=new", "--disable-gpu", "--hide-scrollbars",
        f"--force-device-scale-factor={scale}", "--window-size=393,852",
        "--virtual-time-budget=3000",
        f"--user-data-dir={os.path.join(here, f'edge-profile-{i % 4}')}",
        f"--screenshot={os.path.join(out, f'f{i:04d}.png')}",
        f"{url}?t={t:.4f}",
    ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True)

n = int(fps * duration)
with ThreadPoolExecutor(4) as pool:
    list(pool.map(render, range(n)))
print(f"{n} frames")
