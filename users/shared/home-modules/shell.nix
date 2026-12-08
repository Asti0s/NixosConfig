{
  add_tmux ? false,
  add_eza ? false,
  add_zoxide ? false,
  add_fzf ? false,
  add_bat ? false,
  add_starship ? false,
  ...
}: {
  lib,
  pkgs,
  ...
}: {
  home = {
    packages = with pkgs;
      lib.optionals add_starship [starship]
      ++ lib.optionals add_bat [bat];
  };

  programs = {
    starship = {
      enable = add_starship;
      enableZshIntegration = true;
      presets = ["nerd-font-symbols"];
    };

    zoxide.enable = add_zoxide;
    fzf.enable = add_fzf;
    eza = {
      enable = add_eza;
      enableZshIntegration = true;
      git = true;
    };

    tmux = lib.mkIf add_tmux {
      enable = true;
      terminal = "tmux-256color";
      extraConfig = ''
        set -ga terminal-overrides ",*:Tc"

        # Forward underline styles
        set -as terminal-features ",*:usstyle"
        set -as terminal-overrides ',*:Setulc=\E[58::2::::%p1%{65536}%/%d::%p1%{256}%/%{255}%&%d::%p1%{255}%&%dm'

        # https://pi.dev/docs/latest/tmux
        set -g extended-keys on
        set -g extended-keys-format csi-u

        # Necessary for OSC52 clipboard support in tmux and PI
        set -s set-clipboard on

        # Scroll the terminal instead of the history
        set -g mouse on
        bind -n WheelUpPane if -F '#{alternate_on}' 'send-keys -M' 'copy-mode -e'
        bind -n WheelDownPane if -F '#{alternate_on}' 'send-keys -M'
      '';
    };

    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      autocd = true;

      shellAliases = lib.mkIf add_bat {
        cat = "bat --paging=never";
        c = "clear";
        v = "nvim";
        lg = "lazygit";
      };

      # history options: https://github.com/nix-community/home-manager/blob/master/modules/programs/zsh/history.nix
      history = {
        append = true;
        ignoreAllDups = true;
        findNoDups = true;
        ignoreSpace = true;
        expireDuplicatesFirst = true;
        extended = true;
        share = true;
      };

      initContent = lib.mkMerge [
        (lib.mkBefore ''
          # ---- Up/Down prefix search (CSI form) ----
          bindkey '^[[A' history-search-backward
          bindkey '^[[B' history-search-forward

          # ---- Word jumping with Ctrl+Left/Right (xterm CSI form) ----
          bindkey '^[[1;5C' forward-word
          bindkey '^[[1;5D' backward-word
        '')

        (lib.mkIf add_tmux (
          lib.mkAfter ''
            # ---- tmux-specific keybinds (SS3 forms) ----
            bindkey '^[OA' history-search-backward
            bindkey '^[OB' history-search-forward
            bindkey '^[Oc' forward-word
            bindkey '^[Od' backward-word

            # ---- Auto-attach tmux on login (must run at the END of init) ----
            if command -v tmux &> /dev/null && [ -z "$TMUX" ]; then
              tmux attach-session -t default || tmux new-session -s default
            fi
          ''
        ))
      ];
    };
  };
}
