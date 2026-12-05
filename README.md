# On Air for AWTRIX NG

A neon "ON AIR" sign for the Ulanzi TC002 clock (52×16 pixels) running the [AWTRIX NG](https://blueforcer.github.io/awtrix-ng/tc002/) firmware.

![The On Air sign switching on, then pulsing](img/default.gif)

The words "ON" and "AIR" sit inside a rounded neon border with a bright inner ring and a soft glow. When the app appears, the sign switches on with a short neon flicker. Every color can be changed, and the words and the border each have their own color animation.

| Running gradient, Rainbow "ON" | Rainbow border | Static gradient, "AIR" fading |
|---|---|---|
| ![](img/running-gradient.gif) | ![](img/rainbow-border.gif) | ![](img/static-gradient.gif) |

## Settings

On the device's web interface, open the **Apps** tab and click the gear icon next to the app.

| Setting | Choices | Default |
|---|---|---|
| ON / AIR animation | Static, Pulse, Fade, Rainbow | Static |
| ON / AIR color | any | white / red |
| ON / AIR second color (for Fade) | any | blue / magenta |
| Border animation | Static, Pulse, StaticGradient, RunningGradient, Rainbow | Pulse |
| Core color (inner ring) | any | pale cyan |
| Glow color (outer ring) | any | blue |
| Gradient colors 1–3 | any | pale cyan, blue, violet |
| Background color | any | black |
| Animation speed | 1–100 | 50 |
| Switch-on effect | on / off | on |

In the gradient and Rainbow border animations, the glow shows the inner ring's color, dimmed.

## Install

**From the AWTRIX Hub** (easiest): open [On Air on the AWTRIX Hub](https://awtrix.de/script/mEjuKmonp9Mj) and install it on your clock from there.

**From this repo**, with the upload script (needs `bash`, `curl` and `python3`):

```sh
cp .env.example .env     # then set AWTRIX_HOST to your clock's hostname or IP
./upload.sh
```

The script installs [onair.be](onair.be) as the app `OnAir` and prints any error the clock reports. Run it again after each change; your settings on the clock are kept.

**By hand**: paste the contents of [onair.be](onair.be) into the script editor of the AWTRIX NG web interface and save.

## Repository

| Path | What it is |
|---|---|
| [onair.be](onair.be) | The script (Berry). |
| [upload.sh](upload.sh) | Installs the script on a clock over its HTTP API. |
| [.env.example](.env.example) | Template for `.env`, which holds your clock's address and is not committed. |
| [GLOSSARY.md](GLOSSARY.md) | Names of the sign's parts and animations, as used in the code and settings. |
| [CHANGELOG.md](CHANGELOG.md) | Changes per version. |
| [doc/releasing.md](doc/releasing.md) | How to release a new version. |
| [doc/publishing.md](doc/publishing.md) | What to enter in the AWTRIX Hub "Share a script" form. |
| [img/](img/) | Screenshots and GIFs, made from the clock's screen data. |

The script only runs on 52×16 displays; it does not fit the 32×8 TC001.

## License

[MIT](LICENSE)
