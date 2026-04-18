{
  fetchFromGitHub,
  linuxManualConfig,
  pkgs,
  ...
}:

with builtins;

let
  kernelVersion = "6.18.20";
  kernelBranch = concatStringsSep "." (match "([[:xdigit:]]+)\.([[:xdigit:]]+).*?" kernelVersion);
in

linuxManualConfig {
  src = fetchFromGitHub {
    owner = "unifreq";
    repo = "linux-6.18.y";
    rev = "v${kernelVersion}";
    fetchSubmodules = false;
    sha256 = "sha256-51BjtXXpLfqTTSa+r/+oC90sobROi6PJfCKYyWHMfAI=";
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
