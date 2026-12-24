cask "manija" do
  # Both lines are written by scripts/bump.sh, from the latest release.
  version "0.1.10-alpha"
  sha256 "844a3cd4ec730bb7bf3bb07d433dbbe894b6bdf2cda035867d3e1e6a35218978"

  url "https://github.com/Aguantadero-Labs/manija/releases/download/v#{version}/Manija-#{version}.zip"
  name "Manija"
  desc "Terminal and agent manager"
  homepage "https://manija.sh/"

  # The feed the app's own updater reads, signed with the project's key.
  livecheck do
    url "https://github.com/Aguantadero-Labs/manija/releases/latest/download/appcast.xml"
    strategy :sparkle, &:short_version
  end

  # The app updates itself with Sparkle. Homebrew then reads the version in the
  # installed app: it replaces the app only when that is older than this cask,
  # and when Sparkle got there first it records the new version and leaves it.
  auto_updates true
  depends_on macos: :sonoma

  app "Manija.app"

  # Manija is signed ad hoc and not notarized, so macOS would refuse to open a
  # quarantined copy until it is allowed in System Settings. This is the same
  # trust as the project's own installer script, which downloads with curl and
  # so never quarantines: you are trusting the release on GitHub.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Manija.app"]
  end

  # No `uninstall quit:`. Manija is a terminal, and brew is often run inside
  # it: quitting it would close the terminal doing the upgrade.

  zap trash: [
    "~/Library/Application Support/Manija",
    "~/Library/Caches/dev.manija.app",
    "~/Library/Caches/dev.manija.app.sparkle",
    "~/Library/HTTPStorages/dev.manija.app",
    "~/Library/HTTPStorages/dev.manija.app.binarycookies",
    "~/Library/Preferences/dev.manija.app.plist",
    "~/Library/Saved Application State/dev.manija.app.savedState",
    "~/Library/WebKit/dev.manija.app",
  ]
end
