FROM kasmweb/core-ubuntu-jammy:1.19.0

USER root

ENV HOME=/home/kasm-default-profile
ENV STARTUPDIR=/dockerstartup
WORKDIR $HOME

# Install utilities and runtime libraries for OpenDejenol (.NET / SDL3 / AppImage)
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        wget \
        curl \
        jq \
        ca-certificates \
        libgtk-3-0 \
        libasound2 \
        libpulse0 \
        libgl1 \
        libx11-6 \
        libxcursor1 \
        libxrandr2 \
        libxi6 \
        libxinerama1 \
        libxss1 \
        libicu70 \
        libfontconfig1 && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Download and extract OpenDejenol.Game.AppImage (no FUSE required at runtime)
RUN mkdir -p /opt/opendejenol && \
    API="https://api.github.$(echo com)/repos/uncanardnoir/open-dejenol/releases/latest" && \
    APPIMAGE_URL=$(curl -s "$API" | jq -r '.assets[] | select(.name == "OpenDejenol.Game.AppImage") | .browser_download_url') && \
    echo "Downloading: $APPIMAGE_URL" && \
    test -n "$APPIMAGE_URL" && \
    wget -O /tmp/OpenDejenol.Game.AppImage "$APPIMAGE_URL" && \
    chmod +x /tmp/OpenDejenol.Game.AppImage && \
    cd /opt/opendejenol && \
    /tmp/OpenDejenol.Game.AppImage --appimage-extract && \
    rm -f /tmp/OpenDejenol.Game.AppImage && \
    chmod -R +x /opt/opendejenol/squashfs-root

# Create launch script pointing to the extracted AppRun entrypoint
RUN printf '#!/bin/bash\nexec /opt/opendejenol/squashfs-root/AppRun "$@"\n' > /opt/opendejenol/launch.sh && \
    chmod +x /opt/opendejenol/launch.sh

# Desktop shortcut (still using $HOME = /home/kasm-default-profile so Kasm copies it on first launch)
RUN mkdir -p $HOME/Desktop && \
    printf '[Desktop Entry]\nVersion=1.0\nType=Application\nName=OpenDejenol\nComment=Play OpenDejenol\nExec=/opt/opendejenol/launch.sh\nIcon=applications-games\nTerminal=false\nCategories=Game;\n' > $HOME/Desktop/OpenDejenol.desktop && \
    chmod +x $HOME/Desktop/OpenDejenol.desktop

RUN chown -R 1000:0 $HOME /opt/opendejenol && \
    chmod -R g+rw $HOME /opt/opendejenol

# Switch HOME back to the persistent profile mount point
ENV HOME /home/kasm-user
WORKDIR $HOME
USER 1000
