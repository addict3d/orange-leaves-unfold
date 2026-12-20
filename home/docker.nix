{ pkgs, ... }:

{
  # Container tooling without Docker Desktop: colima runs the Linux VM and
  # docker daemon, the rest is the client side.
  home.packages = [
    pkgs.colima
    pkgs.docker-client
    pkgs.docker-compose
    pkgs.docker-buildx
  ];

  # The docker CLI finds `docker compose` and `docker buildx` as plugins in
  # ~/.docker/cli-plugins. Only these two links are managed here;
  # ~/.docker/config.json stays writable because colima and
  # `docker context use` write to it.
  home.file = {
    ".docker/cli-plugins/docker-compose".source = "${pkgs.docker-compose}/bin/docker-compose";
    ".docker/cli-plugins/docker-buildx".source = "${pkgs.docker-buildx}/bin/docker-buildx";
  };
}
