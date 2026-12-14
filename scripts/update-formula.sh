#!/bin/sh
# Generates Formula/csg.rb for a release of the CSG baseline repository.
#
#   scripts/update-formula.sh v1.4          (needs the GitHub CLI, signed in with read access to the repo)
#
# The repository is private, so the formula downloads the release assets through the GitHub API
# (asset ids) and authenticates with HOMEBREW_GITHUB_API_TOKEN, which Homebrew only expands while
# downloading. SHA-256 sums come from the release's SHA256SUMS.
set -eu

SRC_REPO="${CSG_REPO:-hermano/csg-nix}"
TAG="${1:?usage: update-formula.sh vX.Y}"
HERE="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/csg-formula.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT INT TERM

die() { printf 'error: %s\n' "$*" >&2; exit 1; }
command -v gh >/dev/null 2>&1 || die "the GitHub CLI (gh) is required"

gh release download "$TAG" -R "$SRC_REPO" -p SHA256SUMS -D "$TMP" >/dev/null || die "release $TAG of $SRC_REPO not found"

sha() { awk -v f="$1" '$2 == f { print $1 }' "$TMP/SHA256SUMS"; }
# id of a release asset, by name
asset_id() { gh api "repos/$SRC_REPO/releases/tags/$TAG" --jq ".assets[] | select(.name == \"$1\") | .id"; }

ARM="csg_${TAG}_darwin_arm64.tar.gz"
AMD="csg_${TAG}_darwin_amd64.tar.gz"
ARM_SHA="$(sha "$ARM")"; AMD_SHA="$(sha "$AMD")"
ARM_ID="$(asset_id "$ARM")"; AMD_ID="$(asset_id "$AMD")"
[ -n "$ARM_SHA" ] && [ -n "$AMD_SHA" ] && [ -n "$ARM_ID" ] && [ -n "$AMD_ID" ] || die "missing assets or sums for $TAG"

VERSION="${TAG#v}"
cat > "$HERE/Formula/csg.rb" <<RUBY
class Csg < Formula
  desc "Guided setup and health check for the CSG macOS baseline"
  homepage "https://github.com/$SRC_REPO"
  version "$VERSION"

  # Private repository: the release assets are fetched through the GitHub API. Set
  # HOMEBREW_GITHUB_API_TOKEN to a token with read access to $SRC_REPO before installing.
  # Homebrew only expands the token while downloading.
  on_macos do
    on_arm do
      url "https://api.github.com/repos/$SRC_REPO/releases/assets/$ARM_ID",
          headers: ["Accept: application/octet-stream",
                    "Authorization: Bearer #{ENV.fetch("HOMEBREW_GITHUB_API_TOKEN", nil)}"]
      sha256 "$ARM_SHA"
    end
    on_intel do
      url "https://api.github.com/repos/$SRC_REPO/releases/assets/$AMD_ID",
          headers: ["Accept: application/octet-stream",
                    "Authorization: Bearer #{ENV.fetch("HOMEBREW_GITHUB_API_TOKEN", nil)}"]
      sha256 "$AMD_SHA"
    end
  end

  def install
    bin.install "csg"
  end

  test do
    assert_match "csg v#{version}", shell_output("#{bin}/csg version")
  end
end
RUBY
printf 'Formula/csg.rb written for %s\n' "$TAG"
