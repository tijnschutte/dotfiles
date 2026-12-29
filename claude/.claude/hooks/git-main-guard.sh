#!/usr/bin/env bash
# PreToolUse hook for Bash: asks before a git command adds commits to main.
#
# A commit on any other branch, or in a worktree on another branch, falls through
# to the normal permission flow. A permission rule matches the command text only
# and cannot see the branch, so this check is a hook.
#
# The hook asks in three cases:
#   1. The command moves main without a checkout (fetch or push X:main, branch -f,
#      update-ref).
#   2. The command adds commits, and main is the branch in the directory it runs in.
#   3. The command adds commits, and the hook cannot tell where they land.
# It never denies and never allows. It only asks, or stays silent.

input="$(cat)"
cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)"
cwd="$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)"
# Without jq the fields are unknown: match on the raw input instead.
[ -n "$cmd" ] || cmd="$input"
[ -n "$cwd" ] || cwd="$PWD"

case "$cmd" in *git*) ;; *) exit 0 ;; esac

ask() {
  reason="$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')"
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"%s"}}\n' "$reason"
  exit 0
}

has() { printf '%s\n' "$cmd" | grep -qE -- "$1"; }

ws='[[:space:]]'
protected='(main|master)'
# What may follow a word that ends an argument.
end="($ws|[;&|)\"']|\$)"

# 1. Main moves without a checkout.
has "(^|[^[:alnum:]_-])git($ws.*)?$ws(fetch|push)$ws.*:(refs/heads/)?$protected$end" &&
  ask "This command updates main from another ref."
has "(^|[^[:alnum:]_-])git($ws.*)?${ws}branch$ws.*(-f|--force|-M|-C)$ws.*$protected$end" &&
  ask "This command moves the main branch."
has "(^|[^[:alnum:]_-])git($ws.*)?${ws}update-ref$ws.*refs/heads/$protected$end" &&
  ask "This command moves the main branch."

# 2 and 3 apply only to a command that adds commits.
has "(^|[^[:alnum:]_-])git($ws[^;&|]*)?$ws(commit|merge|cherry-pick|revert|rebase|pull|am)$end" || exit 0

has "(^|[^[:alnum:]_-])git($ws[^;&|]*)?$ws(checkout|switch)$ws([^;&|]*$ws)?$protected$end" &&
  ask "This command switches to main and then adds commits."

has "(--git-dir|--work-tree|GIT_DIR=|GIT_WORK_TREE=)" &&
  ask "This command adds commits in a repository the hook cannot resolve."

# Every directory the command may run git in: the shell's own, each cd target,
# and each git -C target. The shell's own directory does not count when the
# command starts with a cd, or when every git call that adds commits has a -C.
adds="(^|[^[:alnum:]_-])git($ws[^;&|]*)?$ws(commit|merge|cherry-pick|revert|rebase|pull|am)$end"
dirs=()
if [[ "$cmd" =~ ^[[:space:]]*cd[[:space:]] ]]; then
  :
elif printf '%s\n' "$cmd" | sed -E "s/git$ws+-C$ws[^;&|]*//g" | grep -qE -- "$adds"; then
  dirs=("$cwd")
fi
while IFS= read -r target; do
  [ -n "$target" ] && dirs+=("$target")
done < <(
  printf '%s\n' "$cmd" |
    grep -oE -- "((^|[;&|(]|$ws)(cd|pushd)|$ws-C)$ws+[^;&|[:space:]]+" |
    sed -E "s/^.*$ws+//"
)

for dir in "${dirs[@]}"; do
  dir="${dir%\"}" dir="${dir#\"}" dir="${dir%\'}" dir="${dir#\'}"
  case "$dir" in
    *'$'* | *'`'*) ask "This command adds commits in a directory the hook cannot resolve: $dir" ;;
    '~') dir="$HOME" ;;
    '~/'*) dir="$HOME/${dir#\~/}" ;;
    /*) ;;
    *) dir="$cwd/$dir" ;;
  esac
  [ -d "$dir" ] || ask "This command adds commits in a directory the hook cannot resolve: $dir"
  branch="$(git -C "$dir" symbolic-ref --short -q HEAD 2>/dev/null)"
  case "$branch" in
    main | master) ask "This command adds commits to $branch in $dir." ;;
  esac
done

exit 0
