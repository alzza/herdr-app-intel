# herdr-app-intel

Unofficial Intel Mac (x86_64) builds of [herdr-app](https://github.com/herdrdev/herdr-app).
Upstream publishes macOS builds for Apple Silicon only. GitHub Actions builds each upstream tag on `macos-15-intel` with upstream's own `scripts/package` (ad hoc signed, not notarized) and publishes it under Releases.

herdr-core already has an official Intel Mac build, so only the app is built here.

## Install / update

```sh
curl -fsSL https://github.com/alzza/herdr-app-intel/releases/latest/download/install.sh | sh
```

The app's built-in self-update does not see Intel builds (upstream's manifest has no `macos-x86_64` app target); rerun the command above to update.
