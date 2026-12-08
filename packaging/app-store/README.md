# Apple App Store listing materials

This folder contains the iPad store listing draft and three localized screenshots for every language currently shipped in the game: English, Swedish, German, Spanish, Finnish, French and Norwegian Bokmål.

## Files

- `metadata.json` has the App Store Connect locale, name, subtitle, promotional text, description, keywords and screenshot paths for each localization.
- `screenshots/<game-locale>/` has three 13-inch iPad landscape screenshots (2732 × 2048 JPG): vehicle selection, town exploration and the town map.

The game uses `nb` for Norwegian Bokmål; App Store Connect uses `no` for the corresponding Norwegian listing locale. English is prepared for `en-GB`; Spanish and French use `es-ES` and `fr-FR`.

## Character limits checked

The draft is within Apple's limits for app name (30 characters), subtitle (30), promotional text (170), description (4,000) and keywords (100 bytes). Review the copy and screenshots in App Store Connect before release.

## Screenshot generation

The captures are made from the Godot game with tablet touch controls enabled and localized game settings. Each 16:9 gameplay view is framed on a 2732 × 2048 landscape canvas with localized headline and supporting copy.
