class Mrkdwn < Formula
  desc "Minimal Markdown viewer for macOS with Quick Look preview (Mermaid, KaTeX)"
  homepage "https://github.com/zebroc/mrkdwn"
  # The repository is private: fetch over SSH so the user's GitHub key is used.
  url "git@github.com:zebroc/mrkdwn.git",
      using:    :git,
      tag:      "v1.0.1",
      revision: "73fb3e1663c116c13e6d36c12b4958b315c7adab"
  head "git@github.com:zebroc/mrkdwn.git", using: :git, branch: "main"

  depends_on xcode: ["15.0", :build]
  depends_on "xcodegen" => :build
  depends_on macos: :sonoma

  def install
    system "xcodegen", "generate"
    # Ad-hoc signed so that no Apple developer certificate is needed.
    xcodebuild "-project", "mrkdwn.xcodeproj",
               "-scheme", "mrkdwn",
               "-configuration", "Release",
               "-derivedDataPath", "build",
               "CODE_SIGN_IDENTITY=-",
               "CODE_SIGN_STYLE=Manual",
               "DEVELOPMENT_TEAM=",
               "ENABLE_HARDENED_RUNTIME=NO",
               "build"
    prefix.install "build/Build/Products/Release/mrkdwn.app"
  end

  def caveats
    <<~EOS
      Copy the app to /Applications and start it once so that macOS
      registers the Quick Look extension:

        ditto #{opt_prefix}/mrkdwn.app /Applications/mrkdwn.app
        open /Applications/mrkdwn.app

      Make it the default app for Markdown files via the menu
      "mrkdwn > Als Standard-App für Markdown festlegen".
    EOS
  end

  test do
    app = prefix/"mrkdwn.app"
    assert_path_exists app/"Contents/MacOS/mrkdwn"
    assert_path_exists app/"Contents/PlugIns/MarkdownPreview.appex"
    assert_path_exists app/"Contents/Resources/Web/render.js"
  end
end
