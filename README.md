# 🛡️ Dockerized Pangolin Client (`pangolin-client-docker`)

A fully containerized Pangolin VPN client with an automated DNS resolver fix and persistent authentication. Supports both **Docker** and **Podman**.

## ❓ Why this project?

This Dockerized version of the Pangolin client was created to solve network routing conflicts that prevent access to private resources.

A specific issue arises when running the Pangolin client alongside other VPN services (like NordVPN) directly on the host machine. While both clients might seem to run, you will likely lose SSH connectivity from your host machine **to your Pangolin private resources**.

Common workarounds like **Split Tunneling** often fail in this scenario because of how modern VPN clients aggressively manage DNS settings, interface priorities (metrics), and global routing rules (e.g., kill-switches). These conflicts between virtual interfaces (like `utun`) make it nearly impossible to maintain stable access to private internal services while another VPN is active.

By isolating the Pangolin client inside a container, we move its network stack into a dedicated namespace. The host handles its own VPN, while the Pangolin container handles its own secure tunnel and DNS resolution in total isolation.

## ✨ Features

- **Automated DNS Routing**: A background watcher (`entrypoint.sh`) automatically detects the dynamic `100.x.x.x` Pangolin IP and forces `/etc/resolv.conf` to use it.
- **Persistent Login**: Uses Docker volumes to save your machine identity and authentication tokens.

- **Network Tools Included**: Comes pre-installed with `ping`, `curl`, `iproute2`, and `openssh-client` for immediate internal network testing.

## 🚀 Quick Start

### 1. Preparation (Podman Users Only)

If you are using Podman instead of Docker, ensure the user socket is active so the API can communicate:

```bash
systemctl --user enable --now podman.socket
export DOCKER_HOST=unix:///run/user/$(id -u)/podman/podman.sock
```

### 2. Build and Start the Container

Clone this repository and start the container in the background:

```bash
git clone https://github.com/YOUR_USERNAME/pangolin-client-docker.git
cd pangolin-client-docker

# For Docker:
docker compose up -d

# For Podman:
podman compose up -d
```

### 3. Access the Container

```bash
# For Docker:
docker exec -it pangolin-client bash

# For Podman:
podman exec -it pangolin-client bash
```

### 4. Authenticate (First time only)

Inside the container, log in to your Pangolin account. Thanks to the mounted volumes, this step is only required once.

```bash
pangolin login
```

### 5. Start the Tunnel

Start the Pangolin tunnel:

```bash
pangolin up
```

## 📂 Persistent Data

This container creates two local directories to store persistent data safely on your host:

- `pangolin-etc/`: Stores the platform fingerprint (`/etc/pangolin`).
- `pangolin-config/`: Stores your account session and tokens (`/root/.config/pangolin`).

_These directories are included in the `.gitignore` file to prevent accidental leaks of your credentials._

---

_This project was developed with the assistance of AI for architectural guidance and documentation refinement._
