{ user, repoDir, ... }:
{
  imports = [
    ./homebrew.nix
  ];

  assertions = [
    {
      assertion = user != "" && user != "root";
      message = "Run darwin-rebuild through sudo with --impure so SUDO_USER resolves to the login user.";
    }
  ];

  nix.enable = false;

  system = {
    primaryUser = user;
    stateVersion = 6;
    defaults.CustomUserPreferences."com.apple.desktopservices" = {
      DSDontWriteNetworkStores = true;
      DSDontWriteUSBStores = true;
    };
  };

  users.users.${user}.home = "/Users/${user}";

  environment.variables = {
    EDITOR = "nvim";
    # curl cannot open the default CA bundle in the Nix store on this machine
    NIX_SSL_CERT_FILE = "/etc/nix/macos-keychain.crt";
    VISUAL = "nvim";
  };

  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  programs.zsh = {
    enable = true;
    enableGlobalCompInit = false;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "pre-nix";
    extraSpecialArgs = { inherit repoDir; };
    users.${user} = import ../home;
  };
}
