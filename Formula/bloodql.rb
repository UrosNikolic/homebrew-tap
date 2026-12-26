class Bloodql < Formula
  desc "Fastest open source database GUI"
  homepage "https://bloodql.com"
  url "https://bloodql.com/releases/0.9.15/BloodQL-macos-arm64.zip"
  version "0.9.15"
  sha256 "50a5e8329e201d506b33d680a8e086bbcf7321024761ec521d8570d20ddd6192"
  license "MIT"

  livecheck do
    url "https://bloodql.com/releases/latest.json"
    regex(/"version":\s*"([^"]+)"/i)
  end

  depends_on arch: :arm64
  depends_on :macos

  on_macos do
    depends_on macos: :sequoia
  end

  def install
    # Homebrew steps into the only folder of an archive, which is the app itself.
    app = prefix/"BloodQL.app"
    app.install Dir["*"]
    # This word tells the app that Homebrew brings new versions. The seal of the app has to follow.
    (app/"Contents/Resources/package.txt").atomic_write "manager\n"
    system "codesign", "--force", "--deep", "--sign", "-", app
    (bin/"bloodql").write <<~SH
      #!/bin/sh
      if [ $# = 0 ]; then exec open "#{opt_prefix}/BloodQL.app"; fi
      exec "#{opt_prefix}/BloodQL.app/Contents/MacOS/BloodQL" "$@"
    SH
  end

  def caveats
    <<~TEXT
      Type bloodql to open it. This puts it into Applications as well
        ln -sfn #{opt_prefix}/BloodQL.app /Applications/BloodQL.app
    TEXT
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bloodql --version")
  end
end
