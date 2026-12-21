{
  fetchFromGitHub,
  makeWrapper,
  php85,
}:
php85.buildComposerProject (finalAttrs: {
  pname = "shlink";
  version = "5.2.1";

  src = fetchFromGitHub {
    owner = "shlinkio";
    repo = "shlink";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Y+0X9B9nRvrPuZNpZNUuxVGEICW4o+7jaOuGsugP3tA=";
  };

  patches = [ ./datadir.patch ];

  nativeBuildInputs = [ makeWrapper ];

  php = php85.withExtensions (
    { enabled, all }:
    enabled
    ++ (with all; [
      # json
      curl
      pdo
      intl
      gd
      gmp
      sockets
      bcmath
    ])
  );

  composerLock = ./composer.lock;
  vendorHash = "sha256-frmz/H36FpODm1TB/w9m3fPFbqGes6YHXngDPvoO8YY=";

  postPatch = ''
    sed -i "s/%SHLINK_VERSION%/${finalAttrs.version}/g" module/Core/src/Config/Options/AppOptions.php
  '';

  postInstall = ''
    mkdir -p $out/bin
    ln -s $out/share/php/shlink/bin/cli $out/bin/shlink
  '';
})
