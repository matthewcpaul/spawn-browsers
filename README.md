# spawn-browsers

Open the same URL in several Google Chrome windows at once, each in its own
throwaway profile. Every window has separate cookies, storage, and sign-in
state, and none of them touch your normal Chrome profile.

Two commands:

- `spawn <url> [count]` opens the windows, tiled in a grid.
- `killprofiles` closes all of them and deletes their profiles.

## Requirements

- macOS
- Google Chrome, installed in `/Applications`
- zsh (the macOS default shell)

## Install

```zsh
git clone https://github.com/matthewcpaul/spawn-browsers.git
cd spawn-browsers
./install.sh
source ~/.zshrc
```

- `install.sh` copies the two scripts into `~/scripts` and adds these lines to
`~/.zshrc` if they are not already there:

```zsh
# spawn chrome profile helpers
alias spawn='~/scripts/spawn.sh'
alias killprofiles='~/scripts/kill-chrome-profiles.sh'
```

- `source ~/.zshrc` loads the aliases into the current terminal (closing and opening a new terminal does the same thing, so you don’t need to load these aliases again in the future)

- It is safe to run `./install.sh` again, which is also how you update after a `git pull` if there are future updates to this project.

## Usage

Open 6 windows:

```zsh
spawn "https://example.com" 6
```

Keep the quotes around the URL so the shell does not misread `?` or `&`. The
count is optional and defaults to 4.

Run it again to add another batch. Windows from earlier runs stay open, and
the new batch gets new profiles rather than reusing the ones already running:

```zsh
spawn "https://example.com" 6   # opens profiles 1-6
spawn "https://example.com" 6   # opens profiles 7-12
```

Close everything and start clean:

```zsh
killprofiles
```

## How it works

- Each window is launched with its own `--user-data-dir`, at
  `/tmp/chrome-profile-1`, `/tmp/chrome-profile-2`, and so on. Chrome treats
  each directory as a separate browser.
- Before opening anything, `spawn` checks which of those profiles already
  belong to a running Chrome and skips them.
- The grid is sized from your main display: columns are the square root of the
  count, rounded up.
- `killprofiles` quits only the Chrome processes started with one of those
  profile directories, then deletes `/tmp/chrome-profile-*`. Your normal
  Chrome windows are left alone.

## Limits

- Chrome will not make a window narrower than about 500px. On a 1512px-wide
  laptop display, 6 windows tile cleanly; with more, they overlap.
- A second batch is tiled from the top-left again, so it covers the first.
- The windows are isolated from each other in the browser only. They share
  your IP address and the same device fingerprint.
- `/tmp` is cleared on reboot, so the profiles do not survive a restart.

## Uninstall

```zsh
killprofiles
rm ~/scripts/spawn.sh ~/scripts/kill-chrome-profiles.sh
```

Then delete the three `spawn chrome profile helpers` lines from `~/.zshrc`.
