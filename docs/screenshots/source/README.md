# Screenshot mockups

The images one folder up are **not simulator captures**. They were rendered
without a Mac: `screens.html` redraws each SwiftUI screen (same layout, sizes
and colours as the Swift code) at iPhone 15 size and fills it with live demo
data from the backend. Replace them with real simulator screenshots once the app
has been built in Xcode.

To regenerate (backend running with `SEED_DEMO=true`):

```bash
node fetch-data.mjs ../../../../LOCAS_APP-Backend/.env data.json
echo "window.DATA = $(cat data.json);" > data.js

# one PNG per screen: signin, map, venue, home, search, profile
msedge --headless=new --hide-scrollbars --force-device-scale-factor=3 \
  --window-size=393,852 --virtual-time-budget=10000 \
  --screenshot=map.png "file:///<absolute path>/screens.html?screen=map"
```

`splash.png` is an animated PNG of the launch sequence (`SplashScreenView` →
`launchView` → `ContentView`). `splash.html?t=<seconds>` draws one moment of it;
`render_frames.py` captures 12 frames per second and `make_apng.py` joins them
(Python standard library only):

```bash
python render_frames.py 12 9 1.5     # fps, seconds, scale -> frames/
python make_apng.py frames 12 ../splash.png
```

`data.json` and `data.js` are not committed. Map tiles
© [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors.
