# Aguantadero Labs Homebrew tap

Homebrew casks for [Manija](https://manija.sh/), a terminal and agent manager
for macOS.

```sh
brew install aguantadero-labs/tap/manija
```

That taps this repository and installs the latest release from
[GitHub](https://github.com/Aguantadero-Labs/manija/releases/latest) into
/Applications.

## Updates

Manija updates itself, with Sparkle, from the same releases. The cask says so
(`auto_updates true`), so `brew outdated` and `brew upgrade` leave it to the
app. To have Homebrew update it anyway:

```sh
brew upgrade --greedy-auto-updates manija   # or --greedy
```

To see what the latest release is, from the feed the app itself reads:

```sh
brew livecheck aguantadero-labs/tap/manija
```

## Not notarized

Manija is signed ad hoc and not notarized by Apple (there is no paid
developer account behind it), so macOS would refuse to open a downloaded copy
until it is allowed in System Settings. The cask takes the download's
quarantine mark off after installing, as the project's
[install script](https://github.com/Aguantadero-Labs/manija/blob/main/scripts/install.sh)
does by downloading with `curl`. macOS then checks nothing: you are trusting
the release on GitHub, and this tap. The cask checks the zip against the
`sha256` it names, and the app's own updates are checked against the
project's signing key.

## How the cask stays current

[`Bump`](.github/workflows/bump.yml) runs every hour. It runs
[`scripts/bump.sh`](scripts/bump.sh), which reads Manija's latest release and
its `SHA256SUMS`, writes the version and the digest into
[`Casks/manija.rb`](Casks/manija.rb), and commits when they changed. It
follows the latest release down as well as up: a release that is taken back
stops being the latest, and the cask goes back to the one before it.

After a release, `gh workflow run bump.yml -R Aguantadero-Labs/homebrew-tap`
brings the cask up at once.
