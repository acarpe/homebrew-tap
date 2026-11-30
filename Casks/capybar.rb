cask "capybar" do
  version "0.6.3"
  sha256 "0d420a8ab5dcbb8b6112698d4ac77eb330b0261074aeb9e15ffbfffca8f664ca"

  url "https://github.com/stepn1k/CapyBar/releases/download/v#{version}/CapyBar.zip"
  name "CapyBar"
  desc "Menu bar manager that hides icons, including ones behind the notch"
  homepage "https://github.com/stepn1k/CapyBar"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :golden_gate

  app "CapyBar.app"

  uninstall quit: "app.capybar.CapyBar"

  zap trash: [
    "~/Library/Caches/app.capybar.CapyBar",
    "~/Library/HTTPStorages/app.capybar.CapyBar",
    "~/Library/Preferences/app.capybar.CapyBar.plist",
  ]
end
