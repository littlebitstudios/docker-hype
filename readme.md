# Hype for Docker

This repository packages [Hype](https://github.com/omacom/hype), Omarchy's Markdown presentation app with a visual slide editor, into a container using LinuxServer.io's Selkies base image. Hype runs in the container and is served to a browser, so no local X server is needed.

This repository is replicated on:
- GitWorkshop: https://gitworkshop.dev/littlebitstudios.com/docker-hype
- GitHub: https://github.com/littlebitstudios/docker-hype

**This repository is managed by ngit. The only reason the .agents and .claude folders exist is to contain the ngit skill in case coding agents come across this repository.** If you want to contribute, you can send your PR or issue to GitHub anyway; I will sync any changes with ngit so they appear on GitWorkshop.

## Run with SealSkin

This container is built on the Selkies base image, including compatiblility with SealSkin (https://sealskin.app), a multi-session manager that runs Selkies containers.

At https://github.com/littlebitstudios/sealskin-apps is a SealSkin app registry containing all Selkies apps packaged by LittleBit Studios.

## Build

```sh
docker build -t localhost/hype .
# or podman, works on x86 and ARM
```

The build needs network access. The Dockerfile:

- adds Omarchy's Arch package repository from `root/etc/pacman.conf` (`https://pkgs.omarchy.org/edge/$arch`);
- imports and locally signs Omarchy's package-signing key, `40DFB630FF42BCFFB047046CF0134EE680CAC571`, before installing `hype`;
- sets `OMARCHY_PATH=/usr/share/omarchy` and installs the built-in Omarchy slide palettes under `/usr/share/omarchy/themes/`.

The signing key comes from Omarchy's official install script and `keys.openpgp.org`. Signature checking stays enabled; the image does not install with `SigLevel = Never`.

## Run

```sh
# you can also use podman, or a named volume instead of a bind
# change the first part of the -p statement if running multiple LSIO-style containers
docker run -d \
  --name hype \
  --hostname hype \
  -p 3001:3001 \
  -e PUID=1000 -e PGID=1000 -e TZ=Etc/UTC \
  -v ./config:/config \
  ghcr.io/littlebitstudios/docker-hype:main
```

The `:main` tag tracks the `main` branch. The image is rebuilt automatically by a automatically running GitHub Action that checks Hype's releases.
To run a locally built image instead, substitute `localhost/hype`.

Open <http://localhost:3001>. Hype is launched automatically. If you close it, right-click the blank space to find the menu where you can reopen Hype or open a terminal.

Hype's Open/Save dialogs use the bundled XDG desktop portal and render as a GTK chooser inside the Selkies desktop. The launcher creates a session D-Bus for Hype and the portal when the desktop has not supplied one, so no extra environment variables are needed. Files you want Hype to open should be placed in `/config` (or uploaded there with the Selkies sidebar's file transfer).

`PUID`/`PGID` set the owner of the files in `/config` (the default is `911`). Keep `/config` as a named volume or bind mount so presentations and Hype's recovery data survive container recreation. Write talks into `/config`, for example `/config/talks/my-talk.md`.

For GPU-accelerated rendering on a Linux host with a DRM device, add `--device /dev/dri:/dev/dri`. It is optional.

## Using the CLI

Everything Hype can do in the GUI can also be driven from the command line inside the running container:

```sh
# can also use podman
docker exec hype hype themes
docker exec hype hype new /config/talks/demo.md --title "Demo" --theme gruvbox
docker exec hype hype check /config/talks/demo.md
docker exec hype hype slides /config/talks/demo.md
docker exec hype hype render /config/talks/demo.md -o /config/talks/slides/
docker exec hype hype export /config/talks/demo.md /config/talks/demo.pdf
docker exec hype hype help format
```

`hype help format` documents the whole presentation format: front matter, slide separators, media options, and theme color overrides. `hype skill install` installs a short agent skill into `~/.agents/skills/hype/` inside the container.

## Themes

Hype discovers slide themes by looking for `$OMARCHY_PATH/themes/<name>/colors.toml`, plus user themes under `~/omarchy/themes/` and `~/.config/omarchy/themes/`. Since a container has no Omarchy desktop installation, this image ships the 24 built-in palettes from Omarchy directly:

```text
anduril-bluechip   catppuccin         catppuccin-latte   ethereal
everforest         flexoki-light      gruvbox            hackerman
jade-horse         kanagawa           last-horizon       lumon
lupine             matte-black        miasma             nord
retro-82           ristretto          rose-pine          solitude
starship           tokyo-night        vantablack         white
```

`hype themes` lists them, and `hype new --theme <name>` selects one. Each new presentation gets that theme's `color_*` values written into its front matter, so the colors travel with the Markdown file.

To add a theme without rebuilding, create a directory under `/config/omarchy/themes/` containing a `colors.toml` file (or use `/config/.config/omarchy/themes/`), then restart Hype. See [Omarchy's theming docs](https://github.com/omacom/omarchy/blob/quattro/docs/theming.md) for the palette keys.

The container does not run the full Omarchy desktop, so Hype's *own interface* uses its built-in fallback palette rather than following a live desktop theme switch. Slide themes (the ones that matter for presentations) work normally.

## Credits and licensing

- The Dockerfile and the scaffolding under `root/defaults/` are based on LinuxServer.io's [Selkies developer guide](https://docs.linuxserver.io/selkies/developer-guide/building-images/). Because of that, this repository is licensed under the GNU GPL 3.0, following the convention of [linuxserver/docker-baseimage-selkies](https://github.com/linuxserver/docker-baseimage-selkies). See `LICENSE`.
- Hype is MIT-licensed and is installed from its official Omarchy package repository.
- The bundled theme palettes are copied from [omacom/omarchy](https://github.com/omacom/omarchy) at commit `894b1b34b3ac2a8bd2890de6c3c8c4d635d16e83` and remain under its MIT license. The required notice is in `THIRD_PARTY_LICENSES.md`.