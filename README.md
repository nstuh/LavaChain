## What's Changed in LavaChain

This fork reworks the Timechain Plasma wallpaper into a calm, organic lava lamp simulation:

- **Bottom-Lit Convection & Dual Wax Pools (`lava.frag`)**: Replaced circular drift with authentic vertical convection. Wax heats and glows brightly near the bottom base, rises to flatten and cool against a dimmer top cap, and slowly drips back down. Includes a center-pinch fix (`edgeMask`) and tighter smooth-union radii (`k`) so blobs stay distinct until they graze past each other.
- **Bottom-Coil Spawning (`zwerf.js`)**: Newly activated blobs (such as when opening an app) spawn inside the heated bottom reservoir and rise naturally into view instead of popping in mid-air. Blob-to-blob repulsion is tuned to keep clear spacing (`1.25×`) with capped force so neighbors gently part instead of scattering.
- **Chill, Non-Intrusive Motion (`Scene.qml`)**: Disabled random timed events (`gebeurtenis`), periodic 28–45s mass resizes (`maatTot`), and velocity resets on mode switches (`ketting` guard) so motion remains continuous and unhurried.
- **Ultrawide Support (`lava.frag`)**: Dynamically scales ambient convection blobs across the full viewport width, supporting both **1920×1080 (16:9)** and **2560×1080 (21:9)** monitors without stretching or empty sidebars.


<img width="2538" height="1080" alt="image" src="https://github.com/user-attachments/assets/78d937bd-d49d-4ec8-83a7-aff9247c831b" />


### Recompiling the Shader
If you modify `lava.frag`, recompile and reload with:

```sh
qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 \
    -o package/contents/shaders/lava.qsb \
    package/contents/shaders/lava.frag
kpackagetool6 -t Plasma/Wallpaper -u package
systemctl --user restart plasma-plasmashell



# Timechain

A living clock for the KDE Plasma 6 desktop. A chain of interlocking circles that shows what your computer is doing and rearranges itself when you start something.

![Timechain](docs/console.jpg)

## Install

```
git clone https://github.com/timtim2000-stack/Timechain
kpackagetool6 -t Plasma/Wallpaper -i Timechain/package
```

Then right-click the desktop, choose *Desktop and Wallpaper* and pick **Timechain** as the wallpaper type. If it isn't in the list yet, log out and in once.

To update, run `git pull` in the folder and use `-u` instead of `-i`. To remove it: `kpackagetool6 -t Plasma/Wallpaper -r timechain`

## What works right away

No scripts, no background service, no account.

- Processor (per core), graphics card, memory, network, disks and uptime, from Plasma's own sensors
- The programs that use the most processor time
- What you are doing now: the big circle follows your app, music, downloads or heavy work
- Steam games: name and artwork, the circles turn red and everything slows down
- Weather for the city of your time zone. Set your own city in the settings
- A new Webb or Hubble photo every day
- Ollama, if it runs on your computer

## Settings

Every screen has its own settings. With two screens, try the console on one and the **calm version** (clock, weather, music, open apps and a greeting) on the other. You can also change the colour, photo, brightness, city and units.

## Good to know

- Needs Plasma 6 with ksystemstats (`plasma-systemmonitor` on most distros). Only tested on Plasma 6.8 with an NVIDIA card so far.
- It pauses behind a maximised window or a fullscreen game.
- It goes online for three things, and each can be turned off: weather (open-meteo.com gets the city name and rough coordinates), the daily photo (ESA) and game artwork (Steam gets the number of the game).
- If your graphics card doesn't report to Plasma, that circle shows "no data".

## Changing it

The circles are in `contents/ui/Scene.qml`, the data comes from `Data.qml` and `Online.qml`. The shaders are in `contents/bron`; run `bouw.sh` there after a change. Most comments are in Dutch, sorry.

## Credits

Code: GPL-3.0-or-later. Made with help from Claude. Photos: NASA, ESA, CSA, STScI and the people named on screen, CC BY 4.0.

A fan project, inspired by the circles in Doctor Who. Not connected to the BBC.
