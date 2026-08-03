class Dotenvcrypt < Formula
  VERSION = "0.7.0".freeze

  desc "Securely encrypt, manage, and load your `.env` files in public repositories"
  homepage "https://github.com/namolnad/dotenvcrypt"
  url "https://github.com/namolnad/dotenvcrypt.git",
      tag:      VERSION,
      revision: "add50128cf49c4bf8b5e3a0106d90e352208173f"
  license "MIT"
  head "https://github.com/namolnad/dotenvcrypt.git", branch: "main"

  # Ruby is only needed to build and install the gem. At runtime the generated
  # wrapper uses `/usr/bin/env ruby`, so it resolves the user's own Ruby on PATH
  # (rbenv, another Homebrew keg, system Ruby) rather than hardwiring one keg.
  depends_on "ruby" => :build

  def install
    ENV["GEM_HOME"] = libexec
    system "gem", "build", "dotenvcrypt.gemspec"
    # `--env-shebang` writes `#!/usr/bin/env ruby` into the installed executable
    # instead of the absolute path of the Ruby that happened to run the build.
    system "gem", "install", "dotenvcrypt-#{VERSION}.gem", "--env-shebang"
    bin.install libexec / "bin/dotenvcrypt"
    bin.env_script_all_files(libexec / "bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    # Create a test .env file
    (testpath / ".env").write("TEST=value")

    # Test encryption
    system bin / "dotenvcrypt", "encrypt", "--key", "testkey"
    assert_path_exists testpath / ".env.enc"

    # Test that the original content is not in the encrypted file
    refute_match "TEST=value", (testpath / ".env.enc").read

    # Test decryption
    assert_match "TEST=value",
                 system(bin / "dotenvcrypt", "--key", "testkey", "decrypt", "#{testpath}/.env.enc").strip
  end
end
