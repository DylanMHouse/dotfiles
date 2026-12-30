# TODO: Replace this placeholder with the laptop's hardware-configuration.nix,
# generated on the laptop (usually /etc/nixos/hardware-configuration.nix).
{ lib, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [ ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ ];
  boot.extraModulePackages = [ ];

  # TODO: Replace with the laptop's actual root filesystem entry.
  fileSystems."/" = {
    device = "/dev/disk/by-uuid/REPLACE_WITH_LAPTOP_ROOT_UUID";
    fsType = "ext4";
  };

  swapDevices = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  warnings = [
    "hosts/laptop/hardware-configuration.nix is still a placeholder. Replace it with the laptop's generated hardware configuration."
  ];
}
