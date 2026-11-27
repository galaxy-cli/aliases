#!/bin/bash

# ~/.bash_aliases
cat << 'EOF' >> ~/.bash_aliases

# aliases
alias aliases="nano ~/.bash_aliases && source ~/.bash_aliases"

# go
go() {
    cd ~/"$1" 2>/dev/null || cd ~
    ls --color=auto
}

# news
news() {
    firefox apnews.com https://www.yahoo.com/news/ https://abcnews.com/
}

binlink() {
    local DEST_DIR="$HOME/.local/bin"
    local do_ls=0
    local do_cd=0
    local OPTIND=1
    local opt

    # Parse flags (-l, -c, -lc, -cl)
    while getopts ":lch" opt; do
        case "$opt" in
            l) do_ls=1 ;;
            c) do_cd=1 ;;
            h)
                echo "Usage: binlink [-l] [-c] [path/to/script.sh]"
                echo "  -l    List contents of $DEST_DIR"
                echo "  -c    Change directory to $DEST_DIR"
                return 0
                ;;
            \?)
                echo "Error: Invalid option -$OPTARG" >&2
                return 1
                ;;
        esac
    done
    shift $((OPTIND - 1))

    # Execute -c and/or -l if requested
    if [ "$do_cd" -eq 1 ] || [ "$do_ls" -eq 1 ]; then
        if [ ! -d "$DEST_DIR" ]; then
            echo "Error: '$DEST_DIR' does not exist yet." >&2
            return 1
        fi

        if [ "$do_cd" -eq 1 ]; then
            cd "$DEST_DIR" || return 1
        fi

        if [ "$do_ls" -eq 1 ]; then
            # Using 'command ls' avoids any weirdness if ls is aliased, 
            # or remove 'command' if you want your personal ls colors/aliases.
            ls -la "$DEST_DIR"
        fi

        # If no script path was also passed, we're done
        [ -z "$1" ] && return 0
    fi

    # Exit if no file is provided
    if [ -z "$1" ]; then
        echo "Error: Please provide a script path." >&2
        echo "Usage: binlink [-l] [-c] path/to/script.sh" >&2
        return 1
    fi

    # Get absolute path of the target file
    local TARGET_SRC
    if ! TARGET_SRC=$(realpath "$1" 2>/dev/null) || [ ! -f "$TARGET_SRC" ]; then
        echo "Error: File '$1' does not exist." >&2
        return 1
    fi

    # Make the source file executable if it isn't already
    if [ ! -x "$TARGET_SRC" ]; then
        echo "Making '$1' executable..."
        chmod +x "$TARGET_SRC" || return 1
    fi

    # Extract base filename, stripping trailing .sh (unless file is literally ".sh")
    local LINK_NAME
    LINK_NAME=$(basename "$TARGET_SRC")
    if [ "$LINK_NAME" != ".sh" ]; then
        LINK_NAME="${LINK_NAME%.sh}"
    fi
    local DEST_PATH="$DEST_DIR/$LINK_NAME"

    # Create destination directory if missing
    mkdir -p "$DEST_DIR"

    # Refuse to clobber real files/directories that aren't symlinks
    if [ -e "$DEST_PATH" ] && [ ! -L "$DEST_PATH" ]; then
        echo "Error: '$DEST_PATH' already exists and isn't a symlink. Refusing to overwrite." >&2
        return 1
    fi

    # Create the symlink (-n prevents following a symlink if it points to a dir)
    ln -sfn "$TARGET_SRC" "$DEST_PATH"
    echo "Success: Linked '$LINK_NAME' to $DEST_DIR/"

    # Warn if destination isn't on PATH
    case ":$PATH:" in
        *":$DEST_DIR:"*) ;;
        *) echo "Warning: $DEST_DIR is not in your \$PATH, so '$LINK_NAME' won't be runnable by name yet." >&2 ;;
    esac
}
