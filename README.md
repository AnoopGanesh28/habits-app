# Habits

A small, dark habit tracker in one HTML file. It runs as a desktop window on Windows and as a Home Screen app on iPhone.

- Tick habits by day, slide to any date, see the month at a glance, and keep streaks.
- Works offline. Everything is stored on the device.
- Optional sync between devices through one JSON file in a **private** GitHub repository.

No habits or personal data are stored in this repository.

## Windows

Run `Add to Desktop.cmd` to create a desktop shortcut that opens the tracker in its own window. It needs Microsoft Edge.

## iPhone

Open the hosted page in Safari, tap Share, then **Add to Home Screen**.

## Sync

1. Create an empty private repository for your data.
2. Create a fine-grained personal access token that can access only that repository, with **Contents: Read and write**.
3. In the app, open **Edit**, then **Set up sync**, and enter the repository and token. Repeat on each device.

To show your own picture at the top, put a `hero.jpg` (landscape, under 1 MB) in the same private repository.

The token is kept on the device. Changes merge one tick at a time, and the newest change to the same tick wins.

## Fonts

`fonts/` holds small subsets of Yuji Boku, Shippori Mincho B1 and Zen Kaku Gothic New, all under the [SIL Open Font License 1.1](https://openfontlicense.org).
