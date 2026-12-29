# Frutiger Aero Aqua Vista

![Gentle Shell Desktop](https://img.shields.io/badge/Gentle_Shell-Desktop-007fa8) [![Download ZIP](https://img.shields.io/badge/Download-ZIP-007fa8)](https://github.com/DNO8/frutiger-aero-aqua-vista/archive/refs/heads/main.zip)

An animated Frutiger Aero theme for Gentle Shell with glass bubbles, butterflies and clownfish drifting across a sunlit lake.

![Bubbles and butterflies above a lake with clownfish and a rainbow in four frames](preview.png)

> [!NOTE]
> This theme uses GPU shaders for **Gentle Shell Desktop**. It is not a terminal color scheme for Pi.

## Install on Windows

1. [Download the ZIP](https://github.com/DNO8/frutiger-aero-aqua-vista/archive/refs/heads/main.zip) and extract it.
2. Press **Win + R**, paste `%APPDATA%\gentle-shell-gpui\themes` and press **Enter**.
3. Copy these three files from the extracted folder into the themes folder:
   - `frutiger-aero-aqua-vista.json`
   - `frutiger-aero-aqua-vista.wgsl`
   - `frutiger-aero-aqua-vista-glass.wgsl`

> [!IMPORTANT]
> Keep the JSON and both shaders in the same folder. The JSON references each shader by filename, so don't rename the files.

## Activate the theme

Open **Configuration → Theme → Animated backgrounds** and select **Frutiger Aero Aqua Vista**.

> [!TIP]
> Start with **Smooth** under **Scene motion**. Try **Fluid** for smoother motion on the water or **Calm** for fewer updates.

> [!WARNING]
> The seven-layer scene triggered a high GPU usage warning in the local preview (10.2 ms per frame). Try Calm if the app feels less responsive.

## Prefer a darker scene?

Try [Matrix Null Sector](https://github.com/DNO8/matrix-null-sector) for green digital rain over a neon skyline.
