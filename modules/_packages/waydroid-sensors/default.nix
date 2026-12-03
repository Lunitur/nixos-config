{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  glib,
  libgbinder,
  libglibutil,
}:

stdenv.mkDerivation {
  pname = "waydroid-sensors";
  version = "0.2.0-unstable-2026-10-27";

  src = fetchFromGitHub {
    owner = "waydroid";
    repo = "waydroid-sensors";
    rev = "88c3536b994417262322f11145c71d5b6191227e";
    hash = "sha256-KFBwYFkfZKwWAOH63BLo/ohto5WdHojuwOGoYAZ06NM=";
  };

  patches = [ ./iio-accelerometer.patch ];
  cmakeFlags = [
    "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"
    "-DCMAKE_CXX_STANDARD=17"
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [
    glib
    libgbinder
    libglibutil
  ];

  meta = {
    description = "Host sensor HAL for Waydroid";
    homepage = "https://github.com/waydroid/waydroid-sensors";
    license = lib.licenses.gpl3Only;
    mainProgram = "waydroid-sensord";
    platforms = lib.platforms.linux;
  };
}
