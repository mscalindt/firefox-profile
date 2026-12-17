set -e

LC_ALL=C
export LC_ALL

[ "$1" ] || { printf "%s\n" '$1/NAME is empty.'; exit 2; }
case "$1" in
    *[!A-Za-z0-9_.]* | '.' | '..') printf "%s\n" 'Bad $1/NAME.'; exit 2 ;;
esac

FILE=$(cat "$HOME/.mozilla/firefox/profiles.ini" && printf "%s" .)
FILE="${FILE%.}"
NEW_FILE=$(
    PROPS=; PROF_FLAG=; DROP_FLAG=

    # hold a profile in $PROPS and:
    # - delete if it matches $1 (test against `Path` key);
    # - or spit it out before the next section header string.
    printf "%s" "$FILE" | { while IFS= read -r LINE || [ "$LINE" ]; do
        case "$LINE" in
            '['*)
                if [ "$DROP_FLAG" ]; then
                    PROPS=; PROF_FLAG=; DROP_FLAG=
                elif [ "$PROF_FLAG" ]; then
                    printf "%s" "$PROPS"
                    PROPS=; PROF_FLAG=
                fi
            ;;
        esac

        if [ "$DROP_FLAG" ]; then
            continue
        fi

        case "$LINE" in
            '[Profile'*)
                PROPS="$PROPS$LINE
"
                PROF_FLAG=1
                continue
            ;;
        esac

        case "$LINE" in
            "Path=$1")
                if [ "$PROF_FLAG" ]; then
                    PROPS=; PROF_FLAG=; DROP_FLAG=1
                    continue
                fi
            ;;
        esac

        if [ "$PROF_FLAG" ]; then
            PROPS="$PROPS$LINE
"
            continue
        fi

        printf "%s\n" "$LINE"
    done

    if [ "$PROF_FLAG" ]; then
        printf "%s" "$PROPS"
    fi

    printf "%s" .; }
)
NEW_FILE="${NEW_FILE%.}"

if [ "$NEW_FILE" != "$FILE" ]; then
    rm -rf "$HOME/.mozilla/firefox/$1"
    printf "%s\n" "$NEW_FILE" > "$HOME/.mozilla/firefox/profiles.ini"
else
    printf "%s\n" "No profile configuration found in profiles.ini for '$1'"
    exit 1
fi
