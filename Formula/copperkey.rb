class Copperkey < Formula
  desc "API keys in the macOS Keychain, handed to one command at a time"
  homepage "https://github.com/zahT3/copperkey"
  url "https://github.com/zahT3/copperkey/archive/1b9d6a17417ccddf470973c3037495ee06f8d802.tar.gz"
  version "0.3.0"
  sha256 "b8d778676abba0e1c15c9aee85a0e40e6bc6acf04ad421fc9f413606a07e9c70"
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
