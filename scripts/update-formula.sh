#!/bin/sh
# Generates Formula/csg.rb for a release of this repository.
#
#   scripts/update-formula.sh v1.5
#
# The release files are published in THIS (public) repository, so the formula uses plain download
# URLs: no token, no GitHub CLI. The SHA-256 sums are read from the release's SHA256SUMS.
# CSG_RELEASE_BASE overrides the download base (default: this repository's releases), e.g. for a test.
set -eu

TAP_REPO="${CSG_TAP_REPO:-hermano/homebrew-csg}"
BASE="${CSG_RELEASE_BASE:-https://github.com/$TAP_REPO/releases/download}"
TAG="${1:?usage: update-formula.sh vX.Y}"
HERE="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/csg-formula.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT INT TERM

die() { printf 'error: %s\n' "$*" >&2; exit 1; }

curl -fsSL -o "$TMP/SHA256SUMS" "$BASE/$TAG/SHA256SUMS" || die "could not download $BASE/$TAG/SHA256SUMS (is the release published?)"

sha() { awk -v f="$1" '$2 == f { print $1 }' "$TMP/SHA256SUMS"; }

ARM="csg_${TAG}_darwin_arm64.tar.gz"
AMD="csg_${TAG}_darwin_amd64.tar.gz"
ARM_SHA="$(sha "$ARM")"; AMD_SHA="$(sha "$AMD")"
[ -n "$ARM_SHA" ] && [ -n "$AMD_SHA" ] || die "$ARM or $AMD is not listed in SHA256SUMS of $TAG"

VERSION="${TAG#v}"
cat > "$HERE/Formula/csg.rb" <<RUBY
class Csg < Formula
  desc "Guided setup and health check for the CSG macOS baseline"
  homepage "https://github.com/$TAP_REPO"
  version "$VERSION"

  on_macos do
    on_arm do
      url "$BASE/$TAG/$ARM"
      sha256 "$ARM_SHA"
    end
    on_intel do
      url "$BASE/$TAG/$AMD"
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
