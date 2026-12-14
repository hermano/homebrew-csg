# homebrew-csg

Homebrew tap for the `csg` command of the CSG macOS baseline
([hermano/csg-nix](https://github.com/hermano/csg-nix), private).

```sh
brew tap hermano/csg
brew install hermano/csg/csg
csg doctor
```

No token, no GitHub account needed: the release files are published in this public repository
(Releases). The source code of the command lives in a private repository.

Other ways to install the same files (macOS package `.pkg`, `install.sh`) are on the Releases page.

Homebrew 7 asks you to trust a third-party tap (`brew trust hermano/csg`). nix-darwin writes
`trusted: true` into the generated Brewfile, so this is not needed there.

### With nix-darwin and nix-homebrew

On a Mac managed by `nix-homebrew` the directory `/opt/homebrew/Library/Taps` belongs to root, so
`brew tap` as a normal user fails (`Permission denied`; observed). The CSG baseline therefore declares this
tap in the Nix configuration (flake input `homebrew-csg`, `nix-homebrew.taps`, trust for the one formula,
`homebrew.brews`); it is on by default (`installCsg`) and only keeps `csg` installed on a Mac that already
runs the configuration. A fresh Mac does not need it: use `brew tap`, the `.pkg` or `install.sh` first.
The system builds with it (`darwin-rebuild build`); applying it on a Mac has not been tested yet.

## Tested

In a separate Homebrew copy (custom prefix, nothing touched in `/opt/homebrew`): `brew tap`,
`brew install hermano/csg/csg` with `HOMEBREW_GITHUB_API_TOKEN` (download through the GitHub API,
checksum verified), `csg version`, `brew test`, `brew audit --strict` and `brew style` without findings.
The installed binary carries no quarantine flag and is ad hoc signed, so Gatekeeper does not interfere.

## Updating the formula for a new release

The release workflow of the source repository uploads the files to this repository and then runs

```sh
scripts/update-formula.sh v1.5
git commit -am "csg 1.5" && git push
```

by itself. By hand it works the same, once the release exists here.
