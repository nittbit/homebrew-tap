# Rendered by .github/workflows/go.yml on every stable release and pushed to
# nittbit/homebrew-tap as Formula/unicam-hub.rb.
# Placeholders: 0.9.4, 3c3e34cf5c5b81a14fbb2bc3e314279e5700223e8b25f05e4e11eac26da05491, 3da8ed792c8be97c41ab70c12f127802bc6b499fff1cc1edc1f4ab72e802ee00,
#               0c66065bd22d15f29f1937590b7ca64b5a39f3c635345b12f1525b50dd6fca19
class UnicamHub < Formula
  desc "Video recording hub daemon and CLI for IP cameras and RTSP streams"
  homepage "https://unicam.app"
  version "0.9.4"

  # Keep @rpath dylib IDs. Otherwise Homebrew rewrites them to absolute paths and
  # ad-hoc re-signs each dylib, which breaks the .app bundle's Developer ID seal;
  # Gatekeeper then rejects the app as damaged and offers to move it to the Trash.
  preserve_rpath

  on_macos do
    # Apple Silicon only; Intel Macs are not supported.
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/nittbit/unicam-releases/releases/download/v0.9.4/unicam-hub_0.9.4_macos-arm64.tar.gz"
      sha256 "3c3e34cf5c5b81a14fbb2bc3e314279e5700223e8b25f05e4e11eac26da05491"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nittbit/unicam-releases/releases/download/v0.9.4/unicam-hub_0.9.4_linux-arm64.tar.gz"
      sha256 "0c66065bd22d15f29f1937590b7ca64b5a39f3c635345b12f1525b50dd6fca19"
    end
    on_intel do
      url "https://github.com/nittbit/unicam-releases/releases/download/v0.9.4/unicam-hub_0.9.4_linux-amd64.tar.gz"
      sha256 "3da8ed792c8be97c41ab70c12f127802bc6b499fff1cc1edc1f4ab72e802ee00"
    end
  end

  def install
    if OS.mac?
      # Keep the signed .app bundle intact: rpaths point at Contents/Frameworks
      # and the daemon locates bundled ffmpeg/ffprobe next to its executable.
      app = Dir["*.app"].first
      odie "no .app bundle in tarball" if app.nil?
      libexec.install app
      bin.write_exec_script libexec/app/"Contents/MacOS/unicam-hub"
    else
      # RUNPATH only covers direct deps; the binary, ffmpeg and ffprobe all need LD_LIBRARY_PATH.
      libexec.install "bin", "lib"
      (bin/"unicam-hub").write_env_script libexec/"bin/unicam-hub", LD_LIBRARY_PATH: libexec/"lib"
    end
    bin.install_symlink "unicam-hub" => "unicam"
  end

  service do
    run [opt_bin/"unicam-hub", "serve"]
    keep_alive true
    log_path var/"log/unicam-hub.log"
    error_log_path var/"log/unicam-hub.log"
  end

  def caveats
    <<~EOS
      Start the hub daemon as a background service:
        brew services start unicam-hub
      Then open the UI or use the CLI:
        unicam status
      Updates are installed with:
        brew upgrade unicam-hub
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/unicam --version")
  end
end
