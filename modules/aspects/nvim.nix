{inputs, ...}: {
  flake.modules.nixos.nvim = {pkgs, ...}: let
    nvim = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.nvim;
    editor = "${nvim}/bin/nvim";
  in {
    environment = {
      systemPackages = [nvim];

      variables = {
        EDITOR = editor;
        VISUAL = editor;
        SUDO_EDITOR = editor;
        SYSTEMD_EDITOR = editor;
        GIT_EDITOR = editor;
      };
    };
  };
}
