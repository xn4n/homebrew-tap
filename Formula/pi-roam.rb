class PiRoam < Formula
  desc "Server and CLI with bundled Node.js and machine agent"
  homepage "https://pi.dev/download"
  url "https://dl.earendil.com/pi-roam/stable/files/pi-roam-202612211633.tar.gz"
  sha256 "2cdf2cf46eb96694ec51419f9534ada349438ea649ede76ee091a9e57dd31c22"
  license "MIT"

  livecheck do
    url "https://dl.earendil.com/pi-roam/stable/manifest.json"
    strategy :json do |json|
      json["build"]
    end
  end

  resource "node" do
    on_macos do
      on_arm do
        url "https://dl.earendil.com/pi-roam/stable/files/node-v26.15.1-esbuild-0.28.2-darwin-arm64.tar.gz"
        sha256 "42f33f7c3db43bfa3ecfa3e9e00bfe797f5c53540da1ac74ed4311bc1f696c79"
      end
      on_intel do
        url "https://dl.earendil.com/pi-roam/stable/files/node-v26.15.1-esbuild-0.28.2-darwin-x64.tar.gz"
        sha256 "8012dc6af48462c400126b5ff8372e9a4454f7aa5f201c34793ca6cc5bec5cc9"
      end
    end
    on_linux do
      on_arm do
        url "https://dl.earendil.com/pi-roam/stable/files/node-v26.15.1-esbuild-0.28.2-linux-arm64-atomic-8af50749802af8f85daf9e88.tar.gz"
        sha256 "8af50749802af8f85daf9e88fdbd0e219e5ea1ceb3421cddac8eb9a8c5c0a277"
      end
      on_intel do
        url "https://dl.earendil.com/pi-roam/stable/files/node-v26.15.1-esbuild-0.28.2-linux-x64-atomic-5d56a4356945d72d0279f4c3.tar.gz"
        sha256 "5d56a4356945d72d0279f4c3639103a393dd7d19750bddb0033239e29a54c8bf"
      end
    end
  end

  resource "pi-env" do
    on_macos do
      on_arm do
        url "https://dl.earendil.com/pi-roam/stable/files/pi-env-1.10.0-build.202612211633-darwin-arm64.tar.gz"
        sha256 "682ea11d6e799d389d706edb47d33636fdc820f2334cc593247db7b533fc8458"
      end
      on_intel do
        url "https://dl.earendil.com/pi-roam/stable/files/pi-env-1.10.0-build.202612211633-darwin-x64.tar.gz"
        sha256 "5a67de996022a608f9e6e4fdc2cc8348ea4682da6af1a00e18bc8857f29d091f"
      end
    end
    on_linux do
      on_arm do
        url "https://dl.earendil.com/pi-roam/stable/files/pi-env-1.10.0-build.202612211633-linux-arm64.tar.gz"
        sha256 "3765ea2b809c84727bfda0be1ffa6889f84796537063ed48994096a83bbd596d"
      end
      on_intel do
        url "https://dl.earendil.com/pi-roam/stable/files/pi-env-1.10.0-build.202612211633-linux-x64.tar.gz"
        sha256 "e2b0001a9c69326fdc62dcfbbf41bd8147928091185263be1d7495d945791b5b"
      end
    end
  end

  def install
    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "x64"

    # The layout of upstream's installer: bin/pi-roam runs node/bin/node, and
    # the server looks for its machine agent under pi-env/.
    libexec.install Dir["*"]
    resource("node").stage { (libexec/"node").install Dir["*"] }
    resource("pi-env").stage { (libexec/"pi-env/pi-env-#{os}-#{arch}").install "pi-env" }
    bin.install_symlink libexec/"bin/pi-roam"
  end

  def caveats
    <<~EOS
      `pi-roam plugin install` and `plugin update` fetch code outside this tap.
      Enrolling the device with Radius copies pi-env into the user's data
      directory; uninstalling this formula leaves that copy in place.
    EOS
  end

  service do
    run [opt_bin/"pi-roam", "server"]
    keep_alive true
    log_path var/"log/pi-roam.log"
    error_log_path var/"log/pi-roam.log"
  end

  test do
    system bin/"pi-roam", "--help"
    system libexec/"node/bin/node", "--version"
  end
end
