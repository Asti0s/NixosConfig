{
  den.aspects.nix-experimental-features.os = {
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  };
}
