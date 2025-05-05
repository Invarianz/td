#!/bin/sh
# Exit codes
EX_USAGE=1
EX_TD_NOT_SET=2
EX_DATE_INVALID=3
EX_FILE_NOT_FOUND=4
EX_TMP_NOT_CREATED=5

NWIDTH=80

if [ -z "$TD" ]; then
	echo "Error: TD environment variable not set" >&2
	exit $EX_TD_NOT_SET
fi

[ -d "$TD" ] || mkdir -p "$TD"

td_usage() {
	echo "usage: $(basename "$0") [-T] [-t yymmdd]"
	echo "-t edit todo"
	echo "-T edit today todo"
}

td_template() { # $1: day
	title="Todos"
	whitespace=$(( NWIDTH - ${#title} - ${#1} ))
	cat <<-EOF
		${title}$(printf %${whitespace}s)${1}
		$(printf "%${NWIDTH}s" | tr " " "=")

		- [ ]
	EOF
}

td_create() { # $1: day
	if [ ! -f "$TD/${1}.md" ]; then
		td_template "${1}" > "$TD/${1}.md" || exit $?
	fi
}

td_migrate_open_file() { # $1: today
	today_file="$TD/$1.md"
	if [ ! -f "$today_file" ]; then
		echo "Error: $1.md does not exist yet." >&2
		exit $EX_FILE_NOT_FOUND
	fi

	# Exit early if directory is empty
	set -- "$TD"/*.md
	[ "$1" = "$TD/*.md" ] && exit $EX_FILE_NOT_FOUND
	for file in "$TD"/*.md; do
		[ "$file" = "$today_file" ] && continue
		td_migrate_open_file_line "$file" "$today_file"
	done
}

td_migrate_open_file_line() { # $1: old_file, $2: today_file
	move_state=0
	tmp=$(mktemp) || exit $EX_TMP_NOT_CREATED
	trap 'rm -f "$tmp"' EXIT INT HUP TERM
	old_file=$(basename "$1")
	while IFS= read -r line || [ -n "$line" ]; do
		case "$line" in
		"- [ ]"*|"- [w]"*)
			echo "Found open todos in $old_file:" >&2
			echo "$line" >&2
			printf "Move these to today? [y/n/x/r] " >&2
			IFS= read -r reply </dev/tty
			case "$reply" in
			[yY]) move_state=1 ;; # Move
			[nN]) move_state=0 ;; # Keep
			[xX]) move_state=2 ;; # Mark as done
			[rR]) move_state=3 ;; # Remove (i.e. don't move to tmp)
			*)
				echo "Error: Invalid choice, skipping" >&2
				move_state=0
			;;
			esac
			[ $move_state -eq 1 ] && echo "$line" >> "$2"
			[ $move_state -eq 0 ] && echo "$line" >> "$tmp"
			[ $move_state -eq 2 ] && td_mark_done "$line" >> "$tmp"
		;;
		[[:space:]]*)
			[ $move_state -eq 1 ] && echo "$line" >> "$2"
			[ $move_state -eq 0 ] && echo "$line" >> "$tmp"
			[ $move_state -eq 2 ] && td_mark_done "$line" >> "$tmp"
		;;
		*)
			move_state=0
			echo "$line" >> "$tmp"
		;;
		esac
	done < "$1"
	mv "$tmp" "$1"
}

td_mark_done() { # $1: line
	case "$line" in
	*"- [ ]"*|*"- [w]"*) echo "$line" | sed 's/\[ \]/[x]/' ;;
	*) echo "$line" ;;
	esac
}

VIEWER='cat'
if command -v mdcat >/dev/null; then
	VIEWER="mdcat --columns $NWIDTH"
fi

# Default behavior if no command line argument
[ $# -eq 0 ] && set -- -T
while getopts et:T option; do
	case "$option" in
	e)
		VIEWER="${EDITOR:-vi}"
	;;
	t) # Choosen todo
		day="${OPTARG%%.*}"
		case $day in
		[2-9][0-9][0-1][0-9][0-3][0-9])
			:
		;;
		*)
			echo "Error: Day needs 6 digits YYMMDD" >&2
			exit $EX_DATE_INVALID
		;;
		esac
		td_create "$day"
		td_migrate_open_file "$day"
		$VIEWER "$TD/${day}.md"
	;;
	T) # Daily todo
		day=$(date +%y%m%d)
		td_create "$day"
		td_migrate_open_file "$day"
		$VIEWER "$TD/${day}.md"
	;;
	\?)
		td_usage >&2
		exit $EX_USAGE
	;;
	esac
done
