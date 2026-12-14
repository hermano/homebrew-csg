# homebrew-csg

Homebrew tap for the `csg` command of the CSG macOS baseline
([hermano/csg-nix](https://github.com/hermano/csg-nix), private).

```sh
# the release assets live in a private repository: give Homebrew a token with read access to it
export HOMEBREW_GITHUB_API_TOKEN="$(gh auth token)"

brew tap hermano/csg git@github.com:hermano/homebrew-csg.git
brew install hermano/csg/csg
csg doctor
```

The token is only used to download the release archive; Homebrew expands it while downloading and keeps it
out of the formula. Without access to the private repository the download fails.

Homebrew 7 asks you to trust a third-party tap (`brew trust hermano/csg`). nix-darwin writes
`trusted: true` into the generated Brewfile, so this is not needed there.

### With nix-darwin and nix-homebrew

On a Mac managed by `nix-homebrew` the directory `/opt/homebrew/Library/Taps` belongs to root, so
`brew tap` as a normal user fails (`Permission denied`; observed). Taps are declared in the Nix
configuration instead, as a flake input:

```nix
inputs.homebrew-csg = { url = "git+ssh://git@github.com/hermano/homebrew-csg"; flake = false; };
# nix-homebrew.taps."hermano/homebrew-csg" = inputs.homebrew-csg;
# homebrew.brews = [ "hermano/csg/csg" ];
```

**Not tested yet.** The formula itself was tested with a plain Homebrew (see below).

## Tested

In a separate Homebrew copy (custom prefix, nothing touched in `/opt/homebrew`): `brew tap`,
`brew install hermano/csg/csg` with `HOMEBREW_GITHUB_API_TOKEN` (download through the GitHub API,
checksum verified), `csg version`, `brew test`, `brew audit --strict` and `brew style` without findings.
The installed binary carries no quarantine flag and is ad hoc signed, so Gatekeeper does not interfere.

## Updating the formula for a new release

```sh
scripts/update-formula.sh v1.5     # needs the GitHub CLI with read access to hermano/csg-nix
git commit -am "csg 1.5" && git push
```

The script takes the asset ids and the SHA-256 sums from the release.
