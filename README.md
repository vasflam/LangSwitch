# LangSwitch

LangSwitch is a macOS menu bar utility that lets you assign a different keyboard layout to each Command (⌘) key. To switch layouts, press and release the corresponding Command key without pressing any other keys.

## Running from source

1. Open `LangSwitch.xcodeproj` in Xcode.
2. Select the **LangSwitch** scheme and choose **Product → Run** (⌘R).
3. Click the keyboard icon in the menu bar and choose **Grant Permission**. In macOS System Settings, go to **Privacy & Security → Input Monitoring** and enable access for LangSwitch.
4. Open **Settings** from the LangSwitch menu and choose a layout for **Left Command (⌘)** and **Right Command (⌘)**. Select **None** to disable switching for either key.

You can also choose a layout manually or pause switching from the menu. To start LangSwitch automatically when you sign in, enable **Launch at Login** in the app’s settings. By default, switching with the Command keys is disabled while **Secure Input** is active.

## Building a release

Run `make build` to build the Release configuration. Run `make dist VERSION=0.1.0` to build the app, package it as `dist/LangSwitch-0.1.0.zip`, and print its SHA-256 checksum. `VERSION` defaults to `0.1.0`.

After pushing the release commit to GitHub, run `make publish VERSION=0.1.0` with an authenticated `gh` CLI. This publishes the existing ZIP as a GitHub release tagged `v0.1.0`, with generated release notes. Use the same `VERSION` for both commands.
