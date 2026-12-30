let
  personal = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOttYsnLogwFobRVbEoZ34V3HNsWmHYgCoc0/LrCxSu6";
  bioinformatics = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICci4YJLZFPogqT5hulTTpFmFJSHyDEY8GS7i/f8ZEXz";

  users = [ personal bioinformatics ];

  
  desktop = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMIdwPbeBZrRhiLW14e448zM2aFD7h7ORMaWq/QLzIe3";

  laptop = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPujf+AtmEM819DIgHEyrZg4AhFVeAb5NF9BzVielh1E";

  systems = [
    desktop
    laptop
  ];
in
{
  # Declare secrets here, for example:
  #
  # "example.age".publicKeys = users ++ systems;
  #
  # From this directory, create or edit them with:
  #   agenix -e example.age
}
