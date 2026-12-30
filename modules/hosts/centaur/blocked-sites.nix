{ ... }:
{
  flake.nixosModules.centaur =
    { lib, ... }:
    let
      # Wikipedia language editions to blackhole. Mobile URLs use
      # <lang>.m.wikipedia.org, so both forms are included.
      wikipediaLanguages = [
        "af"
        "ar"
        "az"
        "be"
        "bg"
        "bn"
        "bs"
        "ca"
        "ckb"
        "cs"
        "da"
        "de"
        "el"
        "en"
        "eo"
        "es"
        "et"
        "eu"
        "fa"
        "fi"
        "fr"
        "gl"
        "he"
        "hi"
        "hr"
        "hu"
        "hy"
        "id"
        "is"
        "it"
        "ja"
        "ka"
        "kk"
        "ko"
        "ku"
        "la"
        "lt"
        "lv"
        "mk"
        "ms"
        "nl"
        "nn"
        "no"
        "pl"
        "pt"
        "ro"
        "ru"
        "simple"
        "sk"
        "sl"
        "sq"
        "sr"
        "sv"
        "sw"
        "th"
        "tl"
        "tr"
        "uk"
        "ur"
        "uz"
        "vi"
        "zh"
      ];

      wikipediaHosts = [
        "wikipedia.org"
        "www.wikipedia.org"
        "m.wikipedia.org"
        "wikipedia.com"
        "www.wikipedia.com"
      ]
      ++ lib.concatMap (lang: [
        "${lang}.wikipedia.org"
        "${lang}.m.wikipedia.org"
      ]) wikipediaLanguages;

      # Social networks (messaging apps are deliberately left alone).
      socialDomains = [
        "twitter.com"
        "x.com"
        "tiktok.com"
        "reddit.com"
        "redd.it"
        "linkedin.com"
        "snapchat.com"
        "pinterest.com"
        "tumblr.com"
        "threads.net"
        "bsky.app"
        "bsky.social"
        "mastodon.social"
        "mastodon.online"
        "mstdn.social"
        "vk.com"
        "ok.ru"
        "weibo.com"
        "douyin.com"
      ];

      # Video platforms.
      videoDomains = [
        # "youtube.com"
        # "youtu.be"
        # "youtube-nocookie.com"
        "twitch.tv"
        "vimeo.com"
      ];

      # Major international and regional news outlets.
      newsDomains = [
        # International
        "bbc.com"
        "bbc.co.uk"
        "cnn.com"
        "foxnews.com"
        "nbcnews.com"
        "cbsnews.com"
        "usatoday.com"
        "nytimes.com"
        "washingtonpost.com"
        "wsj.com"
        "latimes.com"
        "nypost.com"
        "newsweek.com"
        "time.com"
        "thehill.com"
        "politico.com"
        "politico.eu"
        "axios.com"
        "bloomberg.com"
        "reuters.com"
        "apnews.com"
        "npr.org"
        "theguardian.com"
        "telegraph.co.uk"
        "thetimes.com"
        "independent.co.uk"
        "dailymail.co.uk"
        "thesun.co.uk"
        "mirror.co.uk"
        "cnbc.com"
        "forbes.com"
        "businessinsider.com"
        "huffpost.com"
        "vox.com"
        "slate.com"
        "theatlantic.com"
        "newyorker.com"
        "economist.com"
        "ft.com"
        "aljazeera.com"
        "news.sky.com"
        "dw.com"
        "france24.com"
        "msn.com"

        # Germany
        "spiegel.de"
        "bild.de"
        "zeit.de"
        "faz.net"
        "sueddeutsche.de"
        "welt.de"
        "tagesschau.de"
        "ntv.de"
        "focus.de"
        "stern.de"
        "t-online.de"
        "handelsblatt.com"
        "merkur.de"
        "rp-online.de"

        # Croatia
        "index.hr"
        "jutarnji.hr"
        "24sata.hr"
        "dnevnik.hr"
        "vecernji.hr"
        "net.hr"
        "tportal.hr"
        "telegram.hr"
        "slobodnadalmacija.hr"
        "nacional.hr"
        "n1info.hr"

        # Bosnia and Herzegovina
        "klix.ba"
        "avaz.ba"
        "oslobodjenje.ba"
        "radiosarajevo.ba"
        "vijesti.ba"
        "fokus.ba"
        "n1info.ba"

        # Serbia
        "b92.net"
        "blic.rs"
        "kurir.rs"
        "telegraf.rs"
        "novosti.rs"
        "danas.rs"
        "politika.rs"
        "informer.rs"
        "nova.rs"
        "n1info.rs"
      ];

      # Hostnames that don't follow the apex + www/m/mobile pattern.
      extraBlockedHosts = [
        "web.facebook.com"
        "mbasic.facebook.com"
        "fb.com"
        "fb.me"
        "old.reddit.com"
        "new.reddit.com"
        "i.reddit.com"
        "vm.tiktok.com"
        "vt.tiktok.com"
        "web.snapchat.com"
        # "music.youtube.com"
        "player.twitch.tv"
        "clips.twitch.tv"
        "player.vimeo.com"
        "edition.cnn.com"
        "abcnews.go.com"
        "news.google.com"
        "news.yahoo.com"
        "n1info.com"
        "balkans.aljazeera.net"
      ];

      # Block each domain together with the subdomains its web clients use.
      withCommonSubdomains =
        domains:
        lib.concatMap (domain: [
          domain
          "www.${domain}"
          "m.${domain}"
          "mobile.${domain}"
        ]) domains;

      blockedHosts =
        wikipediaHosts
        ++ withCommonSubdomains (socialDomains ++ videoDomains ++ newsDomains)
        ++ extraBlockedHosts;
    in
    {
      # Block Wikipedia, social networks, video platforms and news sites.
      # systemd-resolved serves /etc/hosts entries to every resolver client, so
      # these names resolve to the blackhole address.
      networking.extraHosts = lib.concatMapStrings (host: ''
        0.0.0.0 ${host}
        :: ${host}
      '') blockedHosts;

      # Firefox's DNS-over-HTTPS bypasses /etc/hosts, so force it back to the
      # system resolver for all profiles.
      environment.etc."firefox/policies/policies.json".text = builtins.toJSON {
        policies.DNSOverHTTPS.Enabled = false;
      };
    };
}
