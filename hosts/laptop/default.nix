{ config, lib, pkgs, ... }:

let
  powerProfilesCtl = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl";

  # Called by GameMode when a game starts (via `gamemoderun`).
  gamemodePpdStart = pkgs.writeShellScript "gamemode-ppd-start" ''
    runtime_dir="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    mkdir -p "$runtime_dir"
    touch "$runtime_dir/gamemode-active"
    ${powerProfilesCtl} set performance >/dev/null 2>&1 || true
  '';

  # Called by GameMode when the game exits.
  gamemodePpdEnd = pkgs.writeShellScript "gamemode-ppd-end" ''
    runtime_dir="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    rm -f "$runtime_dir/gamemode-active"
    ${powerProfileAuto}
  '';

  # Non-gaming profile: balanced on AC, power-saver on battery.
  # Skip while a GameMode session is active so performance is preserved.
  powerProfileAuto = pkgs.writeShellScript "power-profile-auto" ''
    for marker in /run/user/*/gamemode-active; do
      if [ -e "$marker" ]; then
        exit 0
      fi
    done

    profile="balanced"
    seen_adapter=0
    for online in /sys/class/power_supply/*/online; do
      [ -r "$online" ] || continue
      seen_adapter=1
      if [ "$(cat "$online")" = "1" ]; then
        profile="balanced"
        break
      fi
      profile="power-saver"
    done

    # No AC adapter sysfs entry (for example, tested on a desktop): keep balanced.
    if [ "$seen_adapter" = "0" ]; then
      profile="balanced"
    fi

    ${powerProfilesCtl} set "$profile" >/dev/null 2>&1 || true
  '';
in
{
  imports = [
    ../../configuration.nix
    ./hardware-configuration.nix
  ];

  nixpkgs.config.allowUnfreePackages = [
    "nvidia-x11"
    "nvidia-settings"
    "nvidia-kernel-modules"
  ];

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia.open = true;

  # RAM pressure mitigation for the 16 GB laptop.
  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
  };
  boot.kernel.sysctl."vm.swappiness" = 100;

  # systemd-oomd is enabled by default but only acts on slices marked for it.
  systemd.oomd = {
    enable = true;
    enableUserSlices = true;
  };

  
  services.power-profiles-daemon.enable = true;

  # Switch to performance while a GameMode-launched game runs, then return
  # to a battery-friendly profile when it exits.
  programs.gamemode.settings.custom = {
    start = "${gamemodePpdStart}";
    end = "${gamemodePpdEnd}";
  };

  # Keep the non-gaming profile in sync when AC is plugged/unplugged.
  systemd.services.power-profile-auto = {
    description = "Set Power Profiles Daemon profile from AC state";
    wantedBy = [ "multi-user.target" ];
    wants = [ "power-profiles-daemon.service" ];
    after = [ "power-profiles-daemon.service" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${powerProfileAuto}";
    };
  };

  services.udev.extraRules = ''
    SUBSYSTEM=="power_supply", ACTION=="change", RUN+="${config.systemd.package}/bin/systemctl --no-block start power-profile-auto.service"
  '';
}
