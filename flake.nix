{
  description = "Book Digitization Environment (llm + gemini)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.python311
            pkgs.python311Packages.pip
            pkgs.python311Packages.virtualenv
          ];

          shellHook = ''
            # 1. Create a local virtual environment if it doesn't exist
            if [ ! -d ".venv" ]; then
              echo "Creating virtual environment..."
              python -m venv .venv
            fi

            # 2. Activate it
            source .venv/bin/activate

            # 3. Install tools if missing
            if ! command -v llm &> /dev/null; then
              echo "Installing llm and gemini plugin..."
              pip install llm llm-gemini
            fi
            
            # 4. Helpful prompt
            echo "------------------------------------------------"
            echo "Environment ready!"
            echo "Run 'llm keys set gemini' if you haven't yet."
            echo "------------------------------------------------"
          '';
        };
      }
    );
}
