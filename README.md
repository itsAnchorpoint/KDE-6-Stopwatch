# Stopwatch Applet for KDE Plasma 6

A customizable stopwatch widget for KDE Plasma 6.

<div align="center">
<img src="screenshots/stopwatch.png" alt="Stopwatch widget on panel">
</div>

## Key Features

- Start, pause, and reset functionality
- Configurable colors for stopped, running, and paused states
- Customizable font size, family, weight and widget height
- Configurable time intervals for quick time addition/subtraction
- State persistence across system and shell restarts
- Dynamic width adjustment based on elapsed time
- Supports English 🇺🇸 and Russian 🇷🇺 languages

![Stopwatch configuration](screenshots/stopwatch_settings.png)

![Stopwatch intervals configuration](screenshots/stopwatch_settings_intervals.png)

## Installation from KDE Store

1. Right-click on the Plasma panel or desktop
2. Select "Add Widgets..." or "Get New Widgets..."
3. Click "Get New Widgets" button
4. Search for "Stopwatch" in the store
5. Click "Install" button
6. After installation, drag the widget to your panel or desktop

Alternatively, you can install directly from the command line:

```bash
kpackagetool6 -t Plasmoid -i stopwatch.plasmoid
```

After installation, restart Plasma Shell:

```bash
kquitapp6 plasmashell && plasmashell &
```

## Configuration

Right-click on the widget and select "Configure Stopwatch" to access settings:

- **Colors**: Set colors for stopped, running, and paused states
- **Appearance**: Adjust border radius, font size, font family, font weight, and widget height
- **Time Intervals**: Configure custom intervals for adding or subtracting time

## Usage

- **Left-click**: Start or pause the stopwatch
- **Right-click**: Access context menu with options to add and reduce time, go to settings

## Requirements

- KDE Plasma 6.0 or later

## License

This project is licensed under the GNU General Public License v3.0 (GPL-3.0).
