{
  flake.modules.nixos.fast-note-sync = {net, ...}: {
    virtualisation.oci-containers.containers.fast-note-sync = {
      image = "docker.io/haierkeys/fast-note-sync-service:3.6.1";
      autoStart = true;
      ports = ["${net.tailnetIp}:9000:9000"];
      volumes = [
        "/var/lib/fast-note-sync/config:/fast-note-sync/config"
        "/var/lib/fast-note-sync/storage:/fast-note-sync/storage"
      ];
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/fast-note-sync/config 0750 root root -"
      "d /var/lib/fast-note-sync/storage 0750 root root -"
    ];
  };
}
