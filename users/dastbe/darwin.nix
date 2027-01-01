{
  lib,
  pkgs,
  currentSystemUser,
  ...
}:

{
  fonts.packages = with pkgs; [
    recursive
    nerd-fonts.fira-code
    nerd-fonts.jetbrains-mono
  ];

  homebrew = {
    enable = true;

    # Make this list authoritative: casks removed here get uninstalled on the
    # next switch. ("zap" would also delete app data; "uninstall" keeps it.)
    onActivation.cleanup = "uninstall";

    taps = [
      "anomalyco/tap"
    ];

    casks = [
      "1password"
      "claude"
      "claude-code"
      "discord"
      "gamehub"
      "ghostty"
      "google-chrome"
      "granola"
      "anomalyco/tap/hex"
      "linear"
      "slack"
      "steam"
      "tailscale-app"
      "zed"
    ];
  };

  # claude-code and the 1Password CLI are unfree.
  nixpkgs.config.allowUnfree = true;

  # Installs `op` at /usr/local/bin/op, the only path the 1Password app
  # integration trusts.
  programs._1password.enable = true;

  security.pam.services.sudo_local.touchIdAuth = true;

  system.keyboard = {
    enableKeyMapping = true;
    remapCapsLockToControl = true;
  };

  system.activationScripts.postActivation.text =
    let
      user = currentSystemUser;
      asUser = ''launchctl asuser "$(id -u -- ${user})" sudo --user=${user} --'';

      # A symbolic hotkey's parameters are (ASCII code, virtual key code,
      # modifier flags). ctrl+shift is 0x20000 | 0x40000; 65535 means no
      # ASCII code, and 8650752 is ctrl plus the arrow keys' function-key flag.
      hotkey = enabled: ascii: keyCode: modifiers: ''
        <dict>
          <key>enabled</key><${lib.boolToString enabled}/>
          <key>value</key><dict>
            <key>type</key><string>standard</string>
            <key>parameters</key><array>
              <integer>${toString ascii}</integer>
              <integer>${toString keyCode}</integer>
              <integer>${toString modifiers}</integer>
            </array>
          </dict>
        </dict>
      '';
    in
    ''
      # Mission Control: ctrl+shift+- moves a space left (79), ctrl+shift+=
      # (i.e. ctrl+shift++) a space right (81), and ctrl+up (Mission Control,
      # 32) and ctrl+down (application windows, 33) are off. -dict-add merges
      # these in; system.defaults.CustomUserPreferences would replace every
      # other symbolic hotkey.
      ${asUser} defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys \
        -dict-add \
        79 '${hotkey true 45 27 393216}' \
        81 '${hotkey true 61 24 393216}' \
        32 '${hotkey false 65535 126 8650752}' \
        33 '${hotkey false 65535 125 8650752}'
      ${asUser} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u

      # Rex has no Homebrew cask. Install it once from the preview DMG; it
      # keeps itself up to date with Sparkle, so leave existing installs alone.
      if [ ! -d /Applications/Rex.app ]; then
        echo >&2 "installing Rex..."
        rex_tmp=$(mktemp -d)
        if curl -fsSL -o "$rex_tmp/rex.dmg" https://blob.superlogical.com/download/rex-app/preview/latest.dmg \
          && hdiutil attach -nobrowse -readonly -mountpoint "$rex_tmp/mnt" "$rex_tmp/rex.dmg" >/dev/null; then
          ditto "$rex_tmp/mnt/Rex.app" /Applications/Rex.app
          # Owned by the user so Sparkle can update it without admin rights.
          chown -R ${user}:staff /Applications/Rex.app
          hdiutil detach "$rex_tmp/mnt" >/dev/null
        else
          echo >&2 "warning: failed to install Rex"
        fi
        rm -rf "$rex_tmp"
      fi
    '';

  users.users.${currentSystemUser}.home = "/Users/${currentSystemUser}";
}
