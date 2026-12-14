{
  virtualisation.docker.rootless = {
    enable = true;

    # Point DOCKER_HOST at the rootless daemon for all users' shells.
    setSocketVariable = true;

    daemon.settings = {
      ipv6 = true;
      fixed-cidr-v6 = "fd10:6::/64";
      features.containerd-snapshotter = true;
    };
  };
}
