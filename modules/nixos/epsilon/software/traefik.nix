{
  age.secrets."traefikEpsilon.env" = {
    file = ../../../../secrets/traefikEpsilon.env.age;
    mode = "770";
  };
  services.traefik = {
    enable = true;
    environmentFiles = ["/run/agenix/traefikEpsilon.env"];
    staticConfigOptions = {
      api.dashboard = true;
      certificatesResolvers."letsencrypt".acme = {
        email = "bikingalong@pm.me";
        storage = "/var/lib/traefik/acme.json";
        dnsChallenge = {
          provider = "rfc2136";
          resolvers = ["1.1.1.1:53" "9.9.9.9:53"];
          propagation = {
            delayBeforeChecks = "10s";
          };
        };
      };
      entryPoints = {
        web = {
          address = ":80";
          asDefault = true;
          http.redirections.entrypoint = {
            to = "websecure";
            scheme = "https";
            permanent = true;
          };
        };
        websecure = {
          address = ":443";
          asDefault = true;
          http.tls = {
            certResolver = "letsencrypt";
            domains = [
              {
                main = "bikingalong.com";
                sans = ["*.bikingalong.com"];
              }
            ];
          };
        };
      };
    };
    dynamicConfigOptions = {
      http = {
        middlewares = {
          authentik = {
            forwardAuth = {
              tls.insecureSkipVerify = true;
              address = "http://100.64.0.1:9000/outpost.goauthentik.io/auth/traefik";
              trustForwardHeader = true;
              authResponseHeaders = [
                "X-authentik-username"
                "X-authentik-groups"
                "X-authentik-email"
                "X-authentik-name"
                "X-authentik-uid"
                "X-authentik-jwt"
                "X-authentik-meta-jwks"
                "X-authentik-meta-outpost"
                "X-authentik-meta-provider"
                "X-authentik-meta-app"
                "X-authentik-meta-version"
              ];
            };
          };
          local-only.ipAllowList = {
            sourceRange = [
              "127.0.0.1/32"
              "192.168.0.0/24"
              "100.64.0.0/10"
            ];
            rejectStatusCode = 404;
          };
        };
        services = {
          auth = {
            loadBalancer = {
              passHostHeader = true;
              servers = [
                {
                  url = "http://100.64.0.1:9000";
                }
              ];
            };
          };
          photos = {
            loadBalancer = {
              passHostHeader = true;
              servers = [
                {
                  url = "http://100.64.0.1:2283";
                }
              ];
            };
          };
          headscale = {
            loadBalancer.servers = [
              {
                url = "http://127.0.0.1:8081";
              }
            ];
          };
          headplane = {
            loadBalancer.servers = [
              {
                url = "http://127.0.0.1:8082/admin";
              }
            ];
          };
          vaultwarden = {
            loadBalancer.servers = [
              {
                url = "http://127.0.0.1:8222";
              }
            ];
          };
          pikvm = {
            loadBalancer.servers = [
              {
                url = "http://100.64.0.8:80";
              }
            ];
          };
          technitium = {
            loadBalancer.servers = [
              {
                url = "http://127.0.0.1:5380";
              }
            ];
          };
          technitium2 = {
            loadBalancer.servers = [
              {
                url = "http://100.64.0.1:5380";
              }
            ];
          };
        };
        routers = {
          catchall-404 = {
            entryPoints = ["websecure"];
            rule = "PathPrefix(`/`)";
            priority = 1;
            tls = {
              certResolver = "letsencrypt";
              domains = [
                {
                  main = "bikingalong.com";
                  sans = ["*.bikingalong.com"];
                }
              ];
            };
            service = "noop@internal";
          };
          dashboard = {
            entryPoints = ["websecure"];
            rule = "Host(`traefik.bikingalong.com`)";
            service = "api@internal";
            tls.certResolver = "letsencrypt";
            middlewares = ["authentik"];
          };
          auth = {
            entryPoints = ["websecure"];
            rule = "Host(`authentik.bikingalong.com`) || HostRegexp(`{subdomain:[a-z0-9]+}.bikingalong.com`) && PathPrefix(`/outpost.goauthentik.io/`)";
            service = "auth";
            tls.certResolver = "letsencrypt";
          };
          photos = {
            entryPoints = ["websecure"];
            rule = "Host(`photos.bikingalong.com`)";
            service = "photos";
            tls.certResolver = "letsencrypt";
          };
          headscale = {
            entryPoints = ["websecure"];
            rule = "Host(`headscale.bikingalong.com`)";
            service = "headscale";
            tls.certResolver = "letsencrypt";
          };
          headplane = {
            entryPoints = ["websecure"];
            rule = "Host(`headscale.bikingalong.com`) && PathPrefix(`/admin`)";
            service = "headplane";
            tls.certResolver = "letsencrypt";
          };
          vaultwarden = {
            entryPoints = ["websecure"];
            rule = "Host(`vaultwarden.bikingalong.com`)";
            service = "vaultwarden";
            tls.certResolver = "letsencrypt";
          };
          pikvm = {
            entryPoints = ["websecure"];
            rule = "Host(`pikvm.bikingalong.com`)";
            service = "pikvm";
            tls.certResolver = "letsencrypt";
            middlewares = ["authentik"];
          };
          technitium = {
            entryPoints = ["websecure"];
            rule = "Host(`ns1.bikingalong.com`)";
            service = "technitium";
            tls.certResolver = "letsencrypt";
            # middlewares = ["authentik"];
          };
          # technitium2 = {
          #   entryPoints = ["websecure"];
          #   rule = "Host(`ns2.bikingalong.com`)";
          #   service = "technitium";
          #   tls.certResolver = "letsencrypt";
          # };
        };
      };
    };
  };
}
