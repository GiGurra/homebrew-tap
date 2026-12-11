class OhShitMeeting < Formula
  desc "Obnoxious, hard-to-miss alerts before your calendar meetings start"
  homepage "https://github.com/GiGurra/oh-shit-meeting"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/GiGurra/oh-shit-meeting/releases/download/v0.0.33/oh-shit-meeting_darwin_arm64_v8.0.tar.gz"
      sha256 "9cfb86a1db26dadae5345cf80e51ed3d3b0c200158817b7b6ff7dc713c9622bf"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/GiGurra/oh-shit-meeting/releases/download/v0.0.33/oh-shit-meeting_linux_amd64_v1.tar.gz"
      sha256 "fdee0308eec2c29286e31107448c1905d9be94c2fb8472fdca21be9d64a04f10"
    end
    on_arm do
      url "https://github.com/GiGurra/oh-shit-meeting/releases/download/v0.0.33/oh-shit-meeting_linux_arm64_v8.0.tar.gz"
      sha256 "004a423279aa2475bad76cdec62170ea8651702fd9281551f90f684210a78d65"
    end
  end

  def install
    # Release archives do not preserve the executable bit.
    chmod 0755, "oh-shit-meeting"
    bin.install "oh-shit-meeting"

    # POSIX sh launcher: start detached, append output to a known log file.
    (bin/"oh-shit-meeting-bg").write <<~SH
      #!/bin/sh
      # Start oh-shit-meeting in the background, detached from this terminal.
      # Arguments are passed through, e.g.: oh-shit-meeting-bg --fullscreen
      # Log file: $OH_SHIT_MEETING_LOG (default: ~/.oh-shit-meeting.log)
      log="${OH_SHIT_MEETING_LOG:-$HOME/.oh-shit-meeting.log}"
      if pgrep -x oh-shit-meeting >/dev/null 2>&1; then
        echo "oh-shit-meeting is already running (stop it with: pkill -x oh-shit-meeting)" >&2
        exit 1
      fi
      nohup "#{opt_bin}/oh-shit-meeting" "$@" >>"$log" 2>&1 </dev/null &
      echo "oh-shit-meeting started (pid $!), logging to $log"
    SH
    chmod 0755, bin/"oh-shit-meeting-bg"
  end

  def caveats
    <<~EOS
      Start it in the background (detached, any shell), logging to ~/.oh-shit-meeting.log:
        oh-shit-meeting-bg --fullscreen

      Override the log location with OH_SHIT_MEETING_LOG. Stop it with:
        pkill -x oh-shit-meeting

      On Linux, ALSA (libasound2) must be installed for sound.
    EOS
  end

  test do
    assert_match "Monitors your calendar", shell_output("#{bin}/oh-shit-meeting --help")
    assert_predicate bin/"oh-shit-meeting-bg", :executable?
  end
end
