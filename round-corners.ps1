# Rounded corners for frameless WezTerm windows (window_decorations = "NONE").
# Windows 11 only rounds framed windows by default, so this asks DWM for them
# directly: DWMWA_WINDOW_CORNER_PREFERENCE (33) = DWMWCP_ROUND (2), and
# DWMWA_BORDER_COLOR (34) = DWMWA_COLOR_NONE so no gray outline comes back.
# Run by wezterm.lua whenever a window appears or the config reloads.
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Corners {
  public delegate bool EnumProc(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr p);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(IntPtr h, int attr, ref uint v, int size);
  public static int Round(uint[] pids) {
    int n = 0;
    EnumWindows((h, p) => {
      uint pid; GetWindowThreadProcessId(h, out pid);
      if (IsWindowVisible(h) && Array.IndexOf(pids, pid) >= 0) {
        uint round = 2, noBorder = 0xFFFFFFFE;
        DwmSetWindowAttribute(h, 33, ref round, 4);
        DwmSetWindowAttribute(h, 34, ref noBorder, 4);
        n++;
      }
      return true;
    }, IntPtr.Zero);
    return n;
  }
}
"@
$pids = [uint32[]]@(Get-Process wezterm-gui -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
if ($pids.Count) { "rounded $([Corners]::Round($pids)) window(s)" }
