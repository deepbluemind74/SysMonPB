# SysMonPB

*[Deutsch](README.de.md)*

SysMonPB is a system monitor for Windows with 40 themes, from a plain dark window to a steampunk instrument panel. It is a single program of about 4 MB that needs no installation and no runtime. It is written in **PureBasic**, with [AsmUI](https://github.com/deepbluemind74/AsmUI) for the interface.

![SysMonPB in the dark theme](docs/images/dark.en.jpg)

## Download

1. Get the ZIP file from the [latest release](https://github.com/deepbluemind74/SysMonPB/releases/latest) and unpack it.
2. Start `SysMonPB.exe`.

You need Windows 10 (version 1703 or later), 64-bit. SysMonPB has been tested on Windows 10 (22H2), not yet on Windows 11.

The program is not digitally signed, so Windows may show a warning at the first start.

## What it shows

- **CPU:** total load, load and clock of every logical processor, and details such as cores, caches and instruction sets
- **Memory:** in use, free and committed
- **Network:** data received and sent per second, all adapters together
- **Drives:** used and free space, and how busy each drive is
- **GPU:** load of each graphics card (Windows 10 version 1709 or later)
- **Processes:** CPU, memory, threads, handles, and data read and written per second
- **Uptime:** time since the PC was switched on or restarted. With Fast Startup, Task Manager shows more, because it counts from the last restart.

Everything is updated once a second. Pick a process in the table and the charts show that process instead of the whole computer; drives and GPU always stand for the whole computer.

## What you can do with it

- **Find and sort processes,** open their file location, copy their name or PID
- **End a process** together with everything it started. SysMonPB asks first and refuses if Windows would crash without one of these processes.
- **Count like Task Manager:** a switch in the menu, so that the figures can be compared with those of Task Manager
- **Look back** over 1, 5, 15 or 60 minutes. Even a peak of one second stays visible, and pointing at it shows when it happened.
- **Get a warning** when the CPU stays above 90 % for a minute, memory is almost full or a drive has less than 5 % free
- **Save the readings as CSV,** for Excel for example: one row per second, up to the last hour
- **Copy, save or print** the charts
- **Zoom** from 75 to 300 %, in addition to the display scaling of Windows
- **Icon next to the clock** that shows the CPU load as a number. Minimise the window and SysMonPB keeps running there.
- **Always on top,** if you want to keep an eye on it while you work
- **English and German,** with a tooltip for every display

## Themes

Ten themes are plain windows: System (follows Windows), Dark, Light, Midnight, Terminal, Ocean, Rose, High contrast, Paper and Forest. The other 30 belong to nine groups, and each of them has a layout of its own. Some examples:

| | |
|---|---|
| ![Steampunk: Main gauge](docs/images/steampunk.en.jpg)<br>Steampunk: Main gauge | ![Spaceship: Hologram cockpit](docs/images/spaceship-hologram.en.jpg)<br>Spaceship: Hologram cockpit |
| ![Spaceship: Flight display](docs/images/spaceship-flight.en.jpg)<br>Spaceship: Flight display | ![Biohazard: Containment lab](docs/images/biohazard.en.jpg)<br>Biohazard: Containment lab |
| ![Submarine: Deep sea capsule](docs/images/submarine.en.jpg)<br>Submarine: Deep sea capsule | ![Cockpit: Flight engineer](docs/images/cockpit.en.jpg)<br>Cockpit: Flight engineer |
| ![Audio: Mixing console](docs/images/audio.en.jpg)<br>Audio: Mixing console | ![Blueprint: Specification](docs/images/blueprint.en.jpg)<br>Blueprint: Specification |
| ![Notebook: Torn-off page](docs/images/notebook.en.jpg)<br>Notebook: Torn-off page | ![Kids: Sunny day](docs/images/kids.en.jpg)<br>Kids: Sunny day |

The program uses few resources. On the test computer (20 logical processors, 1400 × 800 window), the plain Dark theme took about 1 % of one logical processor and about 10 MB of RAM (working set). The elaborate themes measured took 2 to 5 % and up to 30 MB.

## Operation

Choose the theme in the list at the top, or go through them with the left and right arrow keys. Everything else is in the menu that opens with a right-click; the entries depend on where you click. At the first start the program is in German on a German Windows and in English on any other; you can change that under *Language*.

Minimising hides the window and leaves the icon next to the clock, possibly behind the small arrow there. The icon is green, yellow from 80 % CPU load and red from 92 %. A click on it brings the window back, a right-click opens a small menu. If you prefer normal minimising, turn off *Icon next to the clock* in the menu. Closing the window always quits the program.

You choose how far back the charts go under *Span* in the menu. SysMonPB keeps the last hour in memory; F5 clears it, and so does closing the program. For the CSV file it uses the decimal and list separators set in Windows, so that Excel opens it correctly on the same computer.

Each warning comes once, and again only after things have improved in between. For CPU and memory it names the process that uses the most. It appears at the top of the window and as a Windows notification. If the window is minimised, the icon next to the clock flashes as well, which helps if notifications are turned off in Windows. You can turn each warning on or off under *Alerts* in the menu. To change the limits, quit SysMonPB and edit the `[Alerts]` section of `SysMonPB.ini`.

SysMonPB remembers the theme, language, zoom, time span, window size and position, column widths, sort order and the switches in the menu. They are stored in `SysMonPB.ini` in the same folder as `SysMonPB.exe`; delete that file to start with the defaults again. If Windows does not let the program write to its folder, for example under `C:\Program Files`, it still runs but does not save anything.

| Key or mouse | Action |
|---|---|
| F5 | Refresh |
| F11 or double-click on a free area | Full screen |
| Left or right arrow | Previous or next theme; after the last one it starts again |
| Ctrl+F | Find a process |
| Ctrl+1 to Ctrl+9 | Sort by column |
| Ctrl+Plus, Ctrl+Minus, Ctrl+0 or Ctrl+mouse wheel | Zoom |
| Esc | Close the question or the search, otherwise quit |

SysMonPB does not need administrator rights. Windows only lets you end some processes as administrator, though; choose *Restart as administrator* in the menu for that.

## Building it yourself

You need **PureBasic 6.50 x64**. Everything else is in this repository.

```powershell
git clone https://github.com/deepbluemind74/SysMonPB.git
cd SysMonPB
powershell -ExecutionPolicy Bypass -File build.ps1
```

The program is then in `dist\SysMonPB.exe`. If PureBasic is not in its usual folder, add `-Compiler "path\to\pbcompiler.exe"`. With `-Zip` you also get the archive for a release.

In the PureBasic IDE, open `src\SysMonPB.pb` and compile it. If you set up the options yourself, turn on **Create threadsafe executable** and **DPI aware executable**.

| Folder | Contents |
|---|---|
| `src` | Source code. `SysMonPB.pb` is the main file, `SysMonPB_Data.pbi` reads the figures (GPU and drive activity in `SysMonPB_Devices.pbi`, the last start in `SysMonPB_Uptime.pbi`) and works without the interface, `SysMonPB_Settings.pbi` saves the settings, `SysMonPB_Tray.pbi` is the icon next to the clock, `SysMonPB_Alerts.pbi` gives the warnings and `SysMonPB_Csv.pbi` writes the CSV file. |
| `lib\AsmUI` | The GUI framework AsmUI |
| `assets` | Icon, version information and fonts |
| `docs` | Pictures for this page |

Each group of themes has its own file, for example `SysMonPB_Steam.pbi`. The comments in the source code are mostly in German.

## Fonts

Many themes use fonts that come with Windows or other programs. If one is missing on your computer, a similar free font inside the program takes its place. Nothing is installed.

## Licence

SysMonPB is available under the [MIT License](LICENSE.txt). It contains parts with licences of their own:

- **AsmUI:** [MIT License](lib/AsmUI/LICENSE.txt)
- **expat,** the XML parser in PureBasic: [MIT License](lib/AsmUI/THIRD-PARTY.txt)
- **Fonts:** [SIL Open Font License, GUST Font License and Bitstream Vera licence](assets/fonts/LICENSES.txt)
