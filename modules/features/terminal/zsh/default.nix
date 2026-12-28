{ self, ... }:
{
  flake.modules.homeManager.zsh =
    {
      pkgs,
      config,
      ...
    }:
    let
      omz_dir = "zsh/oh-my-zsh/";
    in
    {
      home.sessionVariables = {
        EDITOR = "nvim";
        GEM_HOME = "$HOME/.gem/";
        GO111MODULE = "on";
        NPM_PACKAGES = "$HOME/npm_packages";
        NODE_PATH = "$NODE_PATH:$NPM_PACKAGES/lib/node_modules";
        MANPATH = "$MANPATH:$NPM_PACKAGES/share/man";
      };

      home.sessionPath = [
        "$HOME/.local/bin"
        "$HOME/.cargo/bin"
        "$HOME/go/bin"
        "$HOME/npm_packages/bin"
      ];

      xdg = {
        enable = true;
        configFile."${omz_dir}/themes/mytheme.zsh-theme".source = ./_files/mytheme.zsh-theme;
      };

      programs.zsh = {
        enable = true;

        dotDir = "${config.home.homeDirectory}/.config/zsh";
        autocd = true;
        autosuggestion.enable = true;

        oh-my-zsh = {
          enable = true;
          plugins = [
            "z"
            "tmux"
            "git"
            "jj"
          ];
          custom = "${config.xdg.configHome}/${omz_dir}";
          theme = "mytheme";
        };
        plugins = [
          {
            name = "vi-mode";
            src = pkgs.zsh-vi-mode;
            file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
          }
        ];

        dirHashes = {
          h = "$HOME/H";
          dot = "$HOME/.nix_config";
          k = "${self.myconf.knowledge_base}";
        };

        history = {
          expireDuplicatesFirst = true;
          path = "${config.xdg.dataHome}/zsh/zsh_history";
          size = 10000;
        };

        shellAliases = {
          ll = "eza -lah --icons --color=always --group-directories-first";
          ls = "ll";
          "l." = "eza -a --group-directories-first | rg '^\.'";
          rt = "trash put";
          cat = "bat --paging=never -p";
          #grep = "rg";
          rgi = "rg -i -. --no-ignore";
          fd = "fd -HI";
          cp = "cp -i";
          mv = "mv -i";
          cpp = "rsync -aP";
          mvp = "rsync -aP --remove-source-files";
          clip = "wl-copy";
          copy = "wl-copy";
          open = "xdg-open";
          zettel = "date +%Y%m%d%H%M";
          crr = "cargo run --release";
          sshp = "ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no ";
          scpp = "scp -o PreferredAuthentications=password -o PubkeyAuthentication=no ";
          gll = "git stash && git pull && git stash pop";
          nixsf = "nix run github:nix-community/nix-index-database -- ";
          logcrash = "adb logcat -v color -v raw -s \"DEBUG:V\"";
          logerr = "adb logcat -v color -s \"ERROR:V\"";
        };

        initContent = ''
          env_shell() {
            cp ${./_files/base_shell.nix} shell.nix
            chmod 644 shell.nix
            echo 'use nix' > .envrc
            direnv allow
          }
          env_fhs() {
            cp ${./_files/base_fhs.nix} shell.nix
            chmod 644 shell.nix
            echo 'use nix' > .envrc
            direnv allow
          }
          env_flake() {
            cp ${./_files/base_flake.nix} flake.nix
            chmod 644 flake.nix
            echo 'use flake' > .envrc
            direnv allow
          }
          env_rust_build() {
            cp ${./_files/base_rust_build.nix} flake.nix
            chmod 644 flake.nix
            git add flake.nix
            echo 'use flake' > .envrc
            direnv allow
          }
          env_rust_naersk() {
            # kind of ugly but it's for naersk to be happy
            nix-shell -p cargo --run "cargo init && cargo generate-lockfile"
            git add Cargo.toml Cargo.lock

            cp ${./_files/base_rust_naersk.nix} flake.nix
            chmod 644 flake.nix
            git add flake.nix
            echo 'use flake' > .envrc
            direnv allow
          }
          env_rust_fenix() {
            cp ${./_files/base_rust_fenix.nix} flake.nix
            chmod 644 flake.nix
            git add flake.nix
            echo 'use flake' > .envrc
            direnv allow
          }
          check_unstaged() {
            for dir_proj in ${builtins.concatStringsSep " " self.myconf.project_folders}; do
              for folder in $dir_proj/*; do
                [ -d "$folder/.git" ] || continue
                if [ -n "$(git -C "$folder" status --porcelain --untracked-files=no)" ]; then
                  echo "------------------------------------------------"
                  echo "Unstaged changes in $folder"
                  git -C "$folder" status --porcelain --untracked-files=no
                fi
              done
            done
          }
        '';

        # TODO: move to /usr/bin/sway thing on non-nixos
        profileExtra =
          # bash
          ''
            if [ -z $DISPLAY ] && [ "$(tty)" = "/dev/tty1" ]; then
                # exec sway --unsupported-gpu
                # exec Hyprland
                if [ -z "$NIRI_LOADED" ]; then
                    export NIRI_LOADED=1
                    exec niri-session
                fi
            fi
          '';
      };

      programs.direnv = {
        enable = true;
        enableZshIntegration = true;
        nix-direnv.enable = true;
      };
    };
}
