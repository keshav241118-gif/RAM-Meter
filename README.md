# RAM Meter

Shows how much memory your Mac is using, right in the menu bar, like `10.36 GB`. It counts memory the same way as **Memory Used** in Activity Monitor and updates every second.

Activity Monitor itself updates every five seconds, so the two can differ for a moment. To see them move together, choose **View > Update Frequency > Very often (1 sec)** in Activity Monitor.

It's one small file of code with no windows and no settings, so it uses very little memory itself.

## What you need

- A Mac with **macOS 14 or later**. It's built and used on macOS 27. The code also compiles for Intel Macs, but hasn't been run on one.
- Apple's free Command Line Tools. If you don't have them, run this in Terminal and follow the window that opens:

```bash
xcode-select --install
```

## Install

Open Terminal and run these one at a time:

```bash
git clone https://github.com/keshav241118-gif/RAM-Meter.git
```

```bash
cd RAM-Meter
```

```bash
zsh build.sh
```

The number appears in your menu bar and comes back at every login. It needs no permissions and sends nothing anywhere.

## Update or remove

| To | Do this |
| --- | --- |
| Quit until next login | Click the number, then **Quit RAM Meter** |
| Open it again | Open RAM Meter from the Applications folder in your home folder |
| Update | In the RAM-Meter folder, run `git pull`, then `zsh build.sh` |
| Uninstall | In the RAM-Meter folder, run `zsh build.sh uninstall` |

If you can't see it, your menu bar may be full. Quit another menu bar app to make room.

## Licence

[MIT](LICENSE)
