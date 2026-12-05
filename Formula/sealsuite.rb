# frozen_string_literal: true

# Installs the SealSuite CLI and defines its user-level SOCKS5 service.
class Sealsuite < Formula
  desc "VPN client with userspace SOCKS5 mode"
  homepage "https://github.com/ora302/homebrew-sealsuite"
  url "https://github.com/ora302/homebrew-sealsuite/releases/download/v1.10.0/SealSuite-CLI-v1.10.0-macos-arm64.tar.xz"
  sha256 "a872286a39421f74e93e2dde4f4fade950802e8cf80688bbd414f857f9f8816b"

  # PyInstaller's onedir bundle uses @rpath IDs for its bundled dylibs.
  # Let Homebrew preserve them instead of rewriting IDs inside libwg.dylib,
  # whose Go linker output has no spare Mach-O header padding.
  depends_on arch: :arm64
  depends_on :macos

  preserve_rpath

  def install
    libexec.install "SealSuite"
    bin.install_symlink libexec/"SealSuite/SealSuite"
    (etc/"sealsuite").install "config.json" => "config.json.release-example"
    (buildpath/"config.json.example").write <<~JSON
      {
        "company_name": "company code name",
        "username": "your_name",
        "password": "your_pass",
        "platform": "ldap",
        "socks5_listen": "127.0.0.1:1080"
      }
    JSON
    (etc/"sealsuite").install "config.json.example"
  end

  def caveats
    <<~EOS
      Create the active SOCKS5 configuration:
        cp #{etc}/sealsuite/config.json.example #{etc}/sealsuite/config.json
        chmod 600 #{etc}/sealsuite/config.json

      Complete interactive authentication once:
        #{bin}/SealSuite #{etc}/sealsuite/config.json

      Then start the user service:
        brew services start sealsuite

      Logs:
        #{var}/log/sealsuite.log
        #{var}/log/sealsuite-error.log
    EOS
  end

  service do
    run [opt_bin/"SealSuite", etc/"sealsuite/config.json"]
    environment_variables CORPLINK_LOG_STREAM: "stdout"
    keep_alive true
    log_path var/"log/sealsuite.log"
    error_log_path var/"log/sealsuite-error.log"
  end

  test do
    assert_match "Path to config file", shell_output("#{bin}/SealSuite --help")
    assert_path_exists etc/"sealsuite/config.json.example"
  end
end
