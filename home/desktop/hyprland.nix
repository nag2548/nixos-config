{ lib, ... }:
{
  imports = [
    ./noctalia.nix
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    # Package and portal come from `programs.hyprland` on the NixOS side.
    package = null;
    portalPackage = null;
    configType = "lua";
    systemd.enable = false;

    # Hand-written Lua: the module's attrset generator cannot express
    # `hl.bind`, `hl.monitor`, `hl.on` and friends.
    extraConfig = builtins.readFile ../config/hyprland.lua;
  };

  # The HM hyprland module turns the portal off when `portalPackage = null`;
  # xdg.nix configures it for every session.
  xdg.portal.enable = lib.mkForce true;

  services.polkit-gnome.enable = true;
}
