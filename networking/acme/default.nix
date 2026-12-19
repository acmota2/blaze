{ config, ... }:
let
  inherit (config.nether) ingress;
  email = "acmota2@gmail.com";
in
{
  sops.secrets.cloudflare-token = {
    sopsFile = ../../secrets/cloudflare.env;
    format = "dotenv";
    key = "";
  };

  security.acme = {
    acceptTerms = true;
    defaults = {
      inherit email;
      server = "https://acme-v02.api.letsencrypt.org/directory";
    };
    certs.${ingress.domain} = {
      dnsAuthoritativePropagationCheck = true;
      dnsProvider = "cloudflare";
      dnsResolver = "1.1.1.1:53";
      domain = ingress.domain;
      environmentFile = config.sops.secrets.cloudflare-token.path;
      extraDomainNames = [ "*.${ingress.domain}" ];
      group = config.nether.acme.group;
      reloadServices = config.nether.acme.reloadServices;
    };
  };
}
