# Changelog

## 1.0.0

First stable release.

### Added
- Start screen with **Spin**, **Distance** and **Exit**
- Touch and button controls: UP/DOWN to move, START to choose, swipe to move, tap the pill to choose
- Distance picker on the watch (Marathon, Half Marathon, 10K, 5K), replacing the old list
- Picking a distance from the start screen goes straight to the spin
- Result screen with confetti, the distance on a pill, and **Restart** or **Back**
- Spinning hub with a five-arm spinner, and a rail the ball rolls on
- README with step-by-step usage screenshots and a roadmap

### Changed
- Wheel redesign: green pockets, gold rings and dividers, numbers set radially
- Spin physics: the wheel turns the opposite way to the ball, the ball drops from the rail into a pocket, and both stop together on the chosen distance
- Highlight only appears once the ball stops
- Menus use a wood-table background, a black result screen and bold, high-contrast labels
- Minimum Connect IQ API level raised to 4.2.1

### Fixed
- The ball always starts from the top of the rail
- Animation timers use the 50 ms minimum supported by the watch
- The wheel and the success screen share one timer instead of creating new ones on every spin

### Known issues
- Some devices have reported an out-of-memory crash on the result screen. The timer change above reduces memory use, but this is not confirmed fixed.

## 0.2.0

- Distance selection for every runner goal
- Visual update of the roulette
- Spanish and Portuguese translations
