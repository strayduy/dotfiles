# Keep user-installed commands on PATH without adding duplicate entries.
case ":${PATH-}:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin${PATH:+:$PATH}" ;;
esac

fleeting() (
    token_file="$HOME/.config/fleeting/token.env"
    if [ -r "$token_file" ]; then
        . "$token_file" || exit
        export DIGITALOCEAN_ACCESS_TOKEN
    fi
    command fleeting "$@"
)
