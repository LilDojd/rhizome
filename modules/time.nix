{
  flake.modules =
    let
      timeZone = "Asia/Dubai";
    in
    {
      nixos.foundation = {
        services.ntpd-rs.enable = true;
        time = { inherit timeZone; };
      };
      darwin.foundation.time = { inherit timeZone; };
    };
}
