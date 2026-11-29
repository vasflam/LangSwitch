# LangSwitch

LangSwitch is a macOS menu bar utility that lets you assign a different keyboard layout to each Command (⌘) key. To switch layouts, press and release the corresponding Command key without pressing any other keys.

## Running from source

1. Open `LangSwitch.xcodeproj` in Xcode.
2. Select the **LangSwitch** scheme and choose **Product → Run** (⌘R).
3. Click the keyboard icon in the menu bar and choose **Grant Permission**. In macOS System Settings, go to **Privacy & Security → Input Monitoring** and enable access for LangSwitch.
4. Open **Settings** from the LangSwitch menu and choose a layout for **Left Command (⌘)** and **Right Command (⌘)**. Select **None** to disable switching for either key.

You can also choose a layout manually or pause switching from the menu. To start LangSwitch automatically when you sign in, enable **Launch at Login** in the app’s settings. By default, switching with the Command keys is disabled while **Secure Input** is active.
