# New Year Countdown for Garmin

Count down to local midnight, tap the sky to launch fireworks, and share the celebration with a phone. This standalone Connect IQ watch app brings [newyear.giamat13.com](https://newyear.giamat13.com/) to the wrist.

| Countdown | Final ten seconds | January 1 | Open on phone |
| :---: | :---: | :---: | :---: |
| ![Winter village and live timer](docs/countdown.png) | ![Seven seconds left](docs/seconds.png) | ![Happy New Year](docs/midnight.png) | ![Scannable QR code](docs/phone.png) |
| ![2026 Hebrew countdown](docs/2026-countdown.png) | ![2026 final seconds](docs/2026-seconds.png) | ![2026 celebration](docs/2026-midnight.png) | ![2026 QR code](docs/2026-phone.png) |

*Design previews from the interactive HTML mockup. Download both [normal](preview/index.html) and [2026](preview/2026.html) to the same folder and open either file locally. Use the gear to switch designs, compare 21 display layouts or replay midnight.*

## Choose a design

Change **Design** in the Connect IQ app settings, or press **UP** or hold the watch screen to choose on the watch. An asterisk marks the saved choice.

| Setting | Appearance | Phone link and QR |
| --- | --- | --- |
| `normal` (default) | Snowy mountain village, gold numerals and English labels | [New Year](https://newyear.giamat13.com/) |
| `2026` | Neon sky, Hebrew countdown, confetti and rotating greetings | [2026 edition](https://2026.newyear.giamat13.com/) |

Both designs use the same live clock. The name `2026` refers to the visual edition. The target year advances automatically.

## Using the watch app

Open **New Year Countdown** from the watch's apps list. Keep it in the foreground for midnight. The app follows the local calendar on your watch, switches to large digits for the final ten seconds, and celebrates through January 1. On January 2 the countdown starts again.

| Action | Touch | Buttons |
| --- | --- | --- |
| Launch fireworks | Tap the sky or drag on supported screens | START / ENTER |
| Show the QR and request the website on your phone | Tap **Open on phone** or **Phone** | MENU or DOWN |
| Close the QR | Tap the screen | BACK or START |
| Exit | Use the watch's Back gesture where supported | BACK |

The timer, artwork and QR code work offline. The only requested permission is **Communications**. When you choose the phone action, the app displays the QR and, on supported devices connected by Bluetooth, asks Garmin Connect to send a notification. Accept the notification to open the website or scan the QR with a camera. See [Garmin's openWebPage documentation](https://developer.garmin.com/connect-iq/api-docs/Toybox/Communications.html#openWebPage-instance_function).

## Privacy

The watch app collects no personal data. Through a connected phone it sends anonymous usage events (app opened, design chosen, open at midnight, site sent to phone) with the watch model and a random install number; the server records the country and counts the events in Google Analytics. Opening the website takes you to an external page with its own privacy practices.

## Compatibility

[Find your watch and build ID](docs/DEVICES.md) among 147 SDK targets. The project supports Connect IQ 1.2 and later. The phone notification requires API 1.3 or later. Drag events require API 3.3 or later.

The artwork is sized for round, semi-round, rectangular and monochrome displays. Small screens use shorter labels. The calendar uses local wall-clock days, so the remaining hours adjust when the watch changes time zone or daylight saving time. Actual colors, button mappings, animation speed and screen timeout depend on the device.

## Run with F5

1. Install the [Garmin Connect IQ SDK Manager](https://developer.garmin.com/connect-iq/sdk/) and the [official Monkey C extension for VS Code](https://marketplace.visualstudio.com/items?itemName=garmin.monkey-c).
2. In SDK Manager, install an SDK and the **fēnix 8 47 mm** device profile. The project was built with SDK 9.3.1.
3. Open the repository root in VS Code. Set **Monkey C › Developer Key Path** to your signing key. For a new key, use **Monkey C: Generate Developer Key** and save the key outside the repository.
4. Open a file under `source/` and press **F5**. The default launch configuration starts the fēnix 8 simulator. Use **New Year | Choose watch** for another installed target, or **New Year | Run tests** for the test suite.

## Build and install

The checked-in PNGs are ready to compile. Node.js is only used for artwork maintenance.

On Windows, the included PowerShell helper finds the active SDK and builds `bin/<device>/NewYear.prg`. Supply a key path, set `CIQ_KEY`, or use a local `.vscode/settings.json` with `monkeyC.developerKeyPath`.

```powershell
.\tools\build.ps1 -Device fenix847mm -Key 'C:\path\to\developer_key.der'
```

With the Connect IQ SDK's `bin` directory on your PATH and a local `bin` output directory, replace the key path and device ID as needed.

```sh
monkeyc -f monkey.jungle -y /path/to/developer_key.der -d fenix847mm -r -o bin/NewYear.prg
```

To [sideload onto a watch](https://developer.garmin.com/connect-iq/connect-iq-basics/your-first-app/), connect it by USB, copy the matching `.prg` file into `GARMIN/APPS`, safely disconnect and launch the app. Use the matching build for each device.

To export a Connect IQ Store package, install all device profiles in the manifest and run the following command. Keep the resulting `.iq` for distribution through Garmin.

```sh
monkeyc -f monkey.jungle -y /path/to/developer_key.der -r -e -o bin/NewYear.iq
```

## Development

- `source/` contains the calendar, input handling, resource loading and particle animation.
- `tests/` checks the final seconds, January rollover, leap years, bitmap bounds and scene transitions.
- `preview/index.html` and `preview/2026.html` contain the two browser designs. The winter landscape was generated for this project with OpenAI image generation.
- `art/` contains both sets of watch bitmaps, including pre-rendered Hebrew text. Each build includes the matching display size. Only the selected design is loaded into memory.
- `npm ci && npm test` checks every image set and decodes every QR code. GitHub Actions runs these checks without a signing key.
- `npm run art` rebuilds the artwork and Jungle mappings from the preview using Chrome. Set `CHROME_PATH` if needed. Chrome and the available fonts can affect rendering. Review image changes before committing.
- `node tools/devices.cjs /path/to/ConnectIQ/Devices` refreshes the watch list from installed SDK profiles.

## License

[MIT with Connect IQ Store restriction](LICENSE) © 2026 GIAMAT13. This independent project is unaffiliated with Garmin.
