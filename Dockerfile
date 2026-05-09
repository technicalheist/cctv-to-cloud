FROM ubuntu:24.04

# Install a minimal shell and common utilities used in typical scripts.
# Install ffmpeg so `record_rtsp.sh` can invoke it, and inotify-tools for
# `upload_and_cleanup.sh`.
RUN apt-get update \
	&& apt-get install -y --no-install-recommends \
	   bash ca-certificates curl ffmpeg inotify-tools gnupg wget apt-transport-https \
	&& rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Download and install mega-cmd package for Ubuntu 24.04 (non-interactive)
RUN set -eux; \
	wget -qO /tmp/megacmd.deb https://mega.nz/linux/repo/xUbuntu_24.04/amd64/megacmd-xUbuntu_24.04_amd64.deb; \
	apt-get update; \
	apt-get install -y --no-install-recommends /tmp/megacmd.deb; \
	rm -f /tmp/megacmd.deb; \
	rm -rf /var/lib/apt/lists/*

# Copy repository into image. At runtime we mount the host workspace so this
# copy is only useful for image builds that don't mount a volume.
COPY . /app

# Ensure scripts in /app are executable (best-effort; host mounts can override).
RUN chmod +x /app/*.sh || true

# Default to a long-running sleep so containers stay up and Compose overrides
# the command per-service to run the desired script.
CMD ["sleep", "infinity"]
