{ config, lib, pkgs, ... }:

let
  cfg = config.systemSettings.gaming;
in
{
  options.systemSettings.gaming.enable =
    lib.mkEnableOption "Steam, GameMode, GameScope and gaming tools";

  config = lib.mkIf cfg.enable {
    environment.sessionVariables = {
      __GL_SHADER_DISK_CACHE = "1";
      __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
      __GL_SHADER_DISK_CACHE_SIZE = "10737418240"; # 10 GiB
    };

    programs.steam = {
      enable = true;
      extest.enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      extraPackages = with pkgs; [
        libxcursor
        libxi
        libxinerama
        libxscrnsaver
        libpng
        libpulseaudio
        libvorbis
        stdenv.cc.cc.lib
        libkrb5
        keyutils
        gamemode
        hidapi
      ];
    };

    programs.gamemode.enable = true;
    programs.gamescope.enable = true;
    programs.gamescope.capSysNice = false;

    environment.systemPackages = with pkgs; [
      gamemode
      prismlauncher
      inotify-tools
      protonup-qt
    ];

    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings.General = {
        experimental = true;
        Privacy = "device";
        JustWorksRepairing = "always";
        Class = "0x000100";
        FastConnectable = true;
      };
    };

    hardware.xone.enable = true;

    boot.extraModprobeConfig = ''
      options bluetooth disable_ertm=Y
    '';

    networking.firewall = {
      allowedTCPPorts = [ 24872 ];
      allowedUDPPorts = [ 24872 ];
    };
  };
}
