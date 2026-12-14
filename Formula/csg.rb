class Csg < Formula
  desc "Guided setup and health check for the CSG macOS baseline"
  homepage "https://github.com/hermano/homebrew-csg"
  version "1.4"

  on_macos do
    on_arm do
      url "https://github.com/hermano/homebrew-csg/releases/download/v1.4/csg_v1.4_darwin_arm64.tar.gz"
      sha256 "62f7d82e46459cc490e0932cc08232736ebeb89ea4ced19f5a0c56e5477a2932"
    end
    on_intel do
      url "https://github.com/hermano/homebrew-csg/releases/download/v1.4/csg_v1.4_darwin_amd64.tar.gz"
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
