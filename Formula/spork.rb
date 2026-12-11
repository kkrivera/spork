class Spork < Formula
  desc "Manage git-worktree-based workspaces spanning multiple independent repos"
  homepage "https://github.com/kkrivera/spork"
  version "1.4.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/kkrivera/spork/releases/download/v1.4.0/spork-1.4.0-darwin-arm64.tar.gz"
      sha256 "cb9f6103a30c80bedc253a0298229ee260d9a8c8fa47cfee9cba2868baa2a9d4"

      resource "spork-mcp" do
        url "https://github.com/kkrivera/spork/releases/download/v1.4.0/spork-mcp-1.4.0-darwin-arm64.tar.gz"
        sha256 "5cc085d66abc89171aad3020e194d7805b9e905b616aa75c3fac2a9cc71c7a96"
      end
    end
    on_intel do
      url "https://github.com/kkrivera/spork/releases/download/v1.4.0/spork-1.4.0-darwin-x64.tar.gz"
      sha256 "cdd001cc298235da64d819d266e6dd0e08096ec816025339e5d0e01c23cbadc8"

      resource "spork-mcp" do
        url "https://github.com/kkrivera/spork/releases/download/v1.4.0/spork-mcp-1.4.0-darwin-x64.tar.gz"
        sha256 "4d4c5d3268887ad3242e5610f97f062119f4ac13a93ddde707d7c0b0df3e27ac"
      end
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/kkrivera/spork/releases/download/v1.4.0/spork-1.4.0-linux-x64.tar.gz"
      sha256 "e4819b26726158f5687d122cfcb87b32752d6400413337d39a81c0d6c600fdd9"

      resource "spork-mcp" do
        url "https://github.com/kkrivera/spork/releases/download/v1.4.0/spork-mcp-1.4.0-linux-x64.tar.gz"
        sha256 "98b7bd34e58ffa2927670901fe648bad4f739a29a3064ca30ca8e06ac446996b"
      end
    end
  end

  # spork-mcp ships alongside spork (same release, same version) so one
  # `brew upgrade spork` keeps both current; it's the MCP server an agent
  # launches, e.g. `claude mcp add spork -- "$(brew --prefix)/bin/spork-mcp"`.
  def install
    bin.install "spork"
    resource("spork-mcp").stage { bin.install "spork-mcp" }

    # fish loads functions from vendor_functions.d the first time they're
    # called, so fish users get the shell integration (Terminal changes the
    # current shell's folder) with no setup. zsh and bash need a line in
    # their startup file instead, which spork offers to add.
    (share/"fish/vendor_functions.d/spork.fish").write Utils.safe_popen_read(bin/"spork", "shell-init", "fish")
  end

  test do
    assert_match "Manage git-worktree-based workspaces", shell_output("#{bin}/spork --help")
    # spork-mcp is a stdio server that waits for a client, so just check it was installed.
    assert_predicate bin/"spork-mcp", :executable?
    assert_match "function spork", (share/"fish/vendor_functions.d/spork.fish").read
  end
end
