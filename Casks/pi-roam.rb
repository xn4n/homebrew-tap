cask "pi-roam" do
  version "202612211633"
  sha256 "0a319881e03134740034c5c11c29ec1cf753dfe3211936a5fa3044a2031c2bdc"

  url "https://dl.earendil.com/pi-roam-mac/stable/files/Pi-Roam-#{version}.dmg"
  name "Pi Roam"
  desc "Desktop app for Pi agents"
  homepage "https://pi.dev/download"

  livecheck do
    url "https://dl.earendil.com/pi-roam-mac/stable/appcast.xml"
    strategy :sparkle, &:version
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "Pi Roam.app"

  uninstall quit: "com.earendil.pi-roam"

  zap trash: [
    "~/Library/Caches/com.earendil.pi-roam",
    "~/Library/HTTPStorages/com.earendil.pi-roam",
    "~/Library/Preferences/com.earendil.pi-roam.plist",
    "~/Library/Saved Application State/com.earendil.pi-roam.savedState",
    "~/Library/WebKit/com.earendil.pi-roam",
  ]
end
