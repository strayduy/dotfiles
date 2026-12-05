# Netbook dotfiles

This branch sets up a 32-bit Alpine Linux 3.24 netbook to manage and connect
to DigitalOcean droplets with `fleeting`. Development stays on the droplet.

## Install the dotfiles

Make sure that the Alpine 3.24 `community` repository is enabled in
`/etc/apk/repositories`. It provides `github-cli` (the `gh` command).

With chezmoi already installed, run these commands as your regular user:

```sh
chezmoi init --branch netbook https://github.com/strayduy/dotfiles.git
chezmoi apply --dry-run --verbose
chezmoi apply
```

The installer uses `doas` or `sudo` to install the packages. If the netbook
has neither tool, the installer prints a command to run as root. After you
install the packages as root, run `chezmoi apply` again as your regular user.

Open a new login shell after applying. The managed hook in
`~/.profile` loads `~/.config/netbook/profile.sh` without replacing the
rest of your profile. The hook adds `~/.local/bin` to `PATH` and loads
the DigitalOcean token only when you run `fleeting` through the shell.

## Build fleeting

Clone or update `selfhosted-scripts` on the netbook. From the checkout, run:

```sh
cd client/digitalocean/fleeting
CARGO_PROFILE_RELEASE_LTO=false cargo build --release --locked -j 1
install -Dm755 target/release/fleeting "$HOME/.local/bin/fleeting"
fleeting --help
```

The build runs one job at a time to limit memory use. If it fails because the
netbook lacks memory, try a 32-bit Alpine environment on a faster machine.
Copy the resulting binary to the netbook and test it there.

## Set up access

1. Generate a netbook-specific SSH login key. Add its public key to
   DigitalOcean. For an existing droplet or a snapshot that does not install
   the new key for your login user, authorize the public key for that user
   before relying on the netbook.
2. Run `fleeting init`. Use the DigitalOcean name for the netbook's login key
   and set the SSH user, port, and identity path to match the droplet.
   Set the tag and snapshot prefix to match your sandbox resources.
3. Create a dedicated DigitalOcean token. Give it only the permissions
   that `fleeting` needs: read images and SSH keys, list and manage
   droplets, and run and read droplet actions for power and snapshots.
4. Set up a separate GitHub key. Run `gh auth login`, then
   `fleeting setup-github`. If the command reports a missing scope, run
   `gh auth refresh -h github.com -s admin:public_key` and retry.

Create the token file with private permissions before adding the token:

```sh
mkdir -p "$HOME/.config/fleeting"
(umask 077; touch "$HOME/.config/fleeting/token.env")
chmod 600 "$HOME/.config/fleeting/token.env"
```

Open `~/.config/fleeting/token.env` in an editor and add this line with your token:

```sh
export DIGITALOCEAN_ACCESS_TOKEN='your-token-here'
```

Keep this file and both SSH private keys out of Git and chezmoi. The token
file is plain text. Do not type the export command at the shell prompt,
where it can end up in shell history.

## Test the workflow

1. Run `fleeting list-snapshots` and `fleeting list-droplets`. Try
   `fleeting --dry-run create-droplet` before creating a disposable droplet.
   A dry run does not test write permissions.
2. Connect with `fleeting connect-droplet`. On the droplet, run
   `ssh -T git@github.com` and look for the successful authentication message.
   Use an SSH remote such as `git@github.com:OWNER/REPO.git` for
   `git fetch` and a push to a test branch.
3. Take a snapshot and check that it appears before destroying the test
   droplet. Push or save any work first. Destroying a droplet deletes its
   disk, and the test snapshot remains until you remove it separately.

Only the separate GitHub key is forwarded. The droplet can use that key
while you are connected. Only forward it to droplets you trust, and use
`--no-forward-agent` when you do not need GitHub access.
