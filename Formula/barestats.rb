class Barestats < Formula
  desc "Ultra-lightweight, near-zero-overhead native system telemetry overlay"
  homepage "https://github.com/chakrank/BareStats"
  version "1.4.0"
  license "MIT"

  if OS.mac?
    url "https://github.com/chakrank/BareStats/releases/download/v#{version}/barestats-#{version}-macOS.tar.gz"
    sha256 "14f97fbd97fd9e8e0b378610b894d6f092d1597f6c46410539d36b8a0c6559e5"
  elsif OS.linux?
    url "https://github.com/chakrank/BareStats/releases/download/v#{version}/barestats-#{version}-linux-x86_64.tar.gz"
    sha256 "3dc4e806f928b272fccad32a71540dad2f803a43b0d849b8d6d84bca992579dd"
  end

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_linux do
    depends_on arch: :x86_64
    depends_on "cairo"
    depends_on "libx11"
    depends_on "libxfixes"
    depends_on "patchelf" => :build
  end

  def install
    if OS.mac?
      # Homebrew strips the single top-level BareStats.app/ directory on unpack,
      # leaving Contents/ at the root of buildpath. Support all archive layouts.
      if File.exist?("Contents/MacOS/BareStats")
        bin.install "Contents/MacOS/BareStats" => "barestats"
      elsif File.directory?("BareStats.app")
        bin.install "BareStats.app/Contents/MacOS/BareStats" => "barestats"
      elsif File.exist?("barestats")
        bin.install "barestats"
      else
        odie "BareStats macOS binary not found in unpacked archive"
      end
    elsif OS.linux?
      bin.install "barestats"
      patchelf_args = ["--set-rpath", (HOMEBREW_PREFIX/"lib").to_s]
      ld_so = HOMEBREW_PREFIX/"lib/ld.so"
      patchelf_args.push("--set-interpreter", ld_so.to_s) if ld_so.readable?
      system "patchelf", *patchelf_args, bin/"barestats"

      (share/"applications").install "barestats.desktop" if File.exist?("barestats.desktop")
      (share/"icons/hicolor/512x512/apps").install "barestats.png" if File.exist?("barestats.png")
      (share/"icons/hicolor/scalable/apps").install "barestats.svg" if File.exist?("barestats.svg")
      if File.exist?("io.github.chakrank.barestats.png")
        (share/"icons/hicolor/512x512/apps").install "io.github.chakrank.barestats.png"
      end
      if File.exist?("io.github.chakrank.barestats.svg")
        (share/"icons/hicolor/scalable/apps").install "io.github.chakrank.barestats.svg"
      end
      if File.exist?("io.github.chakrank.barestats.metainfo.xml")
        (share/"metainfo").install "io.github.chakrank.barestats.metainfo.xml"
      end
      doc.install "config.example.ini" if File.exist?("config.example.ini")
      share.install Dir["share/*"] if Dir.exist?("share")
    end
  end

  def caveats
    return unless OS.mac?

    <<~EOS
      This formula installs only the standalone `barestats` CLI binary.
      For the macOS menu bar application in /Applications (BareStats.app),
      install the Cask instead:
        brew uninstall barestats
        brew install --cask chakrank/tap/barestats
    EOS
  end

  test do
    assert_match "BareStats v#{version}", shell_output("#{bin}/barestats --help")
  end
end
