{ config, pkgs, ... }:
{
  # Packages that should be installed to the user profile.
  home.packages = with pkgs; [
    cowsay
    sops
    dig
    nodejs
    python3
    gitmoji-cli
    gh
    # nixpkgs' pname "isd" differs from upstream's project name, so the
    # Python metadata check fails. Drop once nixpkgs fixes the package.
    (isd.overrideAttrs { dontCheckPythonMetadata = true; })
    lazygit
    lazydocker
    kubectl
    kind
    kubernetes-helm
    k9s
    unzip
    inetutils
    rsync
    xdotool
    libnotify

    intellij-idea
    (protonmail-bridge-gui.overrideAttrs (old: {
      postFixup = (old.postFixup or "") + ''
        # Proton's autostart (--no-window) writes the raw binary path
        # (lib/bridge-gui) into ~/.config/autostart, bypassing the wrapped
        # bin entry. Wrap the raw binary too so QML/plugin env is always set.
        wrapQtApp $out/lib/bridge-gui
      '';
    }))
    sone
    portfolio
    nextcloud-client
    # Citrix's WebKit UI (PrimaryAuthManager/selfservice) calls
    # gdk_x11_window_get_xid unconditionally, which crashes the login window
    # when GTK picks the Wayland backend. Under a Wayland session GTK3 picks
    # Wayland on its own, so pin the WebKit binaries to X11.
    # wfica is not in this list: nixpkgs already pins it to X11.
    # This wraps the shell wrappers nixpkgs creates, so the binaries end up
    # doubly wrapped — the inner wrapper keeps upstream's env, the outer one
    # only adds GDK_BACKEND.
    (pkgs.citrix-workspace.overrideAttrs (old: {
      postFixup = (old.postFixup or "") + ''
        for prog in selfservice adapter PrimaryAuthManager AuthManagerDaemon ServiceRecord util/configmgr util/conncenter util/ctx_rehash util/ctxwebhelper; do
          wrapProgram "$out/opt/citrix-icaclient/$prog" --set-default GDK_BACKEND x11
        done
      '';
    }))
    signal-desktop
    telegram-desktop
    whatsapp-electron
    libreoffice
    loupe
    vlc
    calibre
    obsidian
    trezor-suite
    audacity
    gimp
    # Eddie's root helper only accepts a client whose executable (/proc/pid/exe)
    # sits in the helper's own directory. The GUI is a .NET Framework assembly,
    # so that executable is mono: ship a copy of it next to the helper.
    (eddie.overrideAttrs (old: {
      postFixup = (old.postFixup or "") + ''
        cp -L ${mono}/bin/mono $out/lib/eddie-ui/mono
        substituteInPlace $out/bin/eddie-ui \
          --replace-fail ${mono}/bin/mono $out/lib/eddie-ui/mono
      '';
    }))
  ];

  programs = {
    btop.enable = true;
    fastfetch.enable = true;
    vesktop = {
      enable = true;
      vencord.settings = {
        autoUpdate = false;
        autoUpdateNotification = false;
        notifyAboutUpdates = false;
        plugins = {
          FakeNitro.enabled = true;
          ClearURLs.enabled = true;
          FixYoutubeEmbeds.enabled = true;
          SilentTyping.enabled = true;
          YoutubeAdblock.enabled = true;
        };
      };
    };
    yazi = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        mgr = {
          linemode = "size_and_mtime";
          show_hidden = true;
          show_symlink = true;
        };
      };
      initLua = ''
        function Linemode:size_and_mtime()
        	local time = math.floor(self._file.cha.mtime or 0)
        	if time == 0 then
        		time = ""
        	elseif os.date("%Y", time) == os.date("%Y") then
        		time = os.date("%b %d %H:%M", time)
        	else
        		time = os.date("%b %d  %Y", time)
        	end

        	local size = self._file:size()
        	return string.format("%s %s", size and ya.readable_size(size) or "-", time)
        end
      '';
    };
    direnv = {
      enable = true;
      enableZshIntegration = true;
      # Caches `use flake` devShells and roots them against GC.
      nix-direnv.enable = true;
    };
    nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--keep-since 10d --keep 5";
      };
      flake = "$HOME/.schnee";
    };
    zathura = {
      enable = true;
      extraConfig = ''
        set recolor false
      '';
    };
    fzf.enable = true;
    bat.enable = true;
    ripgrep.enable = true;
    halloy =
      let
        nickname = "LupusLuna";
      in
      {
        enable = true;
        settings = {
          servers = {
            liberachat = {
              inherit nickname;
              channels = [ "#halloy" ];
              server = "irc.libera.chat";
              autoconnect = false;
            };
            irchighway = {
              inherit nickname;
              channels = [ "#ebooks" ];
              server = "irc.irchighway.net";
              use_tls = false;
              autoconnect = false;
            };
          };
          file_transfer = {
            save_directory = "${config.home.homeDirectory}/Downloads";
          };
        };
      };
  };

  services = {
    tailscale-systray.enable = true;
  };
}
