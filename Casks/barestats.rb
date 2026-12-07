cask "barestats" do
  version "1.4.0"
  sha256 "219acb53f066f8705662ba2c7512acdb73f70c453a9b30d76f44997fc3c2aeb4"

  url "https://github.com/chakrank/BareStats/releases/download/v#{version}/barestats-#{version}-macOS.dmg"
  name "BareStats"
  desc "Ultra-lightweight, near-zero-overhead native system telemetry overlay"
  homepage "https://github.com/chakrank/BareStats"

  livecheck do
    url :url
    strategy :github_latest
  end

  app "BareStats.app"
  binary "#{appdir}/BareStats.app/Contents/MacOS/BareStats", target: "barestats"

  postflight do
    app_path = "#{appdir}/BareStats.app"
    needs_sudo = !File.writable?(app_path)
    system_command "/usr/bin/xattr",
                   args:         ["-dr", "com.apple.quarantine", app_path],
                   sudo:         needs_sudo,
                   must_succeed: false
    verify = system_command "/usr/bin/codesign",
                            args:         ["--verify", "--deep", "--strict", app_path],
                            print_stderr: false,
                            must_succeed: false
    unless verify&.success?
      system_command "/usr/bin/codesign",
                     args:         ["--force", "--deep", "--sign", "-", app_path],
                     sudo:         needs_sudo,
                     must_succeed: false
    end
  end

  uninstall quit: "io.github.chakrank.barestats"

  zap trash: [
    "~/.config/barestats",
    "~/Library/Application Support/BareStats",
    "~/Library/LaunchAgents/com.barestats.satellite.plist",
    "~/Library/Logs/BareStats",
  ]

  caveats <<~EOS
    Launch BareStats from Applications, Spotlight, or via:
      open -a BareStats

    If macOS still blocks the app on first launch, open System Settings -> Privacy & Security
    and click "Open Anyway", or run:
      xattr -dr com.apple.quarantine "#{appdir}/BareStats.app"
  EOS
end
