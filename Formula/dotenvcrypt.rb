class Dotenvcrypt < Formula
  VERSION = "0.8.0".freeze

  desc "Securely encrypt, manage, and load your `.env` files in public repositories"
  homepage "https://github.com/namolnad/dotenvcrypt"
  url "https://github.com/namolnad/dotenvcrypt.git",
      tag:      "v#{VERSION}",
      revision: "25f71b8e6abf1aa4b98871c3a974f4e1eff6b615"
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
    # A key from `keygen`, since a short passphrase now triggers a weak-key warning.
    key = shell_output("#{bin}/dotenvcrypt keygen").strip
    assert_match(/\Adck1_\h{64}\z/, key)

    (testpath / ".env").write("TEST=value")

    system bin / "dotenvcrypt", "encrypt", "--key", key
    assert_path_exists testpath / ".env.enc"

    encrypted = (testpath / ".env.enc").read
    assert_match(/\Adotenvcrypt:v2:/, encrypted)
    refute_match "TEST=value", encrypted

    assert_match "TEST=value", shell_output("#{bin}/dotenvcrypt --key #{key} decrypt #{testpath}/.env.enc").strip
  end
end
