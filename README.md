
# CCTV Records

Lightweight utilities and Docker setup for recording RTSP streams, organizing recordings, and uploading/cleaning processed files.

## Quick overview

- Purpose: capture and manage CCTV / RTSP video recordings, move processed files into an archive (`progress/`), and support uploads and cleanup.
- Key files:
	- `docker-compose.yml` — Docker service(s) for running the recording/upload pipeline.
	- `Dockerfile` — image build used by the compose setup.
	- `record_rtsp.sh` — shell helper to record an RTSP stream (uses ffmpeg).
	- `upload_and_cleanup.sh` — uploads processed recordings and removes local copies after success.
	- `move_processed.sh` — moves recordings into `progress/` once processed.
	- `videos/` — default folder containing recorded files.
	- `progress/` — folder for processed/archived videos.

## Assumptions

1. This repo uses POSIX bash scripts and ffmpeg for recording. The scripts assume `bash` is available.
2. The `videos/` and `progress/` directories exist in the repo root (create them if missing).
3. `docker-compose` is used to run any containerized services; alternatively the scripts can be run on the host with required tools installed.

If any assumption is incorrect, tell me which one and I will update the README or scripts.

## Requirements / prerequisites

- Docker & docker-compose (if using containers)
- ffmpeg (if running `record_rtsp.sh` on host)
- bash (default shell)
- Network access to RTSP endpoints and any external upload target (S3, FTP, etc.)

## Quick start (Docker)

1. Build and start services:

```bash
docker-compose up -d --build
```

2. Check logs:

```bash
docker-compose logs -f
# or, for a single container:
docker logs -f <container-id-or-name>
```

3. Stop services:

```bash
docker-compose down
```

## Running the scripts (host)

Note: these are example usages. The scripts in this repo are simple wrappers — inspect them to confirm expected positional arguments and adapt as needed.

- Record an RTSP stream to `videos/` (example):

```bash
bash record_rtsp.sh "<rtsp-url>" "videos"    # script may accept other options; open the file to confirm
```

- Move processed files into `progress/`:

```bash
bash move_processed.sh
```

- Upload and cleanup (example — implement credentials/target inside the script or via env vars):

```bash
bash upload_and_cleanup.sh
```

## Folder layout

- videos/ — active recordings awaiting processing.
- progress/ — processed and archived recordings.
- scripts — shell scripts in repo root: `record_rtsp.sh`, `move_processed.sh`, `upload_and_cleanup.sh`.

## Suggested environment variables

You may want to configure these in your environment or in a `.env` file used by `docker-compose`:

- RTSP_URL — default RTSP stream address
- RECORD_DIR — directory where recordings are saved (default: `videos/`)
- UPLOAD_TARGET — endpoint or bucket name for uploads
- AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY — if using S3

## Troubleshooting

- "No recordings appear": check script output, ensure ffmpeg runs and has permissions to write into `videos/`.
- "Docker container exits immediately": inspect `docker-compose.yml` and container logs (`docker logs <id>`).
- "Upload fails": confirm network access and credentials; test upload manually using the provider's CLI or curl.

## Small maintenance notes

- Keep `videos/` and `progress/` on a disk with enough free space; recordings (MP4) can be large.
- Consider rotating or compressing old recordings to save space.
- Add unit/integration tests if you expand the shell scripts into Python/Node utilities.

## Next steps I can help with

- Document exact script arguments and environment variables by reading each script and adding usage blocks.
- Add a sample `.env` and an example `docker-compose.override.yml`.
- Add a small healthcheck container or a watchdog to restart failed recorders.

## License

MIT (or choose another license). If you want a specific license, tell me and I'll add it.

