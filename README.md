# SealSuite Releases

Public binary downloads for SealSuite.

SealSuite is a standalone SealSuite (Corplink) VPN client with a bundled WireGuard core. It signs in to SealSuite, handles 2FA, lets you choose a VPN server, starts the tunnel, and cleans up the session on exit.

## Homebrew installation

Apple Silicon macOS users can install the CLI and manage SOCKS5 mode as a user LaunchAgent:

```bash
brew tap ora302/sealsuite
brew trust ora302/sealsuite
brew install sealsuite
```

Create the active configuration:

```bash
cp /opt/homebrew/etc/sealsuite/config.json.example \
  /opt/homebrew/etc/sealsuite/config.json
chmod 600 /opt/homebrew/etc/sealsuite/config.json
nano /opt/homebrew/etc/sealsuite/config.json
```

Complete the first interactive authentication in the foreground:

```bash
/opt/homebrew/bin/SealSuite /opt/homebrew/etc/sealsuite/config.json
```

Manage the service:

```bash
brew services start sealsuite
brew services list
brew services restart sealsuite
brew services stop sealsuite
```

Service logs:

```text
/opt/homebrew/var/log/sealsuite.log
/opt/homebrew/var/log/sealsuite-error.log
```

## Latest release

Latest version: `v1.10.0`

Release page: https://github.com/ora302/homebrew-sealsuite/releases/tag/v1.10.0

All releases: https://github.com/ora302/homebrew-sealsuite/releases

Choose the GUI package for the desktop app. Choose the CLI package for terminal or service usage.

## Downloads

### GUI packages

| Platform | CPU | Asset |
| --- | --- | --- |
| Linux | amd64 | [`SealSuite-GUI-v1.10.0-linux-amd64.tar.xz`](https://github.com/ora302/homebrew-sealsuite/releases/download/v1.10.0/SealSuite-GUI-v1.10.0-linux-amd64.tar.xz) |
| macOS | Apple Silicon | [`SealSuite-GUI-v1.10.0-macos-arm64.tar.xz`](https://github.com/ora302/homebrew-sealsuite/releases/download/v1.10.0/SealSuite-GUI-v1.10.0-macos-arm64.tar.xz) |
| Windows | amd64 | [`SealSuite-GUI-v1.10.0-windows-amd64.zip`](https://github.com/ora302/homebrew-sealsuite/releases/download/v1.10.0/SealSuite-GUI-v1.10.0-windows-amd64.zip) |

### CLI packages

| Platform | CPU | Asset |
| --- | --- | --- |
| Linux | amd64 | [`SealSuite-CLI-v1.10.0-linux-amd64.tar.xz`](https://github.com/ora302/homebrew-sealsuite/releases/download/v1.10.0/SealSuite-CLI-v1.10.0-linux-amd64.tar.xz) |
| macOS | Apple Silicon | [`SealSuite-CLI-v1.10.0-macos-arm64.tar.xz`](https://github.com/ora302/homebrew-sealsuite/releases/download/v1.10.0/SealSuite-CLI-v1.10.0-macos-arm64.tar.xz) |
| Windows | amd64 | [`SealSuite-CLI-v1.10.0-windows-amd64.zip`](https://github.com/ora302/homebrew-sealsuite/releases/download/v1.10.0/SealSuite-CLI-v1.10.0-windows-amd64.zip) |

### Arch Linux package

| Package | Asset |
| --- | --- |
| Runtime package | [`sealsuite-1.10.0-1-x86_64.pkg.tar.zst`](https://github.com/ora302/homebrew-sealsuite/releases/download/v1.10.0/sealsuite-1.10.0-1-x86_64.pkg.tar.zst) |

## Run SealSuite

CLI packages use an onedir bundle: extract the archive and keep `config.json` beside the `SealSuite/` directory. Run the executable inside `SealSuite/`; keep `_internal/` next to it.

macOS or Linux:

```bash
./SealSuite/SealSuite ./config.json
```

Windows PowerShell:

```powershell
.\SealSuite\SealSuite.exe .\config.json
```

GUI packages keep their existing archive layout: open `SealSuite.app` on macOS, or run the `SealSuite` executable from the GUI archive on Linux and Windows.

The GUI relaunches only its tunnel helper with administrator privileges when WireGuard or DNS setup needs system networking access. The CLI relaunches with root or administrator privileges when required.

Linux desktop users need a graphical privilege prompt provider such as `pkexec` for GUI tunnel startup. Terminal CLI runs can use `sudo`.

## Configuration

Minimal `config.json`:

```json
{
  "company_name": "company code",
  "username": "your_name",
  "password": "your_password"
}
```

The client saves generated fields back into the same config file, including `server`, `device_id`, WireGuard keys, login `state`, and saved TOTP secrets.

Required fields:

| Field | Description |
| --- | --- |
| `company_name` | SealSuite company code used to discover the server URL. Use this or `server`. |
| `server` | Direct SealSuite server URL. Use this or `company_name`. |
| `username` | SealSuite username. |
| `password` | SealSuite password. |
| `platform` | Optional login method. Defaults to `ldap`. |

Useful optional fields:

| Field | Default | Description |
| --- | --- | --- |
| `vpn_server_name` | `null` | Exact VPN `en_name` to select. |
| `vpn_select_strategy` | `default` | `default` and an empty value choose the first pingable server. `latency` chooses the lowest-latency server. `manual` uses the saved server name. |
| `use_vpn_dns` | `true` | Applies VPN DNS while the tunnel runs. |
| `auto_setup_routes` | `true` | Automatically configures routes from the VPN response. |
| `route_mode` | `split` | Route mode saved in config. |
| `vpn_additional_routes` | `null` | CIDRs appended to server routes before allowlist and denylist processing. |
| `vpn_additional_domains` | `null` | Hostnames resolved on every connection and appended as IPv4 `/32` or IPv6 `/128` routes before route filtering. |
| `vpn_allowed_routes` | `null` | Optional CIDR allowlist intersected with server routes before WireGuard allowed IPs and OS route setup. Empty list means no VPN routes. |
| `vpn_disallowed_routes` | `null` | CIDR routes carved out of WireGuard allowed IPs and OS route setup. |
| `force_protocol` | `null` | Optional WireGuard transport override. Use `udp` or `tcp`; unset follows supported server `protocol_mode` values (`0`/`2` as UDP, `1` as TCP). Unsupported protocol modes are skipped or rejected. |
| `account_type` | `userid` | Account type sent by the `feilian_v1` login flow. Deployments using another account type can override this value. |
| `poll_tps_auth` | `false` | Polls third-party QR authentication every 5 seconds for up to 180 seconds. Useful for unattended CLI, systemd, and container runs. |
| `verify_tls` | `true` | TLS certificate verification. |
| `debug_wg` | `false` | Enables verbose WireGuard logs. |
| `state` | `null` | Login state cache. Set to `Init` to force a fresh login. |
| `socks5_listen` | `null` | Enables userspace netstack mode and exposes a SOCKS5 proxy at this address. |
| `socks5_username` | `null` | Optional SOCKS5 username. Empty value allows no-auth clients. |
| `socks5_password` | `null` | Optional SOCKS5 password used when `socks5_username` is set. |

Environment variables override selected config values:

| Environment variable | Config field |
| --- | --- |
| `CORPLINK_SERVER` | `server` |
| `CORPLINK_USERNAME` | `username` |
| `CORPLINK_PASSWORD` | `password` |
| `CORPLINK_PLATFORM` | `platform` |
| `CORPLINK_LOG_STREAM` | Set to `stdout` to send application logs to standard output. The default stream is standard error. |

## First login

On first login, SealSuite may ask for QR-based third-party authentication. The GUI shows a QR dialog. The CLI prints an ASCII QR code and login URL.

After a TOTP secret is saved into `code`, later VPN connections generate 2FA codes automatically.

Set `poll_tps_auth` to `true` to complete supported third-party QR authentication without pressing Enter.

## DNS

Enable VPN DNS with:

```json
{
  "use_vpn_dns": true
}
```

Platform behavior:

- macOS: updates DNS and search domains through `networksetup`, then restores captured values on exit.
- Linux: prepends VPN DNS entries to `/etc/resolv.conf`, then restores captured file content on exit.
- Windows: configures DNS through Windows networking policy when needed.

## Verify a download

GitHub release asset metadata includes a SHA-256 digest for each uploaded file. Compare the digest after download.

macOS or Linux:

```bash
shasum -a 256 <archive>
```

Windows PowerShell:

```powershell
Get-FileHash <archive> -Algorithm SHA256
```

Check archive integrity before deployment:

```bash
tar -tJf <archive>.tar.xz
```

Windows PowerShell:

```powershell
Expand-Archive <archive>.zip -DestinationPath <tmpdir>
```

## Security notes

Keep real config files private. Treat `password`, `code`, cookies, private keys, and VPN tokens as secrets. Redact usernames, domains, cookies, tokens, OTP codes, private keys, and full response bodies before sharing logs.
