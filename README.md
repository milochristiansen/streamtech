# RSN Stream

The stream-only companion to [RSN](https://rsnotifier.com). This repository owns
the Twitch bot and the browser assets used by the stream overlay and monitor.

## Layout

| Path | Purpose |
|---|---|
| `Bot/` | Go service: Twitch IRC, EventSub, AI chat, and SSE notifications |
| `Site/stream/` | Overlay, monitor, TTS model/assets, and sound effects |
| `build-bot.sh` | Builds the `twitch-bot` container image |

The deployment contract deliberately keeps the original paths:

- build context: `Bot/`
- static source: `Site/stream/`

## Deployment boundary

This repository does **not** own nginx, TLS, DNS, or the old-domain server
configuration. Those live in the NewVPS deployment project. The old domain must
continue to expose:

- `https://httpscolonslashslashwww.com/stream/` from `Site/stream/`
- `https://httpscolonslashslashwww.com/twitch/webhook` to `twitch-bot:80`
- `https://httpscolonslashslashwww.com/twitch/sse` to `twitch-bot:80`

The EventSub callback is intentionally hardcoded in `Bot/main.go`:

```text
https://httpscolonslashslashwww.com/twitch/webhook
```

The bot listens on `:80` inside its container. The deployment project maps that
to the paths above.

## Secrets

These files are gitignored and must never be committed:

- `Bot/keys.go` — Twitch client/secret, EventSub secret, Cloudflare and DeepSeek keys
- `Bot/token-bot.json`
- `Bot/token-master.json`

`Bot/keys.go` is compiled into the binary, so it must be present in the Docker
build context. `Bot/keys.go.example` shows the expected shape. Token files are
mounted at runtime by the deployment project.

## Build and test

```sh
./build-bot.sh          # produces the twitch-bot image
cd Bot && go test ./...
```

The Dockerfile uses Go 1.26 and Alpine 3.22. It is safe to build with
`CGO_ENABLED=0`; the bot has no cgo dependency.
