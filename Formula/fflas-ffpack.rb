class FflasFfpack < Formula
  desc "Finite Field Linear Algebra Routines"
  homepage "https://linbox-team.github.io/fflas-ffpack/"
  url "https://github.com/linbox-team/fflas-ffpack/releases/download/v2.5.0/fflas-ffpack-2.5.0.tar.gz"
  sha256 "dafb4c0835824d28e4f823748579be6e4c8889c9570c6ce9cce1e186c3ebbb23"
  license "LGPL-2.1-or-later"
  revision 3

  head "https://github.com/linbox-team/fflas-ffpack.git", using: :git, branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/macaulay2/tap"
    sha256 cellar: :any, arm64_golden_gate: "dd9f32e2a38a9b1d7876d96d8bbfc4962f8dd3ce6781e739172f744702c865dc"
    sha256 cellar: :any, arm64_tahoe:       "d9248bab87ccccee65261cc70eedcf255d6a40ea68b7f377bfe9d96ed45898f0"
    sha256 cellar: :any, arm64_sequoia:     "5ba7a7ba3623d5e061de9cde13552f1a8dc283f2418a109f497aac25a07818bc"
    sha256 cellar: :any, arm64_sonoma:      "3116e012fa588db7b772337c3f02e211b0002525b1df8cad3973565d3fbb5a40"
    sha256 cellar: :any, sequoia:           "f428820e0e08643286c223ec822723a51fba133c387cee3e1d2e6a16e7d69fbf"
    sha256 cellar: :any, arm64_linux:       "184b79abb94005ad3a64977d1b310df05118c3106b496267985200c6cd5367e3"
    sha256 cellar: :any, x86_64_linux:      "09fe48e5d48eae7ab5878797c4875c43ec0e6f357c9250471a7e35d5966ce017"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkg-config" => :build

  depends_on "givaro"
  depends_on "gmp"
  depends_on "libomp" if OS.mac?
  depends_on "openblas" unless OS.mac?

  # Link Givaro and BLAS directly into all precompiled libraries.  Only
  # libfflas listed $(GIVARO_LIBS); libffpack, libfflas_c and libffpack_c
  # relied on reaching Givaro through it, which libtool does not propagate,
  # so libfflas_c fails to link on macOS.  Reported upstream as
  # linbox-team/fflas-ffpack#391.
  patch do
    url "https://github.com/linbox-team/fflas-ffpack/commit/9391c9422424d47d6b6d0c02a1af72fd2ee97a0f.patch?full_index=1"
    sha256 "067339896c4e99e5b47873caca5a952d28dae3068da48f9faa72697ba17ec0d3"
  end

  # Fix build w/ clang 23 (https://github.com/linbox-team/fflas-ffpack/pull/422)
  patch do
    url "https://github.com/d-torrance/fflas-ffpack/commit/50d4dd82c6e16990acfaff97ed219bd47711138e.patch?full_index=1"
    sha256 "6731fe25e1f0cdbe554489c28170f442e8ddf9192822eb4d27fbe0bbb5449104"
  end

  # Fix build w/ C++20 and libc++ (https://github.com/linbox-team/fflas-ffpack/pull/425)
  patch do
    url "https://github.com/d-torrance/fflas-ffpack/commit/9cf3bd72486349ccfcc202dd42073b08b7133984.patch?full_index=1"
    sha256 "12edf254dbda684a7aafabe1e4e88e05316c65054aaac3eccac2e86449bfb6c0"
  end

  patch :DATA

  def install
    ENV.cxx11
    if OS.mac?
      libomp = Formula["libomp"]
      ENV["OMPFLAGS"] = "-Xpreprocessor -fopenmp -I#{libomp.opt_include} -L#{libomp.opt_lib} -lomp"
    else
      ENV["OMPFLAGS"] = "-fopenmp"
    end
    ENV["CBLAS_LIBS"] = ENV["LIBS"] = OS.mac? ? "-framework Accelerate" : "-lopenblas"
    system "autoreconf", "-vif"
    system "./configure",
           "--enable-openmp",
           "--disable-dependency-tracking",
           "--disable-silent-rules",
           "--prefix=#{prefix}",
           "--enable-precompilation"
    system "make", "install"
  end

  test do
    if OS.mac?
      require "utils/linkage"
      libomp = formula_opt_lib("libomp")/"libomp.dylib"
      assert Utils.binary_linked_to_library?(lib/"libfflas.dylib", libomp), "Missing linkage to libomp!"
    end
  end
end

__END__


diff --git a/build-aux/ltmain.sh b/build-aux/ltmain.sh
index 0cb7f90..1a42a33 100644
--- a/build-aux/ltmain.sh
+++ b/build-aux/ltmain.sh
@@ -6699,6 +6699,16 @@ func_mode_link ()
     # See if our shared archives depend on static archives.
     test -n "$old_archive_from_new_cmds" && build_old_libs=yes
 
+    # make sure "-Xpreprocessor -fopenmp" is processed as one token
+    case "$@" in
+    *-Xpreprocessor\ -fopenmp*)
+      fopenmp_match="-Xpreprocessor -fopenmp"
+      ;;
+    *)
+      fopenmp_match="-fopenmp"
+      ;;
+    esac
+
     # Go through the arguments, transforming them on the way.
     while test "$#" -gt 0; do
       arg=$1
@@ -7163,7 +7173,7 @@ func_mode_link ()
 	;;
 
       -mt|-mthreads|-kthread|-Kthread|-pthread|-pthreads|--thread-safe \
-      |-threads|-fopenmp|-openmp|-mp|-xopenmp|-omp|-qsmp=*)
+      |-threads|$fopenmp_match|fopenmp=*|-openmp|-mp|-xopenmp|-omp|-qsmp=*)
 	func_append compiler_flags " $arg"
 	func_append compile_command " $arg"
 	func_append finalize_command " $arg"
@@ -7706,7 +7716,7 @@ func_mode_link ()
 	found=false
 	case $deplib in
 	-mt|-mthreads|-kthread|-Kthread|-pthread|-pthreads|--thread-safe \
-        |-threads|-fopenmp|-openmp|-mp|-xopenmp|-omp|-qsmp=*)
+        |-threads|$fopenmp_match|fopenmp=*|-openmp|-mp|-xopenmp|-omp|-qsmp=*)
 	  if test prog,link = "$linkmode,$pass"; then
 	    compile_deplibs="$deplib $compile_deplibs"
 	    finalize_deplibs="$deplib $finalize_deplibs"
