{ pkgs, ... }:

let
  java = pkgs.jdk21;

  tlauncherSandbox = pkgs.writeShellScriptBin "tlauncher-sandbox" ''
    set -euo pipefail

    uid="$(id -u)"
    isolatedHome="$HOME/.local/share/tlauncher-sandbox/home"
    jar="$isolatedHome/TLauncher.jar"
    mkdir -p "$isolatedHome"

    if [[ ! -f "$jar" ]]; then
      echo "TLauncher JAR not found: $jar" >&2
      echo "Put the launcher JAR from the official TLauncher site here:" >&2
      echo "  $jar" >&2
      exit 1
    fi

    args=(
      --die-with-parent
      --clearenv
      --new-session
      --unshare-user --unshare-pid --unshare-ipc --unshare-uts
      --tmpfs /
      --dir /nix
      --ro-bind /nix/store /nix/store
      --dir /home
      --bind "$isolatedHome" "$HOME"
      --dir /etc
      --dir /etc/ssl
      --dir /etc/fonts
      --ro-bind /etc/ssl/certs /etc/ssl/certs
      --ro-bind /etc/resolv.conf /etc/resolv.conf
      --ro-bind /etc/hosts /etc/hosts
      --ro-bind /etc/nsswitch.conf /etc/nsswitch.conf
      --ro-bind /etc/passwd /etc/passwd
      --ro-bind /etc/group /etc/group
      --ro-bind /etc/localtime /etc/localtime
      --dir /usr
      --dir /usr/share
      --ro-bind /run/current-system/sw/share/fonts /usr/share/fonts
      --ro-bind /etc/fonts /etc/fonts
      --proc /proc
      --dev /dev
      --tmpfs /tmp
      --tmpfs /run
      --dir /run/user
      --dir "/run/user/$uid"
      --dir "/run/user/$uid/tlauncher-runtime"
      --setenv HOME "$HOME"
      --setenv USER "$(id -un)"
      --setenv PATH "${java}/bin:${pkgs.coreutils}/bin:${pkgs.bash}/bin"
      --setenv JAVA_HOME "${java}"
      --setenv XDG_CONFIG_HOME "$HOME/.config"
      --setenv XDG_CACHE_HOME "$HOME/.cache"
      --setenv XDG_DATA_HOME "$HOME/.local/share"
      --setenv LANG "${LANG:-C.UTF-8}"
    )

    # Bind only the compositor socket rather than exposing the host runtime directory.
    if [[ -n "''${WAYLAND_DISPLAY:-}" ]]; then
      if [[ "$WAYLAND_DISPLAY" = /* ]]; then
        hostWayland="$WAYLAND_DISPLAY"
      else
        hostWayland="$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY"
      fi
      if [[ -S "$hostWayland" ]]; then
        args+=(--bind "$hostWayland" "/run/user/$uid/tlauncher-runtime/wayland-0")
        args+=(--setenv XDG_RUNTIME_DIR "/run/user/$uid/tlauncher-runtime")
        args+=(--setenv WAYLAND_DISPLAY wayland-0)
      fi
    fi


    # Minecraft rendering requires access to the GPU device nodes.
    if [[ -d /dev/dri ]]; then
      args+=(--bind /dev/dri /dev/dri)
    fi


    # Optional PulseAudio-compatible socket for game audio; no session D-Bus is exposed.
    pulseSocket="''${XDG_RUNTIME_DIR:-/run/user/$uid}/pulse/native"
    if [[ -S "$pulseSocket" ]]; then
      args+=(--dir "/run/user/$uid/tlauncher-runtime/pulse")
      args+=(--bind "$pulseSocket" "/run/user/$uid/tlauncher-runtime/pulse/native")
      args+=(--setenv PULSE_SERVER "unix:/run/user/$uid/tlauncher-runtime/pulse/native")
    fi


    # Minecraft's LWJGL may still require XWayland. Exposing X11 lets an app
    # interact with other X clients, so it is a weaker display boundary than Wayland.
    if [[ -n "''${DISPLAY:-}" ]]; then
      args+=(--dir /tmp/.X11-unix)
      args+=(--ro-bind /tmp/.X11-unix /tmp/.X11-unix)
      if [[ -n "''${XAUTHORITY:-}" && -f "$XAUTHORITY" ]]; then
        args+=(--ro-bind "$XAUTHORITY" /tmp/tlauncher.Xauthority)
        args+=(--setenv XAUTHORITY /tmp/tlauncher.Xauthority)
      fi
      args+=(--setenv DISPLAY "$DISPLAY")
    fi

    exec ${pkgs.bubblewrap}/bin/bwrap "''${args[@]}" \
      ${java}/bin/java -jar "$HOME/TLauncher.jar" "$@"
  '';

  tlauncherDesktop = pkgs.makeDesktopItem {
    name = "tlauncher-sandbox";
    desktopName = "TLauncher (Sandboxed)";
    exec = "tlauncher-sandbox";
    terminal = false;
    categories = [ "Game" ];
  };
in
{
  environment.systemPackages = [
    pkgs.bubblewrap
    java
    tlauncherSandbox
    tlauncherDesktop
  ];
}
