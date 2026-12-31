# Creates the "Habit Tracker" desktop shortcut and gives it the same taskbar identity as the
# tracker's window. Without that, Windows pins plain Microsoft Edge instead of the tracker.
$ErrorActionPreference = 'Stop'
$dir = $PSScriptRoot
$data = [IO.Path]::GetFullPath("$dir\..\habit-tracker-data")
$edge = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe').'(default)'
$lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Habit Tracker.lnk'

$s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
$s.TargetPath = $edge
$s.Arguments = '--app="{0}" --user-data-dir="{1}" --no-first-run --window-size=520,900' -f ([uri]"$dir\index.html").AbsoluteUri, $data
$s.WorkingDirectory = $dir
$s.IconLocation = "$dir\red-sun.ico,0"
$s.Save()

Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
[StructLayout(LayoutKind.Sequential, Pack=4)] public struct PropKey { public Guid g; public uint id; }
[StructLayout(LayoutKind.Explicit, Size=24)] public struct PropVar { [FieldOffset(0)] public ushort vt; [FieldOffset(8)] public IntPtr p; }
[ComImport, Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IPropStore { void GetCount(out uint c); void GetAt(uint i, out PropKey k); void GetValue(ref PropKey k, out PropVar v); void SetValue(ref PropKey k, ref PropVar v); void Commit(); }
public static class AppId {
  [DllImport("shell32.dll", PreserveSig=false)] static extern void SHGetPropertyStoreForWindow(IntPtr h, ref Guid iid, [MarshalAs(UnmanagedType.Interface)] out IPropStore ps);
  [DllImport("shell32.dll", CharSet=CharSet.Unicode, PreserveSig=false)] static extern void SHGetPropertyStoreFromParsingName(string path, IntPtr bc, int flags, ref Guid iid, [MarshalAs(UnmanagedType.Interface)] out IPropStore ps);
  static Guid iid = new Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99");
  static PropKey key = new PropKey { g = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3"), id = 5 };
  static string Get(IPropStore ps) { PropVar v; ps.GetValue(ref key, out v); return v.vt == 31 ? Marshal.PtrToStringUni(v.p) : null; }
  public static string OfWindow(IntPtr h) { IPropStore ps; SHGetPropertyStoreForWindow(h, ref iid, out ps); return Get(ps); }
  public static string OfLink(string f) { IPropStore ps; SHGetPropertyStoreFromParsingName(f, IntPtr.Zero, 0, ref iid, out ps); string r = Get(ps); Marshal.ReleaseComObject(ps); return r; }
  public static void SetLink(string f, string id) {
    IPropStore ps; SHGetPropertyStoreFromParsingName(f, IntPtr.Zero, 2, ref iid, out ps);
    PropVar v = new PropVar { vt = 31, p = Marshal.StringToCoTaskMemUni(id) };
    ps.SetValue(ref key, ref v); ps.Commit(); Marshal.FreeCoTaskMem(v.p); Marshal.ReleaseComObject(ps);
  }
}
'@

# Edge decides the identity, so open the tracker and read it from the window
Invoke-Item -LiteralPath $lnk
$id = $null
for ($i = 0; $i -lt 30 -and -not $id; $i++) {
  Start-Sleep -Milliseconds 500
  $main = Get-CimInstance Win32_Process -Filter "Name='msedge.exe'" |
    Where-Object { $_.CommandLine -like "*$data*" -and $_.CommandLine -notlike '*--type=*' } | Select-Object -First 1
  if ($main) {
    $h = (Get-Process -Id $main.ProcessId).MainWindowHandle
    if ($h -ne 0) { $id = [AppId]::OfWindow($h) }
  }
}
if (-not $id) { throw 'The tracker window did not open, so the shortcut may pin as Edge.' }
[AppId]::SetLink($lnk, $id)
if ([AppId]::OfLink($lnk) -ne $id) { throw 'Could not save the taskbar identity in the shortcut.' }
"Shortcut identity: $id"
