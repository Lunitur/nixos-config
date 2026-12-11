{ inputs, ... }:
{
  flake.overlays = {
    brother = final: prev: {
      mfcl3730cdnlpr = (prev.callPackage ./_packages/mfcl3730cdn { }).driver;
      mfcl3730cdncupswrapper = (prev.callPackage ./_packages/mfcl3730cdn { }).cupswrapper;
    };
    phosh =
      final: prev:
      let
        inherit (final) fetchFromGitLab;
        version = "0.59.0";
        fetchPhoshSource =
          repo: hash:
          fetchFromGitLab {
            domain = "gitlab.gnome.org";
            group = "World";
            owner = "Phosh";
            inherit repo hash;
            tag = "v${version}";
          };
        fetchVolumeControl =
          rev: hash:
          fetchFromGitLab {
            domain = "gitlab.gnome.org";
            owner = "GNOME";
            repo = "libgnome-volume-control";
            inherit rev hash;
          };
        phoshGvc = fetchVolumeControl "0a4eda0cdc2deb352bebc70ec697c42af46094e4" "sha256-4s9S6m/rcroR38FSnLeWKZhnym4KROfibgRCjpGMKpY=";
        settingsGvc = fetchVolumeControl "d2442f455844e5292cb4a74ffc66ecc8d7595a9f" "sha256-10n441b7m/mvQRdrmEsxGxqjKUWzjGvnzJy256NZN5s=";
        libcall-ui = fetchFromGitLab {
          domain = "gitlab.gnome.org";
          group = "World";
          owner = "Phosh";
          repo = "libcall-ui";
          tag = "v0.1.5";
          hash = "sha256-4lSTwSRZditK51N/4s3tmIOgffe5+WyKxVq2IGqWRn4=";
        };
        libcellbroadcast = fetchFromGitLab {
          domain = "gitlab.freedesktop.org";
          owner = "devrtz";
          repo = "cellbroadcastd";
          tag = "v0.0.3";
          hash = "sha256-QMx/E631aWJIwvRDbzyrO9K+7xdd54ZbiE4Eoune3Co=";
        };
        gvdb = fetchFromGitLab {
          domain = "gitlab.gnome.org";
          owner = "GNOME";
          repo = "gvdb";
          rev = "c6f2359cc1d00f16e0a0e2527fa0bc1882b8b5ab";
          hash = "sha256-FQPctq+fj6du0sBawaJxtO0PRO0KIHHhdA2jh24Yacw=";
        };
      in
      {
        phosh = prev.phosh.overrideAttrs (old: {
          inherit version;
          src = fetchPhoshSource "phosh" "sha256-C2vnZYaR7i3z+IRRuYD8XK9D0i2oEQF9P/gU+pJJ4/c=";
          buildInputs = old.buildInputs ++ [
            final.dconf
            final.pipewire
          ];
          postPatch = ''
            ln -s ${libcall-ui} subprojects/libcall-ui
            ln -s ${phoshGvc} subprojects/gvc
          '';
        });
        phosh-mobile-settings = prev.phosh-mobile-settings.overrideAttrs (old: {
          inherit version;
          src = fetchPhoshSource "phosh-mobile-settings" "sha256-3n/HIaN3sibnhTXqFlHVvtdtmtiQ5X+/a7hn0+6iJ/E=";
          buildInputs = old.buildInputs ++ [
            final.accountsservice
            final.cmake
            final.networkmanager
            final.polkit
            final.stevia
          ];
          postPatch = ''
            ln -s ${settingsGvc} subprojects/gvc
            ln -s ${libcellbroadcast} subprojects/libcellbroadcast
            ln -s ${gvdb} subprojects/gvdb
          '';
          meta = old.meta // {
            changelog = "${old.meta.homepage}/-/blob/v${version}/debian/changelog";
          };
        });
      };
    inputs =
      final: prev:
      let
        system = prev.stdenv.hostPlatform.system;
        selfPkgs = inputs.self.packages.${system} or { };
      in
      {
        inputs = {
          self = selfPkgs;
        };
      }
      // selfPkgs;
    default = final: prev: {
      repl = final.callPackage ./_packages/repl { };
      ammonite = final.callPackage ./_packages/ammonite { };
      wl-ocr = final.callPackage ./_packages/wl-ocr { };
      hashcards = final.callPackage ./_packages/hashcards { };
    };
  };
}
