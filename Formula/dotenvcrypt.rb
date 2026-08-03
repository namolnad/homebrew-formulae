class Dotenvcrypt < Formula
  VERSION = "0.7.0".freeze

  desc "Securely encrypt, manage, and load your `.env` files in public repositories"
  homepage "https://github.com/namolnad/dotenvcrypt"
  url "https://github.com/namolnad/dotenvcrypt.git",
      tag:      VERSION,
      revision: "840cf5d4e389976252d60c6706d76cf82600f69f"
  license "MIT"
  head "https://github.com/namolnad/dotenvcrypt.git", branch: "main"

  # Ruby is only needed to build and install the gems. At runtime the generated
  # wrapper uses `/usr/bin/env ruby`, so it resolves the user's own Ruby on PATH
  # (rbenv, another Homebrew keg, system Ruby) rather than hardwiring one keg.
  depends_on "ruby" => :build

  def install
    ENV["GEM_HOME"] = libexec
    ENV["GEM_PATH"] = libexec

    # Core must be built and installed first — the CLI gem depends on it.
    cd "core" do
      system "gem", "build", "dotenvcrypt-core.gemspec"
      system "gem", "install", "dotenvcrypt-core-#{VERSION}.gem"
    end

    # Then the CLI, which resolves dotenvcrypt-core from libexec.
    # `--env-shebang` writes `#!/usr/bin/env ruby` into the installed executable
    # instead of the absolute path of the Ruby that ran the build.
    cd "cli" do
      system "gem", "build", "dotenvcrypt.gemspec"
      system "gem", "install", "dotenvcrypt-#{VERSION}.gem", "--env-shebang"
    end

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
    assert_match "TEST=value", shell_output("#{bin}/dotenvcrypt --key testkey decrypt #{testpath}/.env.enc").strip
  end
end
