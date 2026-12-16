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
    manifest_sha256 "f5c4488eabb75f0246d7d0905ad8b01d4a78b253da0fe10e35bed66a3555f270"
    sha256 cellar: :any, arm64_golden_gate: "0039aae1b3024cacfd046169ef67fefa65ae9041d436907b32263b5c1b13a615"
    sha256 cellar: :any, arm64_tahoe:       "462e807d2cc1d071d0cb39a46586b6391e776ed2e19fdb44a1811985e0859687"
    sha256 cellar: :any, arm64_sequoia:     "d6fff8f4416b5cdd670a1ba64d58e560f0f8210f44716a26f90da958ae7d2c89"
    sha256 cellar: :any, arm64_linux:       "1090afba44e9f863e983fbea35c87535c08775198b97b9a8b2a538ec54351bc0"
    sha256 cellar: :any, x86_64_linux:      "6bdaf05ec862ed3f120185f2a5240f474adbeb5c3e427a475ea18f88bd29da1e"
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
