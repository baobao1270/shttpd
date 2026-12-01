# shttpd

A pure shell HTTP server, written in a single Bash script, powered by `socat`.

## What it does
- **Static files (`GET`)** with configurable index file and `realpath` traversal protection
- **File uploads (`POST`)** protected by an auto-generated API key
- **CGI scripts** via `/cgi-bin/` (optional)
- **Concurrent requests** handled by `socat` forking a shell per connection

## Quick start

- Bash 4.0+
- socat
- GNU coreutils (`stat`, `realpath`, `mktemp`, `dd`, ...)

**For macOS users**: stock `stat` won't work. Either use Docker or run `brew install coreutils` and put it first in your `PATH`.

```sh
mkdir -p /tmp/shttpd-demo && cd /tmp/shttpd-demo
echo 'Hello, world!' > index.html
/path/to/shttpd
```

> [!NOTE]
> Don't run `shttpd` from the same directory where the script itself lives. Since `POST` can overwrite files in the working directory, serving the script's own folder would let someone overwrite `shttpd` itself. The script will refuse to start if it detects this.

The generated API key and listen address are printed to stderr at startup:

```
[warn] API Key: <random url-safe base64>
[warn] Server listen on http://0.0.0.0:3000
```

## Usage

### Read a file (`GET`)

```sh
curl http://localhost:3000/
curl http://localhost:3000/hello.txt
```

- Requesting a directory serves `$INDEX_FILE` inside it; missing paths
  return `404 Not Found`.
- All responses share a single `Content-Type` (`$CONTENT_TYPE`, default
  `text/html`).
- Path components are resolved with `realpath`; anything escaping the
  working directory returns `403 Forbidden`.

### Upload/overwrite a file (`POST`)

```sh
curl -X POST \
    -H "Authorization: APIKey <API_KEY>" \
    --data-binary @hello.txt \
    http://localhost:3000/hello.txt
```

- Requires the `Authorization: APIKey <key>` header and a `Content-Length`
  (an empty body returns `411 Length Required`).
- The request body is written to the requested path and the server responds
  with `201 Created`.
- Any other method returns `405 Method Not Allowed`.

### CGI Support

Set `ENABLE_CGI=true` and place executable scripts under `cgi-bin/`:

```sh
mkdir -p cgi-bin
cat > cgi-bin/hello <<'EOF'
#!/bin/sh
echo "Content-Type: text/plain"
echo
echo "Hello from CGI!"
EOF
chmod +x cgi-bin/hello

ENABLE_CGI=true /path/to/shttpd
```

```sh
curl "http://localhost:3000/cgi-bin/hello?name=world"
```

Only `GET` requests to executables under `/cgi-bin/` are dispatched, with standard CGI/1.1 env vars (`QUERY_STRING`, `REQUEST_METHOD`, `REMOTE_ADDR`, `HTTP_*`, etc.).

## Configuration

All configuration is done via environment variables:

| Variable       | Default            | Description                                                                                          |
| -------------- | ------------------ | ---------------------------------------------------------------------------------------------------- |
| `API_KEY`      | randomly generated | API key required by `POST`. If unset, a random URL-safe base64 string is generated and logged once.   |
| `LISTEN_PORT`  | `3000`             | Port to listen for incoming connections.                                                             |
| `CONTENT_TYPE` | `text/html`        | `Content-Type` sent with **all** responses.                                                          |
| `INDEX_FILE`   | `index.html`       | File served when a directory is requested.                                                           |
| `ENABLE_CGI`   | `false`            | Set to `true` to enable CGI support under `/cgi-bin/`.                                               |

## Docker

Multi-arch images (`amd64`, `arm64`, `386`) are available on Docker Hub (`josephcz/shttpd`) and ghcr.io.

```sh
docker run -d \
    --name shttpd \
    -p 3000:3000 \
    -v "$PWD/www:/www" \
    josephcz/shttpd
```

Or with the bundled compose file:

```sh
docker compose up -d
```

The container runs as UID `1000` (`shttpd`) and serves `/www`. Make sure your mounted folder is readable (and writable for `POST`) by UID 1000. Check `docker logs shttpd` to grab the generated API key.

## Caveats

- **Not for the open internet.** There's no TLS, no keep-alive, and no chunked transfer encoding. Put a reverse proxy in front of it if you ever expose it beyond your LAN.
- **One process per request.** Fine for personal use and demos, not built for real traffic.
- **Single `Content-Type`.** Every response gets the same `$CONTENT_TYPE` header unless handled by a CGI script.

## License

The program is licensed under the [MIT License](LICENSE).
