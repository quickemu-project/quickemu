class Quickemu < Formula
  desc "Quickly create and run optimised Windows, macOS and Linux virtual machines"
  homepage "https://quickemu.wimpys.world/"
  license "MIT"

  depends_on :macos
  depends_on "bash"
  depends_on "cabextract"
  depends_on "cdrtools"
  depends_on "coreutils"
  depends_on "gnu-sed"
  depends_on "grep"
  depends_on "jq"
  depends_on "mtools"
  depends_on "python@3.14"
  depends_on "qemu"
  depends_on "socat"
  depends_on "swtpm"
  depends_on "wimlib"
  depends_on "zsync"

  def install
    libexec.install "quickemu", "quickget", "quickreport", "chunkcheck"
    path_entries = [
      Formula["bash"].opt_bin,
      Formula["coreutils"].opt_libexec/"gnubin",
      Formula["gnu-sed"].opt_libexec/"gnubin",
      Formula["grep"].opt_libexec/"gnubin",
      Formula["cabextract"].opt_bin,
      Formula["cdrtools"].opt_bin,
      Formula["jq"].opt_bin,
      Formula["mtools"].opt_bin,
      Formula["python@3.14"].opt_libexec/"bin",
      Formula["qemu"].opt_bin,
      Formula["socat"].opt_bin,
      Formula["swtpm"].opt_bin,
      Formula["wimlib"].opt_bin,
      Formula["zsync"].opt_bin,
      opt_bin,
    ]
    %w[quickemu quickget quickreport chunkcheck].each do |script|
      bin.write_env_script libexec/script, PATH: "#{path_entries.join(":")}:${PATH}"
    end
    man1.install "docs/quickemu.1", "docs/quickget.1"
    man5.install "docs/quickemu_conf.5"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/quickemu --version")
    assert_match version.to_s, shell_output("#{bin}/quickget --version")
    assert_match "usage: chunkcheck", shell_output("#{bin}/chunkcheck --help")
  end
end
