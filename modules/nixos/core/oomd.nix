# systemd-oomd watches nothing by default
{
  systemd.oomd = {
    enableRootSlice = true;
    enableUserSlices = true;
  };
}
