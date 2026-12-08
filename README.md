# Kinetic Motion

Calm themes from the Kinetic design system: **Kinetic Ink** (dark) and **Kinetic Bone** (light), square edges, one signal orange.

- Editor and workbench colors from the Kinetic tokens
- Markdown preview with Kinetic type, rules and motion, shown while this theme is active

## Use

Open the command palette, run **Preferences: Color Theme**, and choose **Kinetic Ink** or **Kinetic Bone**.

## Fonts

The theme uses the Kinetic fonts: JetBrains Mono for code, Inter for text, IBM Plex Sans Thai for Thai and Anton for titles. Install them from Google Fonts. The extension sets them as default settings; values in your own `settings.json` win.

## What a theme cannot do

VS Code themes cannot change UI fonts, corners or motion. Those are in the optional `extras/effects/kinetic.css` in the repository.

## Design source

Colors come only from `design/tokens.json`. After a change, run `node scripts/build.js`.
