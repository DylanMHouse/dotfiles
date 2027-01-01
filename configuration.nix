{
  inputs,
  pkgs,
  lib,
  username,
  hostname,
  ...
}:

{
  imports = [ ./modules/gaming ];

  systemSettings.gaming.enable = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [ "acpi_backlight=native" ];


  networking.hostName = hostname;
  networking.networkmanager.enable = true;
  hardware.enableRedistributableFirmware = true;

  nix.settings.use-xdg-base-directories = true;
  nixpkgs.config.allowUnfree = true;
  security.sudo-rs.enable = true;

  time.timeZone = "Europe/London";
  i18n.defaultLocale = "en_GB.UTF-8";
  console.keyMap = "uk";

  hardware.graphics.enable = true;

  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [
      "wheel" 
      "networkmanager"
      "libvirtd" # virt-manager without a root password
    ];
    # Login shell. Its config is config/fish/config.fish.
    shell = pkgs.fish;
  };
  programs.fish.enable = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    auto-optimise-store = true;

    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nix.optimise.automatic = true;

  programs.umbriel.enable = true;

   
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = ./config/noctalia-greeter/greeter.toml;
  };

  environment.etc."noctalia-greeter/wallpaper.jpg".source =
    ./config/noctalia-greeter/wallpaper.jpg;

  services.mullvad-vpn = {
    enable = true;
    gui.enable = true;
  };
 
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  
  programs.luciole.enable = true;
  services.gvfs.enable = true;

 
  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "no";
  };
  
  programs.ssh.startAgent = true;

  virtualisation.libvirtd.enable = true;

  virtualisation.libvirtd.qemu = {
    package = pkgs.qemu_kvm;
    swtpm.enable = true;
  };
  
  programs.virt-manager.enable = true;
  virtualisation.spiceUSBRedirection.enable = true;

  environment.systemPackages = [
    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

    services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings = {
        main = {
          capslock = "overload(control, esc)";
        };
      };
    };
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    noto-fonts
    noto-fonts-color-emoji
  ];

  # The NixOS release this machine was first installed from (the 26.11 ISO).
  # It isn't the version you run: never change it after installing. On
  # another machine, use the value from its /etc/nixos/configuration.nix.
  system.stateVersion = "26.11";
}
