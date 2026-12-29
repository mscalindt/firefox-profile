set -e

case "$#" in
    1) ;;
    *) echo "Expected 1 argument; got $#."; exit 2 ;;
esac
[ "$1" ] || { echo '$1/PREV_COMMIT is empty.'; exit 2; }

DATE=$(date +%Y%m%d)
LOG=$(git log --pretty=format:'%h %s' --no-decorate "$1..HEAD")

git commit -e -s -m "$DATE

$LOG"
