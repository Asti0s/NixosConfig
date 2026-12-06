{ inputs, ... }: {
  flake.modules.nixos.zsh =
    {
      pkgs,
      ...
    }:
    let
      zsh = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.zsh;
    in
    {
      environment = {
        systemPackages = [ zsh ];
        pathsToLink = [ "/share/zsh" ];
        shells = [ zsh ];
      };

      users.defaultUserShell = zsh;
    };
}
