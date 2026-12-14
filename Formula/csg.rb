class Csg < Formula
  desc "Guided setup and health check for the CSG macOS baseline"
  homepage "https://github.com/hermano/homebrew-csg"

  on_macos do
    on_arm do
      url "https://github.com/hermano/homebrew-csg/releases/download/v1.5/csg_v1.5_darwin_arm64.tar.gz"
      sha256 "991dcefc194a578f11814cb7ed6e083b9120c2ae26357d2138da5194345ca6be"
    end
    on_intel do
      url "https://github.com/hermano/homebrew-csg/releases/download/v1.5/csg_v1.5_darwin_amd64.tar.gz"
      sha256 "b192c5ce184d194302e30abcc4b47260ed616534abe9c5d576a8f12a3645e4b8"
    end
  end

  def install
    bin.install "csg"
  end

  test do
    assert_match "csg v#{version}", shell_output("#{bin}/csg version")
  end
end
