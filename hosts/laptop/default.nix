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
}
