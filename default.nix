{
  fetchFromGitHub,
  linuxManualConfig,
  pkgs,
  ...
}:

with builtins;

let
  kernelVersion = "6.18.16";
  kernelBranch = concatStringsSep "." (match "([[:xdigit:]]+)\.([[:xdigit:]]+).*?" kernelVersion);
in

linuxManualConfig {
  src = fetchFromGitHub {
    owner = "unifreq";
    repo = "linux-6.18.y";
    rev = "v6.18.16";
    fetchSubmodules = false;
    sha256 = "sha256-e2Zh7pGhlPEpmd/UFXT67tN6WjHzbZMIEoFXdK8zGYA=";
  };

  extraMeta.branch = kernelBranch;
  version = "${kernelVersion}-flippy";
  modDirVersion = kernelVersion;

  configfile = ./config;
  allowImportFromDerivation = true;

  kernelPatches = with pkgs.kernelPatches; [
    bridge_stp_helper
    request_key_helper
  ];
}
