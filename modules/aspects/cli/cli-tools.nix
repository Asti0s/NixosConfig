{
  den.aspects.cli-tools = {
    preserveHome = {user, ...}: {
      login = user.userName;
      files = [
        ".config/gh/hosts.yml"
      ];
    };

    hjem = {pkgs, ...}: {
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
  };
}
