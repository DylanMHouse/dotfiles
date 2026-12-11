# Options: https://search.nixos.org/options
{
  pkgs,
  username,
  hostname,
  ...
}:

{

  imports = [ ./hardware-configuration.nix ];

  # Boot loader, for the VM, which boots legacy BIOS. On a UEFI machine (the
  # laptop) delete these three lines and uncomment the two systemd-boot ones.
  
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [ "acpi_backlight=native" ];


  networking.hostName = hostname;
  networking.networkmanager.enable = true;
  hardware.enableRedistributableFirmware = true;

  time.timeZone = "Europe/London";
  i18n.defaultLocale = "en_GB.UTF-8";
  console.keyMap = "uk";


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
  
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

 
  programs.umbriel.enable = true;

 
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings.keyboard.layout = "gb";
  };

  # Lets Umbriel start on a VM display without 3D acceleration, drawing in
  # software (slow, may flicker). Where a real GPU is found it has no effect,
  # so it's harmless on the laptop; delete it once the VM has 3D.
  environment.sessionVariables.WLR_RENDERER_ALLOW_SOFTWARE = "1";

 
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

  environment.systemPackages = with pkgs; [
    kitty
    git
    joplin-desktop
    tmux
    helix
    wineWow64Packages.stable
    (pkgs.callPackage ./bham-vpn/package.nix { })
    (pkgs.callPackage ./mlux/package.nix { })
  ];

  # Floorp browser. nixpkgs dropped it in November 2026, so it's the official,
  # verified Flathub build, installed by nix-flatpak on rebuild/boot and
  # updated daily. Open it from the Noctalia launcher.
  services.flatpak = {
    enable = true;
    # Flathub app IDs; add more here.
    packages = [ "one.ablaze.floorp" ];
    update.auto = {
      enable = true;
      onCalendar = "daily";
    };
  };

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
