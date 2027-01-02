class Cohomcalg < Formula
  desc "Computation of sheaf cohomologies for line bundles on toric varieties"
  homepage "https://github.com/BenjaminJurke/cohomCalg"
  url "https://github.com/BenjaminJurke/cohomCalg/archive/refs/tags/v0.60.tar.gz"
  sha256 "9a43acfd75595eaa01e3b33215776df88704339d46a11d2491f89d441ff1635a"
  license "GPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/macaulay2/tap"
    manifest_sha256 "8cfd6292df0702f30487a524fb0b707e09b3d6771d44f7b23fdefac9f7bee087"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2af74a83c07e8e4c87c7b7e628b02622f6818dcb4b81b9d60fbb2bed1b6c7fe9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f56c792ebd9ed9606f5d2cc97da8a6dab9bfbcfa4556ff3e749de05933e5d83e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8ed0381354c279d22c02cdef55d6909012d43130da7781692d8130d66eadbbe8"
    sha256 cellar: :any,                 arm64_linux:       "66da7b6b2f396def61b2e5f87722988c1a786924bc46054310d2433b0b0ff049"
    sha256 cellar: :any,                 x86_64_linux:      "b892fe44d6437caa87ef6066d328ad83a72f2103bf7ab18ab7e3b30a955b6f7a"
  end

  def install
    system "make"
    bin.install "bin/cohomcalg"
  end

  test do
    (testpath/"P2.in").write <<~EOS
      vertex x0 | GLSM: (1);
      vertex x1 | GLSM: (1);
      vertex x2 | GLSM: (1);
      srideal [x0*x1*x2];
      ambientcohom O(-3);
    EOS
    assert_match "{{0,0,1}", shell_output("#{bin}/cohomcalg --integrated --nomonomfile P2.in")
  end
end
