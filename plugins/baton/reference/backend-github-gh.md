# GitHub backend over gh

The shipped `## Tracker`, `## Forge` and `## Review` sections as `gh` commands, replacing
the GitHub MCP entries in `backend-github.md`. Read only where `backend-github.md`'s route
check selects it. It defines those three sections and nothing else - `## Categories`,
`## Launcher` and `## Workflow` stay as `backend-github.md` gives them.

## REST fallback

Some sessions refuse GitHub GraphQL - every Claude Code cloud session does, answering
`HTTP 403: GitHub GraphQL is not available from Claude Code sessions` - and with it every `gh`
command built on GraphQL: `gh repo view`, `gh issue list|view|create|comment|close`,
`gh label list`, `gh pr view|create|edit|comment` and `gh api graphql`. `gh api` on a REST path
still works there.

So each entry below that runs such a command runs it first and keeps its stderr. Where that
stderr carries `GraphQL is not available`, the entry falls back to `gh api` REST calls that
print the same answer: the same fields under the same names where the first command prints
JSON, the URL where it prints a URL, and the same information where it prints text. The one
difference is `review-threads`' resolved state, under its note. `verify-checkout` falls back
to `git remote` instead, as the MCP route's entry does. Any other failure of the first command
prints its error and fails the entry, with no fallback.

The fallback is part of the entry, so the caller runs the entry as written and reads its exit
status as usual: **a refused GraphQL call is not a failure of the entry**, and no caller stops
on it or substitutes calls of its own.

Entries that are already REST - `fetch-handoff`, `reachable`, and most of `## Review` - carry
no fallback.

## Tracker

- **list-categories:**

  ```
  { e=$(gh label list --limit 100 2>&1 >&3); } 3>&1 || case $e in
    *"GraphQL is not available"*)
      gh api "repos/<owner>/<repo>/labels?per_page=100" --jq '.[] | "\(.name)\t\(.description // "")\t#\(.color)"' ;;
    *) printf '%s\n' "$e" >&2; false ;;
  esac
  ```

- **list-open:**

  ```
  { e=$(gh issue list -R <owner>/<repo> --state open --limit 500 2>&1 >&3); } 3>&1 || case $e in
    *"GraphQL is not available"*)
      p=1; k=0
      while :; do
        n=$(gh api "repos/<owner>/<repo>/issues?state=open&per_page=100&page=$p" --jq length) || break
        rows=$(gh api "repos/<owner>/<repo>/issues?state=open&per_page=100&page=$p" --jq '.[] | select(.pull_request | not) | "\(.number)\tOPEN\t\(.title)\t\([.labels[].name] | join(", "))\t\(.updated_at)"') || break
        if [ -n "$rows" ]; then
          printf '%s\n' "$rows" | head -n $((500 - k))
          k=$((k + $(printf '%s\n' "$rows" | wc -l)))
        fi
        if [ "$n" -lt 100 ] || [ "$k" -ge 500 ]; then p=0; break; fi
        p=$((p + 1))
      done
      [ "$p" -eq 0 ] ;;
    *) printf '%s\n' "$e" >&2; false ;;
  esac
  ```

- **list-mine:**

  ```
  { e=$(gh issue list -R <owner>/<repo> --assignee @me --state open --limit 100 --search "sort:created-asc" 2>&1 >&3); } 3>&1 || case $e in
    *"GraphQL is not available"*)
      me=$(gh api user --jq .login) && p=1 &&
      while :; do
        n=$(gh api "repos/<owner>/<repo>/issues?state=open&assignee=$me&sort=created&direction=asc&per_page=100&page=$p" --jq length) || break
        gh api "repos/<owner>/<repo>/issues?state=open&assignee=$me&sort=created&direction=asc&per_page=100&page=$p" --jq '.[] | select(.pull_request | not) | "\(.number)\tOPEN\t\(.title)\t\([.labels[].name] | join(", "))\t\(.updated_at)"' || break
        [ "$n" -lt 100 ] && p=0 && break
        p=$((p + 1))
      done
      [ "${p:-1}" -eq 0 ] ;;
    *) printf '%s\n' "$e" >&2; false ;;
  esac
  ```

- **create:**

  ```
  { e=$(gh issue create -R <owner>/<repo> --title "<title>" --label "<category>" --body-file <path> 2>&1 >&3); } 3>&1 || case $e in
    *"GraphQL is not available"*)
      gh api repos/<owner>/<repo>/issues -f title="<title>" -f "labels[]=<category>" -F body=@<path> --jq .html_url ;;
    *) printf '%s\n' "$e" >&2; false ;;
  esac
  ```

- **view:**

  ```
  { e=$({ gh issue view <id> -R <owner>/<repo> && gh issue view <id> -R <owner>/<repo> --comments; } 2>&1 >&3); } 3>&1 || case $e in
    *"GraphQL is not available"*)
      gh api repos/<owner>/<repo>/issues/<id> --jq '"title:\t\(.title)\nstate:\t\(.state | ascii_upcase)\nauthor:\t\(.user.login)\nlabels:\t\([.labels[].name] | join(", "))\nnumber:\t\(.number)\n--\n\(.body // "")"' && p=1 &&
      while :; do
        n=$(gh api "repos/<owner>/<repo>/issues/<id>/comments?per_page=100&page=$p" --jq length) || break
        gh api "repos/<owner>/<repo>/issues/<id>/comments?per_page=100&page=$p" --jq '.[] | "--\nauthor:\t\(.user.login)\n--\n\(.body)"' || break
        [ "$n" -lt 100 ] && p=0 && break
        p=$((p + 1))
      done
      [ "${p:-1}" -eq 0 ] ;;
    *) printf '%s\n' "$e" >&2; false ;;
  esac
  ```

- **close-fixed:**

  ```
  { e=$(gh issue close <id> -R <owner>/<repo> --reason completed 2>&1 >&3); } 3>&1 || case $e in
    *"GraphQL is not available"*)
      gh api -X PATCH repos/<owner>/<repo>/issues/<id> -f state=closed -f state_reason=completed --jq .html_url ;;
    *) printf '%s\n' "$e" >&2; false ;;
  esac
  ```

- **close-invalid:**

  ```
  { e=$(gh issue close <id> -R <owner>/<repo> --reason "not planned" 2>&1 >&3); } 3>&1 || case $e in
    *"GraphQL is not available"*)
      gh api -X PATCH repos/<owner>/<repo>/issues/<id> -f state=closed -f state_reason=not_planned --jq .html_url ;;
    *) printf '%s\n' "$e" >&2; false ;;
  esac
  ```

- **comment:**

  ```
  { e=$(gh issue comment <id> -R <owner>/<repo> --body-file <path> 2>&1 >&3); } 3>&1 || case $e in
    *"GraphQL is not available"*)
      gh api repos/<owner>/<repo>/issues/<id>/comments -F body=@<path> --jq .html_url ;;
    *) printf '%s\n' "$e" >&2; false ;;
  esac
  ```

- **fetch-handoff:**   gh api repos/<owner>/<repo>/issues/comments/<comment-id> --jq .body
- **reachable:**       gh api user

`comment` prints the created comment's URL on stdout, on either branch, and that is the locator
`post-handoff` reports. Do not re-derive it by listing an issue's comments.

`list-open` is capped at 500 issues on both branches. `list-categories` carries a
limit, and returns every label.

The REST branches of `list-open`, `list-mine` and `view` page by `page=N` rather than
`--paginate`, which the cloud environment's own guidance warns can stop after the first page
without an error. The lists print number, state, title, labels and update time, tab-separated,
as `gh issue list` does. The `issues` path returns pull requests as well, and the lists drop
them.

`view` prints the issue's title, state, author, labels and number, its body, then each
comment's author and body in the order they were posted. Both branches carry that
information, in different layouts.

`create` drops `--label "<category>"`, and its fallback's `-f "labels[]=<category>"`, where
`<category>` is empty, and runs the rest of the command as written. Its fallback reads the body
with `-F body=@<path>`, which sends the file's text as a string.

`gh auth status` reports failure in every cloud session: it validates the literal
`GH_TOKEN`, which the proxy leaves as the sentinel `proxy-injected` while substituting
real credentials on outbound requests. `reachable` is the check that works.

## Forge

- **verify-checkout:**

  ```
  { e=$(gh repo view --json nameWithOwner -q .nameWithOwner 2>&1 >&3); } 3>&1 || case $e in
    *"GraphQL is not available"*)
      { git remote get-url upstream 2>/dev/null || git remote get-url origin; } | sed -E 's#\.git$##; s#.*[/:]([^/:]+/[^/]+)$#\1#' ;;
    *) printf '%s\n' "$e" >&2; false ;;
  esac
  ```

- **pr-create:**
  - ```
    { e=$(gh pr create --draft --title "<title>" --base "<pr-base>" --body-file <path> 2>&1 >&3); } 3>&1 || case $e in
      *"GraphQL is not available"*)
        gh api repos/<owner>/<repo>/pulls -f title="<title>" -f head="<head-owner>:<branch>" -f base="<pr-base>" -F body=@<path> -F draft=true --jq .html_url ;;
      *) printf '%s\n' "$e" >&2; false ;;
    esac
    ```
  - ```
    { e=$(gh pr edit <pr-url> --add-label "<category>" 2>&1 >&3); } 3>&1 || case $e in
      *"GraphQL is not available"*)
        gh api repos/<owner>/<repo>/issues/<pr-number>/labels -f "labels[]=<category>" --jq 'map(.name) | join(", ")' ;;
      *) printf '%s\n' "$e" >&2; false ;;
    esac
    ```
- **stack-link:**      none
- **pr-view:**

  ```
  { e=$(gh pr view <id> --json number,url,title,body,author,state,headRefName,headRefOid,headRepositoryOwner,isDraft 2>&1 >&3); } 3>&1 || case $e in
    *"GraphQL is not available"*)
      n="<id>"
      o=$(git remote get-url origin | sed -E 's#\.git$##; s#.*[/:]([^/:]+/[^/]+)$#\1#')
      [ -n "$n" ] || n=$(gh api "repos/<owner>/<repo>/pulls?state=open&per_page=100" --jq '[.[] | select(.head.ref == "<branch>" and ((.head.repo.owner.login // "") | ascii_downcase) == ("<head-owner>" | ascii_downcase))] as $a
          | if ($a | length) <= 1 then ($a[0].number // empty)
            else [$a[] | select((.head.repo.full_name // "" | ascii_downcase) == ("'"$o"'" | ascii_downcase))] as $b
            | if ($b | length) == 1 then $b[0].number
              else error("pull requests \([$a[].number] | map(tostring) | join(", ")) all match <branch>; cannot tell them apart") end
            end')
      [ -n "$n" ] && gh api "repos/<owner>/<repo>/pulls/$n" --jq '{number, url: .html_url, title, body: (.body // ""), author: {login: .user.login}, state: (if .merged_at then "MERGED" else (.state | ascii_upcase) end), headRefName: .head.ref, headRefOid: .head.sha, headRepositoryOwner: {login: .head.repo.owner.login}, isDraft: .draft}' ;;
    *) printf '%s\n' "$e" >&2; false ;;
  esac
  ```

- **pr-issues:**       op: pr-view <id>
- **pr-update:**

  ```
  { e=$(gh pr edit <id> --body-file <path> 2>&1 >&3); } 3>&1 || case $e in
    *"GraphQL is not available"*)
      gh api -X PATCH repos/<owner>/<repo>/pulls/<id> -F body=@<path> --jq .html_url ;;
    *) printf '%s\n' "$e" >&2; false ;;
  esac
  ```

- **closes:**          Closes <owner>/<repo>#<id>
- **refs:**            Refs <owner>/<repo>#<id>

`pr-create` returns its first command's stdout, the pull request's URL, and the second command
takes that URL as `<pr-url>`, and its last path segment as `<pr-number>`. Skip the second
command where `<category>` is empty. `--base "<pr-base>"` is always passed. The first
command's fallback names the head as `<head-owner>:<branch>`, so the branch must be pushed
first, as `implement-handoff` does.

A failed `gh pr edit` leaves the pull request open and unlabelled.

`--draft` is unconditional, on both branches.

`stack-link` is `none` here as it is on the MCP route, and the note there says why.

`pr-view` takes an empty `<id>` to mean the pull request for the current branch. Its fallback
finds that one among the first 100 open pull requests by the two passes of the MCP route's
`pr-view` note, and fails where they leave more than one, naming the numbers the first pass
kept. Both branches print the same JSON
fields: `state` reads `OPEN`, `CLOSED` or `MERGED`, and `headRepositoryOwner.login` is the
owner of the repository the branch lives in.

`pr-update` names the pull request by `<id>`: the session's own branch need not be the pull
request's head - `review-handoff` runs on a review branch of its own.

`pr-issues` reads `pr-view`'s answer the way the MCP route's note says.

`closes` and `refs` match the MCP route; the note there says why.

## Review

- **review-list:**     gh api repos/<owner>/<repo>/pulls/<id>/reviews
- **review-post:**     gh api -X POST repos/<owner>/<repo>/pulls/<id>/reviews --input <path>
- **review-bodies:**   gh api repos/<owner>/<repo>/pulls/<id>/reviews --jq '.[] | select(.body != "" and .user.type == "User") | {id, user: .user.login, state, body}'
- **pr-comments:**     gh api repos/<owner>/<repo>/issues/<id>/comments --jq '.[] | select(.user.type == "User") | {id, user: .user.login, body}'
- **review-threads:**  see the command below
- **thread-reply:**    gh api -X POST repos/<owner>/<repo>/pulls/<id>/comments/<comment-id>/replies --input <path>
- **pr-comment:**

  ```
  { e=$(gh pr comment <id> --body-file <path> 2>&1 >&3); } 3>&1 || case $e in
    *"GraphQL is not available"*)
      gh api repos/<owner>/<repo>/issues/<id>/comments -F body=@<path> --jq .html_url ;;
    *) printf '%s\n' "$e" >&2; false ;;
  esac
  ```

`review-threads` reads GraphQL first, since only GraphQL returns `isResolved`, and falls back
to the REST review comments, grouped into the same thread shape. `databaseId` is the id
`thread-reply` takes, on both branches, while GraphQL's own `id` is not. `<owner>` and `<repo>`
are not substituted here the way they are on `gh api repos/...`, so they are passed:

```
{ e=$(gh api graphql -f owner=<owner> -f repo=<repo> -F pr=<id> -f query='
query($owner:String!,$repo:String!,$pr:Int!){ repository(owner:$owner,name:$repo){ pullRequest(number:$pr){
  reviewThreads(first:100){ nodes { isResolved path
    comments(first:20){ nodes { databaseId body author{login} } } } } } } }' \
--jq '.data.repository.pullRequest.reviewThreads.nodes[]' 2>&1 >&3); } 3>&1 || case $e in
  *"GraphQL is not available"*)
    gh api "repos/<owner>/<repo>/pulls/<id>/comments?per_page=100" --jq '
      . as $c | $c[] | select(.in_reply_to_id == null) | . as $r |
      {isResolved: null, path: $r.path,
       comments: {nodes: [$c[] | select(.id == $r.id or .in_reply_to_id == $r.id)
                           | {databaseId: .id, body, author: {login: (.user.login // "unknown")}}]}}' ;;
  *) printf '%s\n' "$e" >&2; false ;;
esac
```

The fallback reads the first 100 review comments, as the GraphQL query reads the first 100
threads. A reply on GitHub always points `in_reply_to_id` at its thread's first comment, so a
first comment and the replies naming it are one thread. REST has no resolved state:
`isResolved` is `null` on that branch, and `address-review` Step 3 counts a `null` as
unresolved.

`review-post` and `thread-reply` read a JSON file. A review payload carries the summary and every
inline comment in one call, and a second call adds a second summary rather than replacing the
first; a reply payload is `{"body": "<text>"}`:

```json
{"commit_id": "<headRefOid>",
 "event": "COMMENT",
 "body": "<summary>",
 "comments": [{"path": "<file>", "line": 42, "side": "RIGHT", "body": "<finding>"}]}
```

`commit_id` is required and a push invalidates every anchor built against an older one. Omitting
`event` leaves the review PENDING and invisible. A multi-line comment adds `start_line` beside
`line`.
