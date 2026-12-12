{
  inputs,
  lib,
  pkgs,
}:
{
  codexCli = pkgs.stdenvNoCC.mkDerivation {
    pname = "codex";
    inherit (inputs._meta.codex-cli) version;
    src = inputs.codex-cli;

    nativeBuildInputs = with pkgs; [
      installShellFiles
      jq
      patchelf
    ];

    dontUnpack = true;
    dontConfigure = true;
    dontBuild = true;
    # Preserve the static PIE executables and the voice runtime's file hashes.
    dontFixup = true;

    installPhase = ''
      runHook preInstall

      mkdir -p "$out"
      tar -xzf "$src" -C "$out"

      # The voice helper uses glibc. Record its new hash after setting the NixOS loader.
      voice_dir=codex-resources/voice
      voice_helper="$voice_dir/bin/codex-voice-host"
      patchelf --set-interpreter "${pkgs.stdenv.cc.bintools.dynamicLinker}" "$out/$voice_helper"
      voice_hash=$(sha256sum "$out/$voice_helper" | cut -d ' ' -f 1)
      jq --arg path "$voice_helper" --arg hash "$voice_hash" '.sha256[$path] = $hash' \
        "$out/$voice_dir/manifest.json" > voice-manifest.json
      mv voice-manifest.json "$out/$voice_dir/manifest.json"

      installShellCompletion --cmd codex \
        --bash <("$out/bin/codex" completion bash) \
        --fish <("$out/bin/codex" completion fish) \
        --zsh <("$out/bin/codex" completion zsh)

      runHook postInstall
    '';

    doInstallCheck = true;
    nativeInstallCheckInputs = [ pkgs.versionCheckHook ];

    meta = with lib; {
      description = "OpenAI Codex CLI";
      homepage = "https://github.com/openai/codex";
      license = licenses.asl20;
      mainProgram = "codex";
      platforms = [ "x86_64-linux" ];
      sourceProvenance = [ sourceTypes.binaryNativeCode ];
    };
  };

  codexDesktop = pkgs.stdenv.mkDerivation {
    pname = "codex-desktop";
    version = "26.908.40834";

    src = pkgs.fetchurl {
      url = "https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_amd64.deb";
      # This URL tracks latest; update the version and hash together when upgrading.
      # Get the new hash with: nix-prefetch-url <url>
      sha256 = "sha256-6Ks435bWBw/V1FgqYGSQY3coJDu1Kentrhmz8KbmZNI=";
    };

    nativeBuildInputs = with pkgs; [
      autoPatchelfHook
      dpkg
      makeWrapper
      wrapGAppsHook3
    ];

    buildInputs = with pkgs; [
      alsa-lib
      at-spi2-atk
      at-spi2-core
      cairo
      cups
      dbus
      expat
      gdk-pixbuf
      glib
      gtk3
      libgbm
      libusb1
      libX11
      libXcomposite
      libXdamage
      libXext
      libXfixes
      libXrandr
      libxcb
      libxkbcommon
      nspr
      nss
      openssl
      pango
      stdenv.cc.cc.lib
      systemd
      tpm2-tss
    ];

    # Libraries loaded dynamically by Chromium and its native modules.
    runtimeDependencies = with pkgs; [
      (lib.getLib libGL)
      (lib.getLib libnotify)
      (lib.getLib libpulseaudio)
      (lib.getLib libsecret)
    ];

    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;
    dontWrapGApps = true;
    # Run autoPatchelf explicitly before adding the graphics-only search paths.
    dontAutoPatchelf = true;

    unpackPhase = ''
      runHook preUnpack
      dpkg -x "$src" .
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/bin"
      cp -a usr/lib usr/share "$out/"
      rm -rf "$out/share/lintian"

      # Use GTK integration and the glibc native modules on NixOS.
      rm "$out/lib/chatgpt/libqt5_shim.so" "$out/lib/chatgpt/libqt6_shim.so"
      find "$out/lib/chatgpt/resources" -path '*/prebuilds/*' -name '*musl*' \
        -prune -exec rm -rf {} +

      # Use NixOS's Vulkan loader so it can discover the system graphics drivers.
      rm "$out/lib/chatgpt/libvulkan.so.1"
      ln -s "${pkgs.lib.getLib pkgs.vulkan-loader}/lib/libvulkan.so.1" \
        "$out/lib/chatgpt/libvulkan.so.1"

      substituteInPlace "$out/share/applications/chatgpt.desktop" \
        --replace-fail "Exec=chatgpt" "Exec=$out/bin/chatgpt"

      runHook postInstall
    '';

    preFixup = ''
      makeWrapper "$out/lib/chatgpt/ChatGPT" "$out/bin/chatgpt" \
        "''${gappsWrapperArgs[@]}" \
        --suffix PATH : "${
          pkgs.lib.makeBinPath [
            pkgs.glib
            pkgs.xdg-utils
          ]
        }"

      # Keep the existing `codex` CLI available alongside the desktop app.
      ln -s chatgpt "$out/bin/codex-desktop"
    '';

    postFixup = ''
      autoPatchelf "$out"

      # Global appendRunpaths corrupts the bundled static PIE executables
      # (codex, codex-code-mode-host and rg), causing SIGSEGV before main.
      # Only ANGLE needs these extra paths for dynamically loaded graphics libraries.
      for library in libEGL.so libGLESv2.so; do
        patchelf --add-rpath "$out/lib/chatgpt:${
          pkgs.lib.makeLibraryPath [
            pkgs.libGL
            pkgs.pciutils
          ]
        }" "$out/lib/chatgpt/$library"
      done
    '';

    doInstallCheck = true;
    installCheckPhase = ''
      runHook preInstallCheck

      "$out/lib/chatgpt/resources/codex" --version
      "$out/lib/chatgpt/resources/codex-code-mode-host" --help > /dev/null
      "$out/lib/chatgpt/resources/rg" --version

      runHook postInstallCheck
    '';

    meta = with pkgs.lib; {
      description = "Codex desktop app from OpenAI's ChatGPT Debian package";
      homepage = "https://developers.openai.com/codex/app";
      license = licenses.unfree;
      sourceProvenance = [ sourceTypes.binaryNativeCode ];
      platforms = [ "x86_64-linux" ];
      mainProgram = "codex-desktop";
    };
  };
}
