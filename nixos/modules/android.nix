{ config, pkgs, ... }:

let
  unstable = import <nixos-unstable> { config = { allowUnfree = true; }; };
in
{
  # Android app development (Run n' Hang): Android Studio + JDK.
  #
  # The Android SDK is not managed by Nix: Android Studio's setup wizard installs it into
  # ~/Android/Sdk, which stays writable so Gradle and Studio can add platforms/build-tools on
  # demand. The SDK's prebuilt Linux binaries (aapt2, adb, ...) run through nix-ld (enabled in
  # common.nix; its built-in default libraries cover them).
  # adb: fish puts ~/Android/Sdk/platform-tools first in PATH, so the terminal and Studio use the
  # same adb version (two different adb versions keep killing each other's server).
  # USB debugging needs no udev rules: systemd 258+ grants the logged-in user access (uaccess).
  environment.systemPackages = [
    # unstable: the newest Android Gradle Plugin needs a recent Studio (stable lags behind)
    unstable.android-studio
  ];

  # JDK for running ./gradlew from a terminal; also sets JAVA_HOME. AGP needs 17+, 21 is LTS.
  programs.java = {
    enable = true;
    package = pkgs.jdk21;
  };

  # Where Gradle, sdkmanager and Studio look for the SDK
  environment.sessionVariables.ANDROID_HOME = "$HOME/Android/Sdk";
}
