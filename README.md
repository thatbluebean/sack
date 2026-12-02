# sack

a silly copy and paste thing for the terminal. written in bash because i love bash.

you stuff files into the sack, go somewhere else, and dump them out. it cuts, it doesn't copy, so the files are gone from where they were. stuff too many in and the sack bursts.

```console
$ sack add notes.txt report.pdf draft.md
Stuffed notes.txt into the sack.
report.pdf has been swallowed by the sack.
Pocketed draft.md. Sneaky.
[3/15] Plenty of room left.

$ cd ~/somewhere/else

$ sack peek
You peer into the sack...
  1. draft.md
  2. report.pdf
  3. notes.txt

$ sack dump
Out tumbles draft.md.
Plop! report.pdf falls out.
Out you go, notes.txt.
Dumped 3 items. The sack is empty now.
```

## install

needs bash 4.4+ and a normal linux.

```sh
git clone https://github.com/YOUR-USERNAME/sack.git
cd sack
make install
```

it goes in `~/.local` so no sudo. make sure `~/.local/bin` is on your PATH. want it system wide, `sudo make install PREFIX=/usr/local`. `make uninstall` removes it. or skip all that and run `./sack` from the repo.

## commands

| command            | what it does                                               |
| ------------------ | ---------------------------------------------------------- |
| `sack add <file>…` | cut files into the sack. globs work, `sack add *.png`      |
| `sack peek`        | top 3 items, newest first                                  |
| `sack dump`        | everything out into the current directory, sack ends empty |
| `sack rummage`     | one random item out into the current directory             |
| `sack shake`       | shuffles the sack so peek shows 3 different items          |
| `sack weigh`       | how many items are in there                                |

## rules

- cut, not copy.
- files only. no directories, no symlinks. `sack add *` skips the directories and adds the rest.
- no duplicate names. if the sack already has a `notes.txt`, rename yours first. same goes for two files with the same name in one add.
- the sack bursts the second it hits 15 files. everything spills out into the current directory, so it only holds 14 safely. if an add is still going when it bursts, the files that didn't make it in stay where they were.
- dump, rummage and bursts never overwrite. if the name already exists in the current directory, that file stays in the sack.

## config

| variable        | default               | what it does                       |
| --------------- | --------------------- | ---------------------------------- |
| `SACK_CAPACITY` | `15`                  | how many files make it burst       |
| `SACK_DIR`      | `~/.local/share/sack` | where the sack lives               |
| `NO_COLOR`      | unset                 | set it to turn colors off          |

colors only show up in a terminal, so piping is fine.

## completions

`make install` puts them in `~/.local/share`. you might need one more step.

- bash: works if you have bash-completion. if not, `source completions/sack.bash` in your `.bashrc`.
- zsh: add `fpath=(~/.local/share/zsh/site-functions $fpath)` to `.zshrc` before `compinit`.
- fish: `cp completions/sack.fish ~/.config/fish/completions/`

## how it works

the sack is a folder, `~/.local/share/sack/items/`, and an `index` file that keeps the order things went in. that's how peek knows what's on top and shake has something to shuffle.

```
sack                  entry point
lib/common.sh         config, colors, output
lib/store.sh          items folder and index
lib/flavor.sh         all the messages
lib/commands/*.sh     one file per command
completions/          bash, zsh, fish
```

## license

MIT, see [LICENSE](LICENSE).
