{
  den.aspects.cli-tools.hjem = {pkgs, ...}: {
    packages = with pkgs; [
      wget
      tree
      dnsutils
      openssl
      jq
      gh
      lazygit
    ];
  };
}
