class Copperkey < Formula
  desc "API keys in the macOS Keychain, handed to one command at a time"
  homepage "https://github.com/zahT3/copperkey"
  url "https://github.com/zahT3/copperkey/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "b3cec5a61f533619b067558bcc8db0c6f900bb1aebdf7c733279c7473520b90e"
  license "MIT"

  depends_on :macos

  def install
    system "make", "build/copperkey-auth"
    libexec.install "build/copperkey-auth"
    # The keychain remembers the helper by path and by binary. The default path contains the version
    # and disappears on upgrade, so point protected keys at the path that stays. macOS may still ask
    # again after an upgrade that changes the binary.
    inreplace "copperkey", 'os.path.join(HERE, "..", "libexec", "copperkey-auth")',
                           "\"#{opt_libexec}/copperkey-auth\""
    bin.install "copperkey"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/copperkey --version")
    assert_match "usage: copperkey-auth", shell_output("#{opt_libexec}/copperkey-auth 2>&1", 2)
  end
end
