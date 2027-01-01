#!/bin/sh
# Points Casks/manija.rb at the latest release of Manija: its version and the
# sha256 of its zip, as the release's SHA256SUMS gives it. Changes nothing when
# the cask is already there. Run from the root of the tap.
#
# It follows GitHub's latest release in either direction: when a release is
# taken back, the one before it is the latest again, and the cask goes back
# with it, since the taken-back zip can no longer be downloaded.
#
# A version's digest is written once. The same version with another digest
# is a release whose zip was put there again after it was published, which
# releasing never does: the script stops, loudly, and the cask keeps the
# digest it had. Otherwise whoever can change a release's files, without the
# key that signs updates, would have their zip pinned here within the hour
# and installed by Homebrew, which checks nothing else.
set -eu

REPO=Aguantadero-Labs/manija
CASK=Casks/manija.rb

fail() { echo "error: $*" >&2; exit 1; }

# The page of the latest release redirects to the one of its tag.
latest="$(curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest")" ||
    fail "cannot find a release at github.com/$REPO"
case "$latest" in
    */tag/v*) version="${latest##*/tag/v}" ;;
    *) fail "$REPO has no release" ;;
esac
# A semantic version, without build metadata, as the release script allows.
echo "$version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$' ||
    fail "the latest release's version is not one this script expects: $version"

zip="Manija-$version.zip"
sums="$(curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL "https://github.com/$REPO/releases/download/v$version/SHA256SUMS")" ||
    fail "cannot download the SHA256SUMS of v$version"
sha="$(printf '%s\n' "$sums" | awk -v f="$zip" '$2 == f { print $1 }')"
echo "$sha" | grep -Eq '^[0-9a-f]{64}$' ||
    fail "SHA256SUMS of v$version has no digest for $zip"

current="$(sed -n 's/^  version "\(.*\)"$/\1/p' "$CASK")"
current_sha="$(sed -n 's/^  sha256 "\(.*\)"$/\1/p' "$CASK")"
[ -n "$current" ] && [ -n "$current_sha" ] || fail "cannot read version and sha256 in $CASK"

if [ "$current" = "$version" ] && [ "$current_sha" = "$sha" ]; then
    echo "$CASK is at $version already" >&2
    exit 0
fi
if [ "$current" = "$version" ]; then
    echo "::error::The zip of Manija $version is not the one this cask was pointed at: its digest was $current_sha and SHA256SUMS now says $sha." >&2
    fail "v$version's files changed after it was released. A release's files are never replaced: look at
https://github.com/$REPO/releases/tag/v$version and at who changed it before anything else. The cask is left
at the digest it had, so Homebrew refuses the new zip. If the change was meant, take the release back
(scripts/yank.sh in $REPO) and release the next version: the cask follows that by itself."
fi

tmp="$(mktemp)"
sed -e "s/^  version \".*\"$/  version \"$version\"/" \
    -e "s/^  sha256 \".*\"$/  sha256 \"$sha\"/" "$CASK" >"$tmp"
cat "$tmp" >"$CASK"; rm -f "$tmp"
echo "$CASK: $current -> $version" >&2
