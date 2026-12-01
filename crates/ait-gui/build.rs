//! Build-time glue for `ait-gui` — today that is exactly one job on
//! Windows: embedding `packaging/icons/ait-gui.ico` into `ait-gui.exe`
//! so the MSI's Add/Remove Programs row, the exe file and the
//! taskbar all show the logo. `winresource` is a Windows-only
//! build-dependency, so the script is a no-op on every other target
//! rather than cfg'd out of the manifest.

fn main() {
    #[cfg(windows)]
    {
        let mut res = winresource::WindowsResource::new();
        res.set_icon("../../packaging/icons/ait-gui.ico");
        res.compile().expect("ait-gui.ico embeds into the exe");
    }
}
