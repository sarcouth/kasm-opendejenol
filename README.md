# OpenDejenol for Kasm Workspaces

A custom [Kasm Workspaces](https://kasmweb.com) image that runs [OpenDejenol](https://github.com/uncanardnoir/open-dejenol) in a browser-based desktop session with persistent game data.

## Quick Start

1. **Clone this repository** on your Kasm host:
   ```bash
   git clone https://github.com/sarcouth/kasm-opendejenol.git
   cd kasm-opendejenol
   ```

2. **Build the Docker image:**
   ```bash
   docker build -t local/open-dejenol:1.19.0 .
   ```

3. **Create the Workspace in Kasm:**
   * Go to **Admin -> Workspaces -> Add Workspace**.
   * **Workspace Type:** `Container`
   * **Friendly Name:** `OpenDejenol`
   * **Docker Image:** `local/open-dejenol:1.19.0`
   * **Docker Registry:** *(Leave blank)*
   * **Persistent Profile Path:** `/mnt/kasm_profiles/{username}/{image_id}`

## First-Time Setup
Launch the workspace, open **OpenDejenol** from the desktop shortcut, and provide your game install files when prompted. Because `/home/kasm-user` is mapped to your Kasm Persistent Profile, your imported files and saves will persist across sessions.

## Updating when open-dejenol doesnt
Sometimes open-dejenol will not prompt to update its version automatically on load.
To manually update, on your kasm instance run the following command in a terminal:
```bash
docker build --no-cache -t local/open-dejenol:1.19.0 .
...
