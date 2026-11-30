FROM ghcr.io/linuxserver/baseimage-selkies:arch

ENV TITLE="Hype"
ENV PIXELFLUX_WAYLAND=true
# Hype discovers its slide palettes from $OMARCHY_PATH/themes/*/colors.toml.
ENV OMARCHY_PATH=/usr/share/omarchy

COPY /root /

# Hype uses the XDG desktop portal for its Open/Save dialogs. The GTK backend
# renders a chooser inside the Selkies desktop.
# The hype package comes from the Omarchy repo, whose signing key is not part of
# archlinux-keyring in the base image. Import and trust it before syncing.
RUN pacman-key --recv-keys 40DFB630FF42BCFFB047046CF0134EE680CAC571 --keyserver keys.openpgp.org && \
    pacman-key --lsign-key 40DFB630FF42BCFFB047046CF0134EE680CAC571 && \
    pacman -Sy --noconfirm && \
    pacman -S --noconfirm hype xdg-desktop-portal xdg-desktop-portal-gtk inter-font ttf-jetbrains-mono && \
    (gtk-update-icon-cache -f -t /usr/share/icons/hicolor || true) && \
    pacman -Scc --noconfirm && \
    rm -rf /var/tmp/* /tmp/* /var/cache/pacman/pkg/*

EXPOSE 3001
VOLUME /config