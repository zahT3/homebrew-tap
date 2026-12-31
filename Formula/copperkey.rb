class Copperkey < Formula
  desc "API keys in the macOS Keychain, handed to one command at a time"
  homepage "https://github.com/zahT3/copperkey"
  url "https://github.com/zahT3/copperkey/archive/8a7caa5f777e35fae344402a1e96b762356062ef.tar.gz"
  version "0.3.0"
  sha256 "eb0201df9e127dc497ec966f0cb70c9583c7a9754086e0424831d85cdc686fb4"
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
