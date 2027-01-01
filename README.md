# Matchbox for Serpantinum

A focus timer you light. Strike a match, work while it burns, and put it back into the box. The burnt matches are your day.

![A burning match above a box of matches, some of them burnt](preview.png)

## Install

You need Serpantinum 2.8.3 or newer, and no other programs.

```sh
serpantinum plugin install Hamza-Abdelmoumene/serpantinum-matchbox
```

Then right click the desktop and add **Matchbox**, or add **Burning match** to the bar in **Settings → Bar → General**.

## Use

- Click the box to strike a match. It burns for 25 minutes, and the flame walks along the stick.
- Click the burning match, or the bar module, to open the box: write what the match is for, choose the minutes, or blow it out.
- When it has burned down you get a notification, with buttons for a break and for the next match.
- A match you blow out goes back into the box as well, with the minutes it burned. Less than one minute is forgotten.

A match goes on burning when you log out or restart, so a long break is honest too.

## Settings

| Setting | |
| --- | --- |
| A match burns for, a break lasts | In minutes |
| Matches in a box | How many you want to burn in a day |
| Mute notifications while a match burns | Only if they were not muted already, and they come back afterwards |
| The flame moves | Off: a still flame, for a little less battery |

## Good to know

The matches of the last 400 days are in `~/.local/share/serpantinum/plugin-data/hamza-abdelmoumene.matchbox/box.json`. Nothing leaves your computer. On the lock screen the text of a match is left out.

| Permission | Why |
| --- | --- |
| Read, clear and mute notifications | Only to mute them while a match burns, if you switch that on. Nothing is read |

## From the terminal

```sh
serpantinum plugin ipc hamza-abdelmoumene.matchbox strike 25
serpantinum plugin ipc hamza-abdelmoumene.matchbox blow
serpantinum plugin ipc hamza-abdelmoumene.matchbox status
serpantinum plugin ipc hamza-abdelmoumene.matchbox box
```

## License

MIT. By Hamza-Abdelmoumene. [Serpantinum](https://github.com/ilyamiro/serpantinum) is by ilyamiro.
