{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix

    ./modules/services.nix

    ../../modules/common.nix
    ../../modules/niri-session.nix
    ../../modules/umbriel-session.nix
    ../../modules/hyprland-session.nix
    ../../modules/gaming.nix
    ../../modules/users.nix
    ../../modules/samba.nix
    ../../modules/docker.nix
    ../../modules/bluetooth.nix
    ../../modules/syncthing.nix
  ];

  networking.hostName = "galanthus";

  services = {
    xserver = {
      enable = true;
      xkb = {
        layout = "us";
        variant = "intl";
      };
    };
  };

  # hid-parser 0.1.0 pins flit_core <4; drop once nixpkgs fixes it
  nixpkgs.overlays = [
    (_: prev: {
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (_: pyPrev: {
          hid-parser = pyPrev.hid-parser.overridePythonAttrs (_: {
            postPatch = ''
              substituteInPlace pyproject.toml --replace-fail ",<4'" "'"
            '';
          });
        })
      ];
    })
  ];

  environment.systemPackages = with pkgs; [
    solaar
  ];
  hardware.logitech.wireless.enable = true;

  system.stateVersion = "26.05";
}
