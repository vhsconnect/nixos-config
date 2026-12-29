{ pkgs, ... }:
{
  home.packages = with pkgs; [
    docker
    slack
    (google-cloud-sdk.withExtraComponents ([ google-cloud-sdk.components.gke-gcloud-auth-plugin ]))
    google-cloud-sql-proxy
    sops
    kubectl
    kubectx
    kubernetes-helm
    #tailscale
    sops
    filezilla
    mongosh
    postgresql
    mysql84

    #utils
    lsof

    libreoffice

  ];
}
