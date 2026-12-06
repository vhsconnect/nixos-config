#! /usr/bin/env bb

(require '[babashka.process :refer [shell exec]]
         '[clojure.string :as str])

(def groups
  {"haskell" ["haskellPackages.ghc"
              "haskellPackages.floskell"
              "haskellPackages.ghcid"
              "haskellPackages.haskell-language-server"
              "haskellPackages.ormolu"
              "haskellPackages.hlint"
              "haskellPackages.stack"
              "cabal-install"
              "cabal2nix"]
   "python"  ["python312Packages.virtualenv"
              "python312Packages.pip"
              "pyright"]

   "nix-tools" ["niv"
                "nix-prefetch-git"
                "nixos-shell"
                "nix-tree"
                "devenv"]
   "ruby" ["bundler"
           "bundix"]
   "android" ["android-studio"]})

(defn- pick-group []
  (let [res (shell {:in (str/join "\n" (keys groups))
                    :out :string
                    :err :inherit
                    :continue true}
                   "fzf")]
    (when-not (zero? (:exit res)) (System/exit (:exit res)))
    (str/trim (:out res))))

(exec (into ["nix" "shell"] (map #(str "nixpkgs#" %) (groups (pick-group)))))
