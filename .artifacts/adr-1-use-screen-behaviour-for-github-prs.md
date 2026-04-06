# ADR: Use Screen Behaviour Pattern for GitHub PRs Screen

## Status

Proposed

## Context

The ticket requests implementing a GitHub Assigned PRs screen for the TRMNL playlist. The ticket description suggests creating a new Phoenix controller (`TrmnlWeb.GithubPrsController`) and a separate template file. However, the existing codebase already has a well-defined pattern for screens:

- Modules implement the `Trmnl.Screen` behaviour with a `render/1` callback
- `Trmnl.Playlist` maintains a list of screen modules
- `TrmnlWeb.ScreenController` delegates rendering to the current screen module via `ScreenHTML`
- The existing `Trmnl.Screens.HelloWorld` demonstrates this pattern using `Phoenix.Component` and HEEx

Data is fetched via the `gh` CLI tool (`System.cmd/3`) to leverage existing system authentication, avoiding manual GitHub token management.

## Decision

1. **Follow the existing screen module pattern** rather than creating a new controller/template. The new screen will be `Trmnl.Screens.GithubPrs`, implementing the `Trmnl.Screen` behaviour with an inline HEEx template via `Phoenix.Component`.

2. **Use `System.cmd/3` with the `gh` CLI** for data fetching, as specified in the ticket. The function will be extracted as a public `fetch_prs/0` for testability.

3. **Implement a simple `time_ago/1` function** using `DateTime.diff/2` rather than adding a dependency like Timex, since the requirement is straightforward (seconds/minutes/hours/days/weeks/months ago).

4. **Make the CLI runner injectable** by accepting an optional function parameter, enabling unit tests to mock the CLI output without actually calling `gh`.

## Consequences

### Positive
- Consistent with existing codebase patterns — no new routing or controller plumbing needed
- Simple, self-contained module that is easy to test and maintain
- No new dependencies required
- CLI-based auth avoids token management complexity

### Negative
- Depends on `gh` CLI being installed and authenticated on the host system
- `System.cmd/3` is a blocking call during render — acceptable for the TRMNL use case where screens are pre-rendered to BMP
- The `time_ago/1` function is custom code that must be maintained, though it is simple enough to not warrant a library dependency
