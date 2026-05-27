# caltrain-wifi-autoconnect

Automatically accept Caltrain's onboard Wi-Fi terms-and-conditions captive portal
on Linux, so you never have to tick the box and click **Connect** again.

Caltrain's free onboard Wi-Fi drops and re-prompts you with its login page many
times over a single ride. This is a tiny, event-driven helper for
**NetworkManager**-based Linux (Ubuntu, Fedora, Debian, etc.) that submits the
"I accept the terms and conditions" form for you the moment you connect — no
browser, no clicking, no background polling.

## How it works

The portal's **Connect** button isn't magic — clicking it just POSTs a small
form to `https://caltrain.passengerwifi.com/en/authentication`:

| field    | value                                   |
| -------- | --------------------------------------- |
| `_token` | a CSRF token, regenerated on every page load and tied to a session cookie |
| `_ceid`  | `2046`                                  |
| `terms`  | `1` (the accepted checkbox)             |

So the helper:

1. Detects you're behind a captive portal (the standard
   `http://detectportal.firefox.com/success.txt` probe doesn't return `success`).
2. `GET`s the portal page with a cookie jar and scrapes a **fresh** `_token`/`_ceid`.
3. `POST`s the form back on the same cookie jar — exactly what your browser does.

It only ever submits if it confirms the intercepting page is actually Caltrain's,
so it's a no-op (and silent) on every other network.

Two pieces:

- **`caltrain-wifi`** — the worker (`/usr/local/bin/caltrain-wifi`). Run it with
  `--once` for a single attempt, or with no arguments to watch in a loop.
- **`90-caltrain-wifi`** — a NetworkManager dispatcher hook
  (`/etc/NetworkManager/dispatcher.d/`). NetworkManager runs it automatically on
  `up` / `connectivity-change` / `dhcp4-change` events for Wi-Fi interfaces, which
  fires the worker. No daemon, no timer — it sleeps until the network actually changes.

## Requirements

- Linux using **NetworkManager** (`nmcli` present)
- `bash`, `curl`, and GNU `grep` (the `-P` / Perl-regex flag) — all standard on
  mainstream desktop distros
- `sudo`/root to install (the files go in `/usr/local/bin` and `/etc`)

## Install

```sh
git clone https://github.com/bsiranosian/caltrain-wifi-autoconnect.git
cd caltrain-wifi-autoconnect
sudo sh install.sh
```

That's it. The next time you connect to Caltrain Wi-Fi it accepts the terms and
connects you automatically.

## Verify

On your first ride, watch the log:

```sh
sudo tail -f /var/log/caltrain-wifi.log
```

You'll see a `caltrain-wifi: connected` line each time it auto-accepts. (No output
while you already have working internet — that's expected.)

You can also test the worker by hand at any time:

```sh
caltrain-wifi --once    # no-op + exit 0 when you're already online
```

## Uninstall

```sh
sudo sh uninstall.sh
```

## Notes & limitations

- **Event-driven by design.** It fires on NetworkManager events. If, mid-ride, you
  stay associated to the access point but the portal *session* silently lapses (no
  fresh `up` event), it only re-triggers when NetworkManager next re-checks
  connectivity, which can lag. If that bugs you, run the worker as a loop instead
  (e.g. `caltrain-wifi` from a terminal, or a small systemd service) for a guaranteed
  check every `CALTRAIN_INTERVAL` seconds (default 15).
- **If Caltrain changes the portal page**, the log will say
  `portal is up but the token wasn't found`. The fix is usually a one-line tweak to
  the `grep -oP` field parsers in `caltrain-wifi`. PRs welcome.
- This only does what clicking the button does: accept the published terms and
  connect. It doesn't bypass anything, scrape data, or touch other networks.

## License

MIT — see [LICENSE](LICENSE).
