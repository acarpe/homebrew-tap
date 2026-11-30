# acarpe/tap

Personal Homebrew tap for software that has no formula or cask in Homebrew itself.

| Name | Type | What it installs | Updates |
|---|---|---|---|
| `herdrup` | formula | [jerryfane/herdr](https://github.com/jerryfane/herdr), the herdr fork with the APIs the [herdrup](https://herdrup.app) apps need. Installs a `herdr` binary, so it conflicts with Homebrew's `herdr`. | A daily GitHub Action points the formula at the newest preview build. |
| `capybar` | cask | [CapyBar](https://github.com/stepn1k/CapyBar), a menu bar manager for macOS 27. | The app updates itself, so the cask stays at the version it first installs and needs no bumps. |

## Install

Homebrew only loads taps you trust:

```sh
brew tap acarpe/tap
brew trust --tap acarpe/tap
brew install acarpe/tap/herdrup && brew pin herdrup
brew install --cask acarpe/tap/capybar
```

In a Brewfile:

```ruby
tap "acarpe/tap", trusted: true
brew "acarpe/tap/herdrup"
cask "acarpe/tap/capybar"
```

`brew bundle` does not pin anything, so run `brew pin herdrup` once on a new machine.

## herdrup

Keep `herdrup` pinned. Each upgrade replaces the `herdr` binary on disk, but the running server keeps the old build until it restarts, and restarting closes every agent and terminal in herdr. Pinned, a routine `brew upgrade` leaves it alone and you choose when to update:

```sh
brew herdrup-update          # brew update, unpin, upgrade, pin again
herdr server stop && herdr   # from a terminal outside herdr
```

To go back to upstream herdr:

```sh
herdr server stop
brew unpin herdrup && brew uninstall herdrup && brew install herdr
herdr
```

The herdrup apps connect over SSH. On the Mac, turn on Remote Login (System Settings → General → Sharing), connect Tailscale on both devices, then run `herdr pair`.

## Maintenance

- `.github/workflows/bump-herdrup.yml` runs daily at 05:23 UTC. It runs `bin/bump-herdrup`, which reads the fork's [preview manifest](https://raw.githubusercontent.com/jerryfane/herdr/master/distribution/preview.json) and rewrites the version, URLs and checksums. When the build changed, the job runs `brew style`, `brew audit`, `brew install` and `brew test` on macOS, and commits only if all of them pass. A failed run sends an email. Starting it by hand (`gh workflow run "bump herdrup"`) runs the checks even when there is no new build.
- For a newer build right away, run `bin/bump-herdrup --push` in this repo, then `brew herdrup-update`.
- `.github/workflows/tests.yml` runs `brew style` and `brew audit` on every push.

The formula version is the manifest's base version plus its build time (`0.9.5-preview.20261130122059`). The fork's build ids end in a commit hash, which does not sort.

## Adding software

1. Look for an existing package first: `brew search <name>`, `brew info <name>`, and the project's README or releases for an upstream tap.
2. Check whether a Brewfile entry other than a formula fits: `mas` for App Store apps, `uv`, `cargo`, `go` or `npm` for language packages. Language runtimes come from mise, not Homebrew.
3. Pick the type. A GUI app (`.app`, `.dmg`, `.pkg`) becomes a cask in `Casks/`; a command-line tool becomes a formula in `Formula/`. `brew create --tap acarpe/tap <url>` (add `--cask` for a cask) writes a starting file.
4. Prefer the project's prebuilt, signed release over building from source. Read the binary's checksum from the release when the project publishes one.
5. Pick the update style:
   - The app updates itself: pin `version` and `sha256` once, add `auto_updates true` and a `livecheck` block, and leave it; brew never reinstalls it. `version :latest` with a `releases/latest/download/<file>` URL also works for a `.dmg`, but `brew style` rejects that URL for a `.zip`.
   - Tagged releases: pin `version` and `sha256`, add a `livecheck` block, and bump with `brew bump-formula-pr --write-only` or `brew bump-cask-pr --write-only`.
   - Several builds a day: a bump script plus a scheduled workflow, like `herdrup`.
6. Check it: `brew style acarpe/tap`, `brew audit --strict --new <name>`, then a real install and `brew test <name>` for formulae.
7. Add the line to `~/Brewfile`, commit with the GitHub noreply address, and push.
8. Once a project has 75 stars (or 30 forks or 30 watchers) and is 30 days old, it may also be accepted by Homebrew itself; then switch the Brewfile line and delete the tap's copy.
