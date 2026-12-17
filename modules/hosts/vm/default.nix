{den, ...}: {
  den = {
    hosts.x86_64-linux.vm = {
      users.asti0s.classes = ["hjem"];
      settings = {
        secrets.keyFile = "/var/lib/sops-nix/key";
        secrets.sopsFile = ./secrets.json;
      };
    };

    aspects.vm = {
      includes = with den; [
        batteries.hostname
        aspects.secrets
      ];

      nixos = {
        system.stateVersion = "27.05";
      };
    };
  };
}
