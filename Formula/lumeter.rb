class Lumeter < Formula
  desc "Native, read-only monitor for coding agents on macOS"
  homepage "https://github.com/pbtkhoa/lumeter"
  version "0.1.0"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/pbtkhoa/lumeter/releases/download/v0.1.0/lumeter-aarch64-apple-darwin.tar.xz"
      sha256 "6cf5448dc0f050a96d2b635415d4d34878e33b7d3891739648ecc4afd1bd2f3a"
    end
  end
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  BINARY_ALIASES = {
    "aarch64-apple-darwin": {}
  }

  def target_triple
    cpu = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    os = OS.mac? ? "apple-darwin" : "unknown-linux-gnu"

    "#{cpu}-#{os}"
  end

  def install_binary_aliases!
    BINARY_ALIASES[target_triple.to_sym].each do |source, dests|
      dests.each do |dest|
        bin.install_symlink bin/source.to_s => dest
      end
    end
  end

  def install
    if OS.mac? && Hardware::CPU.arm?
      bin.install "lumeter"
    end

    install_binary_aliases!

    # Homebrew will automatically install these, so we don't need to do that
    doc_files = Dir["README.*", "readme.*", "LICENSE", "LICENSE.*", "CHANGELOG.*"]
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end

  def caveats
    <<~EOS
      Before you uninstall Lumeter, run:
        lumeter uninstall
      It removes the login item and the OTEL lines, which brew leaves behind.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lumeter --version")
  end
end
