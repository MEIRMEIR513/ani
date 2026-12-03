# Remote Browser — Observable Build

A fresh, instrumented Remote Browser build based on the existing V3 implementation, with structured diagnostics for every transport and browser lifecycle stage.

## Goals
- Keep the existing browser capabilities: Chrome/CDP, fixed 1280×800 viewport, tabs, input, WebSocket fallback, WebRTC video/audio.
- Emit structured JSON logs to stdout and rotating files.
- Correlate requests, WebSocket sessions, CDP commands/events, tabs, frames, WebRTC peers and audio packets.
- Expose `/health` and `/diagnostics` so HTTP success is not mistaken for a working media stream.
- Use Dev Tunnels for public HTTPS/WSS access. Anonymous mode is opt-in and intended only for temporary testing.

## Quick start (Linux / Cloud Shell)
1. Install Node.js, Chrome dependencies, FFmpeg and PulseAudio (see `scripts/setup-libs.sh`).
2. Copy `.env.example` to `.env` and review every setting.
3. Run `npm install`.
4. Run `chmod +x start.sh tunnel.sh scripts/setup-libs.sh && ./start.sh`.
5. In another terminal run `./tunnel.sh` to publish port 8079. For anonymous testing, use `ANON=1 ./tunnel.sh` only temporarily.

## Dev Tunnel access
For temporary anonymous testing, create/host the tunnel with anonymous access explicitly enabled. The tunnel must forward TCP port 8079; the browser client then uses HTTPS/WSS automatically. WebRTC media is separate from the HTTPS/WSS tunnel and requires working ICE connectivity. Configure TURN credentials in environment variables; never commit them.

## Diagnostics
- `GET /health`: process and dependency readiness.
- `GET /diagnostics`: live tab, frame, WebSocket, WebRTC, audio and CDP counters.
- `GET /frame`: latest JPEG with sequence header (legacy-compatible).
- Logs: `logs/remote-browser-YYYY-MM-DD.jsonl` plus stdout.

Each log record includes timestamp, level, component, event, process id and contextual IDs where available. Never log passwords, tokens, TURN credentials, cookies, page contents or clipboard contents.

## Security
The default is token authentication enabled. Set a strong `TOKEN` and keep `REQUIRE_TOKEN=1`. Anonymous tunnel access exposes the browser to anyone with the URL; only use it briefly for testing and do not sign in to sensitive accounts while it is enabled. Restrict tunnel access again after testing.

## Status
This is the new clean-room deployment branch. The first commit establishes configuration and observability conventions; end-to-end media validation must be performed on the target host before calling it production-ready.
