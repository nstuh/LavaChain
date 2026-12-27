printf '%s\n
# LavaChain

A living lava lamp clock for the KDE Plasma 6 desktop. Forked from [Timechain](https://github.com/timtim2000-stack/Timechain), this version replaces the mechanical interlocking circles with a calm, bottom-lit organic lava lamp simulation that still reacts to what your computer is doing.

<img width="2538" height="1080" alt="LavaChain Desktop Wallpaper" src="https://github.com/user-attachments/assets/78d937bd-d49d-4ec8-83a7-aff9247c831b" />

## Install

```sh
git clone https://github.com/nstuh/LavaChain.git
kpackagetool6 -t Plasma/Wallpaper -i LavaChain/package
```

Then right-click the desktop, choose **Desktop Folder Settings → Wallpaper**, and pick **LavaChain** as the wallpaper type. If it isn't in the list yet, restart Plasma (`systemctl --user restart plasma-plasmashell`) or log out and back in.

- **Update:** Run `git pull` inside the repo folder, then `kpackagetool6 -t Plasma/Wallpaper -u package`.
- **Remove:** Run `kpackagetool6 -t Plasma/Wallpaper -r lavachain`.

## What's Changed in LavaChain

- **Bottom-Lit Convection & Dual Wax Pools (`lava.frag`):** Replaced circular drift with vertical convection. Wax heats and glows near the bottom base, rises to flatten and cool against a dimmer top cap, and slowly drips back down. Includes a smooth-floored distance function and squared `edgeMask` wobble to eliminate the center dimple artifact.
- **Bottom-Coil Spawning (`zwerf.js`):** Newly activated blobs (e.g., when opening an app) spawn inside the heated bottom reservoir and rise naturally into view instead of popping in mid-air. Blob-to-blob repulsion is capped and tunable so neighbors gently part instead of scattering.
- **Chill, Non-Intrusive Motion (`Scene.qml`):** Disabled random timed events (`gebeurtenis`), periodic mass resizes (`maatTot`), and velocity resets on mode switches (`ketting` guard) so motion remains continuous and unhurried.
- **Live Physics & Color Controls (`config.qml`, `main.xml`):** Added live sliders for **Blobbiness** (`0.05–0.45`), **Drift speed** (`0.2–2.5`), and **Blob spacing** (`0.8–1.8`), plus a **Custom RGB** override with color pickers for **Wax**, **Water**, and a translucent **Glass tint** sleeve (with strength slider).
- **Ultrawide Support (`lava.frag`):** Dynamically scales ambient convection blobs across the full viewport width, supporting both **1920×1080 (16:9)** and **2560×1080 (21:9)** monitors without stretching or empty sidebars.

## What Works Right Away

No scripts, no background service, and no account required:

- Processor (per core), graphics card, memory, network, disks, and uptime via Plasma's built-in sensors
- Top processes by CPU usage
- Active state tracking: blobs follow your app, music, downloads, or heavy workloads
- Steam games: displays game name and artwork while shifting the mood
- Weather for your time zone's city (or a custom city in settings)
- Daily Webb or Hubble background photo option
- Local Ollama status when running

## Settings

Every screen has its own independent settings:

- **Layout Mode:** Choose between the **system console** or the **calm version** (clock, weather, music, open apps, and greeting).
- **Lava Lamp Physics:** Tune **Blobbiness**, **Drift speed**, and **Blob spacing** live.
- **Custom Colors:** Toggle **Custom RGB** to override theme colors for wax, water, and the glass tint overlay.
- **Media & Online Features:** Configure weather city/units, daily NASA/ESA photos (with dimming), Steam artwork, and Ollama detection.

## Good to Know

- Requires KDE Plasma 6 with `ksystemstats` (`plasma-systemmonitor` on most distros).
- Automatically pauses behind maximized windows or fullscreen games.
- Connects online only for optional features (each can be disabled): weather (`open-meteo.com`), daily photo (ESA), and game artwork (Steam).
- If your GPU doesn't report metrics to Plasma, that circle displays "no data".

## Modifying & Recompiling the Shader

- **UI & Physics:** `package/contents/ui/Scene.qml`, `package/contents/ui/zwerf.js`, `package/contents/ui/config.qml`
- **Data:** `package/contents/ui/Data.qml`, `package/contents/ui/Online.qml`
- **Fragment Shader:** `package/contents/shaders/lava.frag`

If you modify `lava.frag`, recompile `lava.qsb` and reload Plasma:

```sh
qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 \
    -o package/contents/shaders/lava.qsb \
    package/contents/shaders/lava.frag
kpackagetool6 -t Plasma/Wallpaper -u package
systemctl --user restart plasma-plasmashell
```

## Credits

- Original project: [Timechain](https://github.com/timtim2000-stack/Timechain) by Timur (GPL-3.0-or-later).
- Photos: NASA, ESA, CSA, STScI, and credited photographers (CC BY 4.0).
> ~/LavaChain/README.md

