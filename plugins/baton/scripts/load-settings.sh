#!/bin/sh
here=$(cd "$(dirname "$0")/.." && pwd)
personal="$HOME/.claude/baton.md"
project=.claude/baton.md
[ "$personal" -ef "$project" ] && project=

sed -n '/^# Shipped settings$/,$p' "$here/reference/run-config.md"
for f in "$personal" $project; do
  [ -f "$f" ] || continue
  printf '\n----- %s\n\n' "$f"
  cat "$f"
done

check() {
  for f in "$personal" $project; do
    [ -f "$f" ] && grep -nH -E "$1" "$f"
  done
}
sections=$(check '^## (Tracker|Categories|Forge|Review|References|Repositories)[[:space:]]*$')
entries=$(check '^- \*\*(code-review|wrap-up):\*\*')
gone=$(check '^- \*\*(post-handoff|has-handoff|fetch-handoff):\*\*')
doubled=$(check '^- \*\*(published|reviewed|stopped):\*\*.*op: comment')
[ -z "$sections$entries$gone$doubled" ] && exit 0

echo
echo "STOP: baton.md holds settings that changed in baton 1.0.0."
[ -n "$sections" ] && printf '\nMove each of these sections to track.md beside this baton.md, under the same heading. A stack-link entry in ## Forge goes to ## Workflow in baton.md instead:\n%s\n' "$sections"
[ -n "$entries" ] && printf '\nMove each of these entries to ## Workflow in track.md beside this baton.md:\n%s\n' "$entries"
[ -n "$gone" ] && printf '\nDelete each of these entries. Handoffs are always posted with track'"'"'s comment operation:\n%s\n' "$gone"
[ -n "$doubled" ] && printf '\nRemove the comment step from each of these entries, or set it to none. Every run report is already posted as a comment:\n%s\n' "$doubled"
exit 1
