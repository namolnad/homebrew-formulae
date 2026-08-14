class Finch < Formula
  VERSION = "0.5.0".freeze
  BUILD = "272".freeze

  desc "Generate well-formatted changelogs between application versions"
  homepage "https://github.com/namolnad/finch"
  url "https://github.com/namolnad/finch.git",
      tag:      VERSION,
      revision: "e2e17a58d99bc6a4d6cf082e6622d5b8b2280905"
  license "MIT"
  head "https://github.com/namolnad/finch.git", branch: "main"

  # 0.5.0 builds in the Swift 6 language mode, which needs a Swift 6.0
  # toolchain. Without this a stale Xcode fails deep in SwiftPM instead.
  depends_on xcode: ["16.0", :build]
  depends_on macos: :catalina

  def install
    system "make", "build_with_disable_sandbox"
    bin.install ".build/release/finch"
  end

  test do
    assert_match "Version: #{VERSION} (#{BUILD})", shell_output("#{bin}/finch --version").strip
  end
end
