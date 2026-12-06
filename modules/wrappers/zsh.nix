{
  inputs,
  lib,
  ...
}:
{
  flake.wrappers.zsh =
    { pkgs, ... }:
    let
      ezaArgs = "--git --icons --header";
      starship = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.starship;
    in
    {
      imports = [ inputs.nix-wrapper-modules.wrapperModules.zsh ];

      runtimePkgs = [
        pkgs.eza
        pkgs.bat
        pkgs.git
        pkgs.lazygit
        pkgs.fd
        pkgs.ripgrep
        pkgs.zoxide
        pkgs.fzf
        pkgs.zsh-autosuggestions
        pkgs.zsh-syntax-highlighting
        starship
      ];

      zshAliases = {
        cat = lib.getExe pkgs.bat;
        fd = lib.getExe pkgs.fd;
        rg = lib.getExe pkgs.ripgrep;
        c = "clear";
        lg = lib.getExe pkgs.lazygit;
        gc = "${lib.getExe pkgs.git} commit";
        ga = "${lib.getExe pkgs.git} add";
        gp = "${lib.getExe pkgs.git} pull";
        gP = "${lib.getExe pkgs.git} push";
        gs = "${lib.getExe pkgs.git} status";
        l = "${lib.getExe pkgs.eza} -la ${ezaArgs}";
        ls = "${lib.getExe pkgs.eza} ${ezaArgs}";
        ll = "${lib.getExe pkgs.eza} -l ${ezaArgs}";
        la = "${lib.getExe pkgs.eza} -a ${ezaArgs}";
        lt = "${lib.getExe pkgs.eza} --tree ${ezaArgs}";
        lla = "${lib.getExe pkgs.eza} -la ${ezaArgs}";
      };

      zshrc.content = ''
        # --- History config ---
        HISTFILE="$HOME/.zsh_history"

        HISTSIZE=10000
        SAVEHIST=10000

        setopt HIST_IGNORE_ALL_DUPS \
          HIST_IGNORE_DUPS \
          HIST_SAVE_NO_DUPS \
          HIST_EXPIRE_DUPS_FIRST \
          HIST_IGNORE_SPACE \
          HIST_REDUCE_BLANKS \
          HIST_VERIFY \
          HIST_FIND_NO_DUPS \
          HIST_NO_STORE \
          HIST_FCNTL_LOCK \
          SHARE_HISTORY \
          EXTENDED_HISTORY


        # --- Options ---
        setopt AUTOCD \
          INTERACTIVE_COMMENTS \
          AUTO_PUSHD \
          PUSHD_IGNORE_DUPS \
          EXTENDED_GLOB \
          COMPLETE_IN_WORD \
          ALWAYS_TO_END \
          AUTO_MENU
        unsetopt BEEP


        # --- Completion ---
        zmodload zsh/complist

        _cache="''${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
        mkdir -p "$_cache"
        autoload -Uz compinit
        compinit -d "$_cache/compdump"
        unset _cache

        zstyle ':completion:*' menu select
        zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*'
        zstyle ':completion:*' group-name ""
        zstyle ':completion:*:descriptions' format '[%d]'


        # --- Keybindings ---
        autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
        zle -N up-line-or-beginning-search
        zle -N down-line-or-beginning-search
        bindkey '^[[A' up-line-or-beginning-search
        bindkey '^[[B' down-line-or-beginning-search
        bindkey '^[[1;5C' forward-word
        bindkey '^[[1;5D' backward-word


        # --- Environment ---
        export PAGER=less
        export LESS="-R -F -X"
        export SYSTEMD_PAGER=less
        export SYSTEMD_LESS="$LESS"
        export BAT_THEME=ansi


        # --- zoxide config ---
        eval "$(${lib.getExe pkgs.zoxide} init zsh)"


        # --- fzf config ---
        export FZF_DEFAULT_COMMAND="${lib.getExe pkgs.fd} --type f --hidden --exclude .git"
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
        export FZF_ALT_C_COMMAND="${lib.getExe pkgs.fd} --type d --hidden --exclude .git"
        export FZF_DEFAULT_OPTS="--style full --height 50% --layout=reverse --border"
        export FZF_CTRL_T_OPTS="--preview '${lib.getExe pkgs.bat} --style=numbers --color=always --line-range :500 {}'"
        export FZF_ALT_C_OPTS="--preview '${lib.getExe pkgs.eza} --icons --tree --color=always {} | head -n 100'"
        eval "$(${lib.getExe pkgs.fzf} --zsh)"


        # --- starship config ---
        eval "$(${lib.getExe starship} init zsh)"


        # --- Autosuggestions ---
        ZSH_AUTOSUGGEST_STRATEGY=(history)
        ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=245'
        ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
        ZSH_AUTOSUGGEST_ACCEPT_WIDGETS=(end-of-line)

        source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh

        bindkey '^ ' autosuggest-accept


        # --- Syntax highlighting ---
        source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
      '';
    };
}
