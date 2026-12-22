{ lib, session, ... }:
{
  imports = [
    ./noctalia-greeter.nix
  ];

  programs.hyprland.enable = lib.mkIf (session == "hyprland") true;

  # Hyprland has no Secret Service provider of its own, so use GNOME
  # Keyring (see the umbriel session for the rationale). pam_gnome_keyring
  # unlocks the keyring with the login password.
  services.gnome.gnome-keyring.enable = lib.mkIf (session == "hyprland") true;

  # gnome-keyring ships the Secret portal backend.
  xdg.portal.config.hyprland.default = lib.mkIf (session == "hyprland") [
    "hyprland"
    "gtk"
    "gnome-keyring"
  ];
}
