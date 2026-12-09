{
  flake.modules.nixos.hermes = {
    net,
    lib,
    ...
  }: let
    instances = {
      hermes = {
        port = 9120;
        dataDir = "/var/lib/hermes";
      };
      hermes-2 = {
        port = 9121;
        dataDir = "/var/lib/hermes-2";
      };
    };

    mkContainer = _name: instance: {
      image = "docker.io/nousresearch/hermes-agent:latest";
      pull = "newer";
      autoStart = true;
      cmd = ["gateway" "run"];
      ports = ["${net.tailnetIp}:${toString instance.port}:9120"];
      volumes = ["${instance.dataDir}:/opt/data"];
      extraOptions = ["--shm-size=1g"];
    };
  in {
    virtualisation.oci-containers.containers = lib.mapAttrs mkContainer instances;

    systemd.tmpfiles.rules =
      map (instance: "d ${instance.dataDir} 0750 10000 10000 -") (lib.attrValues instances);
  };
}
