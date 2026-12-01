class Macaulay2Common < Formula
  desc "Software system for algebraic geometry research"
  homepage "http://macaulay2.com"
  # nothing from the M2-emacs repository is actually used,
  # but brew requires at least one url, so I gave it one.
  url "https://github.com/Macaulay2/M2-emacs.git", using: :git, revision: "aeac7105993337648eae572d2f8fbec3d4aeeaca"
  version "1.26.11"
  license any_of: ["GPL-2.0-only", "GPL-3.0-only"]

  bottle do
    root_url "https://ghcr.io/v2/macaulay2/tap"
    manifest_sha256 "6a9e69a3a44863523ce4007dc8be6e12dc1e85fa32ea0e47fefcd7b40296ab16"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2626de770ff9253c9293474bda3dd65ef5bb28b8bff2ad0425f39c0d86c66a71"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6a8149a1c2891a451bbdd3eac50fb64a0cce0c1b7cb1d030a4d26696781bdfcd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9a1c6e349b1ef83436517a068a1b093bba1809635d737c0991a7bb097c5e5e12"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1fde52006ad55e713e10d7517125e4b95550ca39f12df0dcc5576db3356f59e5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "06228fa048799d31095d2de26ac0de29452a32147648ea0bf21cc91066037f9b"
  end

  keg_only "it only installs documentation for macaulay2/tap/M2"

  resource "v1.26.11" do
    url "https://ghcr.io/v2/macaulay2/tap/macaulay2/blobs/sha256:709535d7988a94d054aa92ca168509402461d596f177330e4b5a3aa3efc5e46e",
        header: "Authorization: Bearer QQ=="
    sha256 "709535d7988a94d054aa92ca168509402461d596f177330e4b5a3aa3efc5e46e"
  end

  def install
    resource("v1.26.11").stage buildpath
    mv buildpath/"1.26.11/share", prefix
    mv buildpath/"1.26.11/lib",   prefix
    rm_r share/"emacs"
  end

  post_install_steps do
    if_path_exists "{{HOMEBREW_PREFIX}}/opt/macaulay2" do
      copy "share", "{{HOMEBREW_PREFIX}}/opt/macaulay2", recursive: true
      copy "lib", "{{HOMEBREW_PREFIX}}/opt/macaulay2", recursive: true
    end
    unless_path_exists "{{HOMEBREW_PREFIX}}/opt/macaulay2" do
      warn <<~EOS
        No version of Macaulay2 was found; run:
          brew install macaulay2 --HEAD
        to build Macaulay2 from source, then add the common documentation files with:
          brew postinstall macaulay2-common
      EOS
    end
  end

  test do
    system "true"
  end
end
