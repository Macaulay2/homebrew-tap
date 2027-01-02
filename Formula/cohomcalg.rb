class Cohomcalg < Formula
  desc "Computation of sheaf cohomologies for line bundles on toric varieties"
  homepage "https://github.com/BenjaminJurke/cohomCalg"
  url "https://github.com/BenjaminJurke/cohomCalg/archive/refs/tags/v0.60.tar.gz"
  sha256 "9a43acfd75595eaa01e3b33215776df88704339d46a11d2491f89d441ff1635a"
  license "GPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/macaulay2/tap"
    manifest_sha256 "7553b9805cb6987ffb44a8d02871e42100c18d2f29bd671df39aa3ae9bef50a3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4654eb2508beb0cd728a720d9531868dbafbb4b0b4c40932a3d04f25836da46e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "87323d875803976d563a5b078e0ed457926733d50b037e2e1495fcdf7dec8166"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1737940d994698a711d85f5efd642ab9997d4ef161ed9d064328bdab666322a0"
    sha256 cellar: :any,                 arm64_linux:       "802495b456cd4c745c0d8d3c91ca2d997e26e18cadf8b3ea4bfa97c1e2e8db2d"
    sha256 cellar: :any,                 x86_64_linux:      "c40dd54303d48f8d9db31034bfff349cd0d91ad243b5911afebc4749a949d320"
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
