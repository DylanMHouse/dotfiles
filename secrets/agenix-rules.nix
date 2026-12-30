let
  # User keys (public halves) allowed to edit and decrypt secrets.
  personal = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOttYsnLogwFobRVbEoZ34V3HNsWmHYgCoc0/LrCxSu6";
  bioinformatics = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICci4YJLZFPogqT5hulTTpFmFJSHyDEY8GS7i/f8ZEXz";

  users = [ personal bioinformatics ];

  # Host key: /etc/ssh/ssh_host_ed25519_key.pub
  desktop = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMIdwPbeBZrRhiLW14e448zM2aFD7h7ORMaWq/QLzIe3";

  # TODO: Add the laptop's host key from /etc/ssh/ssh_host_ed25519_key.pub,
  # then add it to the systems list below.
  # laptop = "ssh-ed25519 ...";

  systems = [ desktop ];
in
{
  # Declare secrets here, for example:
  #
  # "example.age".publicKeys = users ++ systems;
  #
  # From this directory, create or edit them with:
  #   agenix -e example.age
}
