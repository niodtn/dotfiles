{inputs, ...}: {
  imports = [
    (inputs.import-tree [./docker ./programs ./services])
  ];

  flake.aspects.core.nixos = {config, ...}: {
    users = {
      mutableUsers = false;
      users.${config.host.userName}.uid = 1001;
    };
  };
}
