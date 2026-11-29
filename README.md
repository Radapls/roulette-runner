# Running Roulette

**Running Roulette** is a Garmin Connect IQ watch app that gamifies your running routine by spinning a roulette wheel to randomly select your next running distance.

[![Available on Garmin Connect IQ](assets/available-connect-iq-badge.png)](https://apps.garmin.com/apps/f1deb7f3-7bf7-4501-8f03-f4256d4ac656)

## Features

- **Start screen** with **Spin**, **Distance** and **Exit**, controlled with the buttons, the touchscreen (swipe, or tap the pill) or both
- **Four distance profiles** to match your training goal:
  - **5K**: 0.5K – 5K
  - **10K**: 1K – 10K
  - **Half Marathon**: 1K – 21K
  - **Marathon**: 1K – 42K
- **Animated roulette wheel** with green pockets, gold rings and a spinning hub
- **Realistic spin**: the wheel turns the opposite way to the ball, the ball drops from the rail into a pocket, and both stop together on the result
- **Result screen** with confetti, the distance on a pill, and **Restart** or **Back** to choose what comes next
- **Wood-table menus** with bold, high-contrast labels
- **Multi-language**: English, Spanish, and Portuguese

## How to Use

Use the **UP** and **DOWN** buttons, the touchscreen (swipe or tap the pill), and **START** to choose.

1. **Spin the roulette**: choose **Spin** on the first screen.

   ![Spin the roulette](assets/Roulette-Runner-1.png)

2. **Pick a custom distance**: choose **Distances** to open the distance list.

   ![Pick a custom distance](assets/Roulette-Runner-2.png)

3. **Choose a distance**: Marathon, Half Marathon, 10K or 5K. Picking one starts the spin straight away.

   ![Marathon, Half, 10k or 5k](assets/Roulette-Runner-3.png)

4. **Let it spin**: the ball rolls around the rail, drops into a green pocket and stops on a distance.

   ![Let it spin](assets/Roulette-Runner-4.png)

5. **Restart the loop or go back**: after the result, **Restart** (top) returns to the first screen, and **Back** (bottom) returns to the wheel that shows the result.

   ![Restart the loop or go back](assets/Roulette-Runner-5.png)

## Compatibility

Compatible with a wide range of Garmin devices, including:

- **Forerunner**: 165, 255, 265, 570, 955, 965, 970
- **Fenix**: 7, 7 Pro, 8, Fenix E
- **Epix**: Epix 2, Epix 2 Pro

See the full list on the [Garmin Connect IQ Store page](https://apps.garmin.com/apps/f1deb7f3-7bf7-4501-8f03-f4256d4ac656). Tested primarily on the Forerunner 965.

## Development

This app is written in [Monkey C](https://developer.garmin.com/connect-iq/) using the Connect IQ SDK.

1. Install the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/)
2. Open the project in VS Code with the Monkey C extension (or Eclipse with the Connect IQ plugin)
3. Build with the Monkey C build commands and deploy to a connected device

Distance profiles live in `resources/jsonData/resources.xml`; translations in `resources/`, `resources-spa/`, and `resources-por/`.

## Roadmap

- [x] Start screen with Spin, Distance and Exit
- [x] Touch and button controls on the menus
- [x] Distance picker on the watch, opened from the start screen or from the wheel
- [x] Restart the app or go back to the result after a spin
- [ ] Customizable distance values (time-based, rep-based workouts)
- [ ] Support for additional device families (Venu, Enduro)
- [ ] Save spin history and statistics

## Contributing

Contributions are welcome! Feel free to open an issue or submit a Pull Request.

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
