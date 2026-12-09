{lib, ...}: {
  flake.modules.nixos.hermes = {config, ...}: {
    options.hermes = {
      ports = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = ["127.0.0.1:9120"];
        description = "Host bindings (hostIp:hostPort) to expose the service on";
        example = ["100.72.163.111:9120"];
      };
    };

    config = let
      cfg = config.hermes;
    in {
      virtualisation.oci-containers.containers.hermes = {
        image = "docker.io/nousresearch/hermes-agent:latest";
        pull = "newer";
        autoStart = true;
        cmd = ["gateway" "run"];
        ports = map (hostPort: "${hostPort}:9120") cfg.ports;
        volumes = ["/var/lib/hermes:/opt/data"];
        extraOptions = ["--shm-size=1g"];
      };

      systemd.tmpfiles.rules = [
        "d /var/lib/hermes 0750 10000 10000 -"
      ];
    };
  };
}
