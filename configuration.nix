# Options: https://search.nixos.org/options
{
  pkgs,
  lib,
  username,
  hostname,
  ...
}:

{

  imports = [ ./hardware-configuration.nix ];

 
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


  nixpkgs.config.allowUnfreePredicate = pkg:
  builtins.elem (lib.getName pkg) [ "steam" "steam-unwrapped" ];

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;   # optional, for Remote Play
  };
 
  programs.umbriel.enable = true;

  programs.helium = {
    enable = true;

    flags = [
      "--disable-gpu"
      "--ozone-platform-hint=auto"
    ];

    policies = {
      "BrowserSignin" = 0;
      "PasswordManagerEnabled" = false;
      "SyncDisabled" = true;
      "SpellcheckEnabled" = true;
      "SpellcheckLanguage" = [ "en-GB" ];
      "DefaultSearchProviderSearchURL" = "https://kagi.com/search?q={searchTerms}";
      "ExtensionInstallForcelist" = [      # Pre-install extensions
        "cjpalhdlnbpafiamejdnhcphjbkeiagm" # ublock
        "aeblfdkhhhdcdjpifhhbdiojplfjncoa" # 1Password
        "cdglnehniifkbagbbombnjghhcihifij" # Kagi Search
        "eimadpbcbfnmbkopoojfekhnkhdbieeh" # Dark Reader
        "clngdbkpkpeebahjckkjfobafhncgmne" # Stylus
        
        "hjkogpcplmlmocgdpcfalkjagnbeonoc" # D&D Custom
      ];
    };
  };
 
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings.keyboard.layout = "gb";
  };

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

  environment.systemPackages = with pkgs; [
    kitty
    tor-browser
    git
    tmux
    helix
    snakefmt
    wineWow64Packages.stable
    euro-office-desktopeditors
    (pkgs.callPackage ./modules/bham-vpn/package.nix { })
    (pkgs.callPackage ./modules/mlux/package.nix { })
    (pkgs.callPackage ./modules/nextflow-ls/package.nix { })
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
