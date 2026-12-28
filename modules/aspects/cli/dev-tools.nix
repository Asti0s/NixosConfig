{
  den.aspects.dev-tools.hjem = {pkgs, ...}: {
    packages = with pkgs; [
      nodejs
      cargo
      python3
      statix
      deadnix
      alejandra
    ];
  };
}
