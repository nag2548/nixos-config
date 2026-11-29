{
  inputs,
  config,
  username,
  session,
  ...
}:
{
  imports = [
    inputs.sops-nix.homeManagerModules.sops
    ./browsers
    ./terminal
    ./common.nix
    ./fonts.nix
    ./git.nix
    ./neovim.nix
    ./latex.nix
    ./thunderbird.nix
    ./vscode.nix
    ./vicinae.nix
    ./desktop
    ./desktop/${session}.nix
    ./gaming.nix
  ];

  home.username = username;
  home.homeDirectory = "/home/${username}";

  sops = {
    defaultSopsFile = ../secrets/secrets.yaml;
    age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
    secrets.nextcloud-password = { };
    secrets.radicale-shared-password = { };
  };

  # This value determines the home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update home Manager without changing this value. See
  # the home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "26.05";
}
