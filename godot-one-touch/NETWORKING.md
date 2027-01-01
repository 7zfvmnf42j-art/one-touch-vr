# One Touch VR networking providers

This project currently has a custom Supabase Auth + Realtime room implementation in `main.gd`.
The two relay services below are being tracked as alternative providers; they are **not active in the game yet**.

## Provider choices

### GD-Sync — first Quest test candidate
- Official Godot 4 plugin with managed global relay network and lobby support.
- Free tier: 4 players per lobby, 5 GB monthly transfer, 25 MB cloud storage.
- The official getting-started guide describes GD-Sync as peer-to-peer: gameplay runs on clients / a host client, not on a dedicated authoritative game server.
- This makes it suitable for an early 4-player prototype, but not sufficient by itself for cheat-resistant competitive matches.
- Requires a GD-Sync account and per-game public/private API keys. Do not commit keys to Git. The plugin stores them in `res://addons/GD-Sync/keys.cfg`, which it adds to `.gitignore`.

Official links:
- https://www.gd-sync.com/
- https://www.gd-sync.com/plans
- https://www.gd-sync.com/docs/getting-started
- https://godotengine.org/asset-library/asset/2347

### Ezcha Relay — second provider / platform compatibility check
- Official Godot 4 plugin supports Godot's high-level multiplayer API and hosted relay lobbies.
- Published relay regions include Switzerland (EU), Quebec (CA), and Colorado (US).
- Requires an Ezcha developer application and a game listing / game ID before relay use.
- Important Quest caveat: the plugin repository currently says public mobile support is still forthcoming. Quest runs Android, so do not enable Ezcha for the Quest build until its Android/mobile support is confirmed and tested.

Official links:
- https://ezcha.net/developer
- https://ezcha.net/news/2-28-26-introducing-ezcha-relay
- https://github.com/ezcha-network/godot-plugin
- https://godotengine.org/asset-library/asset/4528

## Integration rules

1. Only one provider should own a match session at a time. Do not start GD-Sync and Ezcha in the same lobby; they are separate networking stacks and their players cannot share one room.
2. Keep the current Supabase room code intact until a replacement provider is integrated and tested.
3. Add provider-specific adapters behind a single One Touch room interface (connect, create room, join room, leave room, send player state, send ball event).
4. Do not put provider API keys, private keys, session tokens, or player secrets in source control.
5. Before shipping to Quest, test Android export, reconnects, lobby join/leave, latency, remote boot poses, and shared-ball consistency on real headsets.
6. For competitive football, move ball simulation and scoring to an authoritative server before treating results as ranked.

## Current status

- Supabase Auth / Realtime: existing code path, not revalidated in this change.
- GD-Sync: researched; plugin and credentials not installed/configured.
- Ezcha Relay: researched; plugin and developer approval/game ID not installed/configured; Quest mobile compatibility needs confirmation.
- No live relay match has been tested or built for Quest yet.
