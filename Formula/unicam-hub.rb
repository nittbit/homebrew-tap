# Rendered by .github/workflows/go.yml on every stable release and pushed to
# nittbit/homebrew-tap as Formula/unicam-hub.rb.
# Placeholders: 0.9.3, efc5b94d645675192428e023f873eab1c411ad6a3070ed3de2f3d78c19079d84, d14e7df3b03187d0d0051eefe468af42f7eb6a9f143c159c46ca64f538191b40,
#               cd77d2fea9686fa4311ee6414ea151cd15aa3e3de60a014493ef66161c21ec30
class UnicamHub < Formula
  desc "Video recording hub daemon and CLI for IP cameras and RTSP streams"
  homepage "https://unicam.app"
  version "0.9.3"

  # Keep @rpath dylib IDs. Otherwise Homebrew rewrites them to absolute paths and
  # ad-hoc re-signs each dylib, which breaks the .app bundle's Developer ID seal;
  # Gatekeeper then rejects the app as damaged and offers to move it to the Trash.
  preserve_rpath

  on_macos do
    # Apple Silicon only; Intel Macs are not supported.
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/nittbit/unicam-releases/releases/download/v0.9.3/unicam-hub_0.9.3_macos-arm64.tar.gz"
      sha256 "efc5b94d645675192428e023f873eab1c411ad6a3070ed3de2f3d78c19079d84"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nittbit/unicam-releases/releases/download/v0.9.3/unicam-hub_0.9.3_linux-arm64.tar.gz"
      sha256 "cd77d2fea9686fa4311ee6414ea151cd15aa3e3de60a014493ef66161c21ec30"
    end
    on_intel do
      url "https://github.com/nittbit/unicam-releases/releases/download/v0.9.3/unicam-hub_0.9.3_linux-amd64.tar.gz"
      sha256 "d14e7df3b03187d0d0051eefe468af42f7eb6a9f143c159c46ca64f538191b40"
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
