
{
  description = "riscv custom ISA for qubits";
  
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    devshell.url = "github:numtide/devshell";
  };

  outputs = { self, nixpkgs, flake-utils, devshell }:
    {
      overlay = final: prev: {
        inherit (self.packages.${final.system}) sail-riscv-tools;
      };
    }
    //
    flake-utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ] (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [
            devshell.overlays.default
            self.overlay
          ];
        };
        
      in
      {
        packages = {
          sail-riscv-tools = pkgs.buildEnv {
            name = "sail-riscv-tools";
            paths = with pkgs; [
              pkgsCross.riscv64.buildPackages.gcc
              pkgsCross.riscv32.buildPackages.gcc
              qemu
              
              ocaml
              opam
              dune_3
              coq
              isabelle
              z3
              
              cmake
              ninja
              gdb
              valgrind
              
              graphviz
              doxygen
              clang-tools
              
              python3
              python3Packages.pip
              python3Packages.numpy
              python3Packages.matplotlib
              python3Packages.jupyter
              ocamlPackages.sail
              
              verilator
              gtkwave
              sail-riscv
            ];
          };
          
          default = self.packages.${system}.sail-riscv-tools;
        };

        devShells.default = pkgs.devshell.mkShell {
          name = "qsic";          
         
          packages = with pkgs; [
            pkgsCross.riscv64.buildPackages.gcc
            pkgsCross.riscv32.buildPackages.gcc
            pkgsCross.riscv64.buildPackages.gdb
            qemu
            spike
            
            ocaml
            opam
            dune_3
            
            isabelle
            sail-riscv
            z3
            cvc5
            
            cmake
            ninja
            autoconf
            automake
            libtool
            pkg-config
            
            verilator
            gtkwave
            iverilog
            yosys
            nextpnr
            
            texlive.combined.scheme-medium
            pandoc
            graphviz
            doxygen
            
            valgrind
            strace
            ocamlPackages.sail
            ltrace
            perf-tools
            
            python3
            python3Packages.pip
            python3Packages.virtualenv
            python3Packages.numpy
            python3Packages.scipy
            python3Packages.matplotlib
            python3Packages.jupyter
            python3Packages.bitstring
            python3Packages.pycryptodome
            
            gmp
            mpfr
            libffi
            zlib
            elfutils
          ];
          
          env = [
            {
              name = "RISCV";
              value = "${pkgs.pkgsCross.riscv64.buildPackages.gcc}";
            }
            {
              name = "SAIL_RISCV_MODEL";
              value = "./model";
            }
            {
              name = "OPAMROOT";
              value = "./.opam";
            }
          ];
          
        };
      }
    );
}
