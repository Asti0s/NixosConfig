{
  flake.modules.nixos.base = {
    time.timeZone = "Europe/Paris";
    console.keyMap = "fr";

    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  };
}
