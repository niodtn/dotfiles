{inputs, ...}: {
  imports = [
    (inputs.import-tree [./hardware ./programs ./services])
  ];
}
