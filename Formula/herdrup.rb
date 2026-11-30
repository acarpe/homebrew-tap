class Herdrup < Formula
  PREVIEW_MANIFEST = "https://raw.githubusercontent.com/jerryfane/herdr/master/distribution/preview.json".freeze

  desc "Agent multiplexer (herdr fork) with remote APIs for phone and desktop clients"
  homepage "https://github.com/jerryfane/herdr"
  version "0.9.5-preview.20261130144823"
  license "Apache-2.0"

  livecheck do
    url PREVIEW_MANIFEST
    strategy :json do |json|
      built_at = json["built_at"]
      next if built_at.blank?

      "#{json["base_version"]}-preview.#{built_at.delete("-:TZ")}"
    end
  end

  depends_on :macos

  on_macos do
    on_arm do
      url "https://github.com/jerryfane/herdr/releases/download/preview-2026-11-30-53ad697a1b51/herdr-macos-aarch64"
      sha256 "2b7c317243d762be91ec75ba3d1ade6793c1a7b7818065e72b46a31f231ee20d"
    end
    on_intel do
      url "https://github.com/jerryfane/herdr/releases/download/preview-2026-11-30-53ad697a1b51/herdr-macos-x86_64"
      sha256 "77db3912140b26d267b16fa485f334bebe8b17049d2dcde989a7f032e86b2deb"
    end
  end

  conflicts_with "herdr", because: "both install a `herdr` binary"

  def install
    binary = buildpath.glob("herdr-macos-*").first
    binary.chmod 0755
    bin.install binary => "herdr"
    generate_completions_from_executable(bin/"herdr", "completion")
  end

  def caveats
    <<~EOS
      Pin this formula so a routine `brew upgrade` never swaps the binary
      under a running herdr server:
        brew pin herdrup
      Update on purpose with `brew herdrup-update`, then restart the server
      from a terminal outside herdr (this closes its agents and terminals):
        herdr server stop && herdr
      herdrup clients connect over SSH: turn on Remote Login, connect
      Tailscale on both devices, then run `herdr pair`.
    EOS
  end

  test do
    build_id = stable.url[%r{/preview-([^/]+)/}, 1]
    assert_match "preview.#{build_id}", shell_output("#{bin}/herdr --version")
  end
end
