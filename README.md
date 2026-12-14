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

With nix-darwin/nix-homebrew, declare the tap and the formula in the host configuration instead:
`homebrew.taps = [ { name = "hermano/csg"; clone_target = "git@github.com:hermano/homebrew-csg.git"; } ];`
and `homebrew.brews = [ "hermano/csg/csg" ];`.

## Updating the formula for a new release

```sh
scripts/update-formula.sh v1.5     # needs the GitHub CLI with read access to hermano/csg-nix
git commit -am "csg 1.5" && git push
```

The script takes the asset ids and the SHA-256 sums from the release.
