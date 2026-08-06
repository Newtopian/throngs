{
  description = "throngs - Godot 4 (C#) game dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.godot_4-mono
            pkgs.dotnet-sdk_8
            pkgs.godot-mcp
          ];

          shellHook = ''
            export DOTNET_CLI_TELEMETRY_OPTOUT=1
            export DOTNET_NOLOGO=1

            # This pinned godot_4-mono build ships its GodotSharp /
            # Godot.NET.Sdk / GodotSharpEditor / Godot.SourceGenerators
            # packages pre-extracted in a global-packages-folder layout.
            # Pointing NuGet's fallback folder at it lets the SDK resolve
            # and `dotnet build` succeed with no network access, while new
            # packages still restore normally into ~/.nuget/packages.
            export NUGET_FALLBACK_PACKAGES="${pkgs.godot_4-mono}/share/nuget/packages"

            # godot-mcp auto-detects a `godot` binary on PATH; ours is
            # named `godot-mono`, so point it there explicitly.
            export GODOT_PATH="${pkgs.godot_4-mono}/bin/godot-mono"
          '';
        };
      });
}
