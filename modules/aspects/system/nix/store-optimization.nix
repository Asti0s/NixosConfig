{
  den.aspects.nix-store-optimization.os = {
    nix = {
      optimise.automatic = true;
      gc = {
        automatic = true;
        dates = "daily";
        options = "--delete-older-than 7d";
      };
    };
  };
}
