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

Manija updates itself, with Sparkle, from the same releases, and Homebrew
knows it (`auto_updates true` in the cask). So the two do not fight:

- When Sparkle has already updated the app, `brew outdated` does not list it,
  and `brew upgrade` records the new version without installing it again.
- When the app is older than the cask, as when its own checks are turned off
  in Settings, `brew upgrade` updates it like any other cask.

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

A version's digest is written once. If the latest release's zip no longer
matches the digest the cask has for that same version, the run fails and the
cask stays as it was, so Homebrew goes on refusing the changed zip: a
release's files are never replaced, and one that was is to be looked at, not
followed.

After a release, `gh workflow run bump.yml -R Aguantadero-Labs/homebrew-tap`
brings the cask up at once.
