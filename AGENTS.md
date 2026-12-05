# netbook branch

This branch manages a 32-bit Alpine Linux SSH client with chezmoi. The target
is Alpine 3.24 x86. Keep the default shell and do development on the droplet.

- Keep the package list in `run_once_before_10-install-packages.sh.tmpl`
  limited to Git, OpenSSH, Rust build tools, and the GitHub CLI.
- Preserve existing login setup in `modify_dot_profile`. Put the managed
  shell code in `dot_config/netbook/profile.sh`. Use syntax that Alpine's
  default shell, BusyBox ash, supports.
- Build and update `fleeting` outside of `chezmoi apply`.
- Do not track the DigitalOcean token or any SSH private keys. Never print
  the token during tests.
- Test the installer template and login changes before applying on the
  netbook. Use a temporary destination on other machines.
