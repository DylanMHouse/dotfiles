{ inputs, username, ... }:

{
  hjem = {
    clobberByDefault = true;
    specialArgs = { inherit inputs; };

    extraModules = [
      ./modules/apps
      ./modules/dotfiles
      ./modules/environment
      ./modules/git
      ./modules/gram
      ./modules/zen-browser
      ./modules/discord
      ./modules/khal
      ./modules/opencode
      ./modules/zathura
    ];

    users.${username} = {
      enable = true;
      user = username;
      directory = "/home/${username}";
    };
  };
}
