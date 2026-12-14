class Csg < Formula
  desc "Guided setup and health check for the CSG macOS baseline"
  homepage "https://github.com/hermano/csg-nix"
  version "1.4"

  # Private repository: the release assets are fetched through the GitHub API. Set
  # HOMEBREW_GITHUB_API_TOKEN to a token with read access to hermano/csg-nix before installing.
  # Homebrew only expands the token while downloading.
  on_macos do
    on_arm do
      url "https://api.github.com/repos/hermano/csg-nix/releases/assets/878391138",
          headers: ["Accept: application/octet-stream",
                    "Authorization: Bearer #{ENV.fetch("HOMEBREW_GITHUB_API_TOKEN", nil)}"]
      sha256 "62f7d82e46459cc490e0932cc08232736ebeb89ea4ced19f5a0c56e5477a2932"
    end
    on_intel do
      url "https://api.github.com/repos/hermano/csg-nix/releases/assets/878391140",
          headers: ["Accept: application/octet-stream",
                    "Authorization: Bearer #{ENV.fetch("HOMEBREW_GITHUB_API_TOKEN", nil)}"]
      sha256 "4eca03e044163ed57ca7417b38a4f8d7dafa403b0b41e7babc870eccbdf472e1"
    end
  end

  def install
    bin.install "csg"
  end

  test do
    assert_match "csg v#{version}", shell_output("#{bin}/csg version")
  end
end
