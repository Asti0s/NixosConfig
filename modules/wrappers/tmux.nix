{inputs, ...}: {
  flake.wrappers.tmux = {
    imports = [inputs.nix-wrapper-modules.wrapperModules.tmux];

    prefix = "C-a";

    terminal = "tmux-256color";
    allowPassthrough = true;

    # 1 is more ergonomic than 0 on the keyboard
    baseIndex = 1;
    paneBaseIndex = 1;

    mouse = true;
    historyLimit = 50000;
    aggressiveResize = true;

    modeKeys = "vi";
    vimVisualKeys = true;

    secureSocket = true;

    configAfter = ''
      # --- terminal capabilities ---
      set -as terminal-features ",*:RGB:usstyle"
      set -as terminal-overrides ',*:Setulc=\E[58::2::::%p1%{65536}%/%d::%p1%{256}%/%{255}%&%d::%p1%{255}%&%dm'
      set -g extended-keys on
      set -g extended-keys-format csi-u
      set -s set-clipboard on
      set -g focus-events on


      # --- window / session hygiene ---
      set -g renumber-windows on
      setw -g automatic-rename on
      setw -g allow-rename off
      set -g detach-on-destroy off
      run-shell "mkdir -p ~/.local/state/tmux"
      set -s history-file "~/.local/state/tmux/history"


      # --- looks ---
      set -g pane-border-lines heavy
      set -g pane-border-style "fg=colour238"
      set -g pane-active-border-style "fg=colour39"
      set -g status-style "bg=default,fg=colour245"
      set -g status-left "#[fg=colour39,bold]#S #[fg=colour238]· "
      set -g status-right "#[fg=colour245]%H:%M  %d %b "
      set -g status-left-length 30
      set -g status-right-length 40
      setw -g window-status-format " #I:#W "
      setw -g window-status-current-format "#[fg=colour39,bold] #I:#W "
      set -g message-style "bg=default,fg=colour39"


      # --- keys ---
      # New windows and splits inherit the current directory
      bind t new-window -c "#{pane_current_path}"
      bind v split-window -v -c "#{pane_current_path}"
      bind h split-window -h -c "#{pane_current_path}"

      bind -r H resize-pane -L 5
      bind -r J resize-pane -D 5
      bind -r K resize-pane -U 5
      bind -r L resize-pane -R 5

      bind Tab display-popup -E -w 80% -h 80%
    '';
  };
}
