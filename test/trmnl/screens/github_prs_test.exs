defmodule Trmnl.Screens.GithubPrsTest do
  use ExUnit.Case, async: true

  alias Trmnl.Screens.GithubPrs

  describe "parse_prs/1" do
    test "parses JSON output from gh CLI command" do
      json = """
      [
        {"number": 42, "title": "Add feature X", "url": "https://github.com/org/repo/pull/42", "createdAt": "2026-04-06T10:00:00Z"},
        {"number": 7, "title": "Fix bug Y", "url": "https://github.com/org/repo/pull/7", "createdAt": "2026-04-05T08:30:00Z"}
      ]
      """

      prs = GithubPrs.parse_prs(json)

      assert length(prs) == 2
      assert %{"number" => 42, "title" => "Add feature X"} = Enum.at(prs, 0)
      assert %{"number" => 7, "title" => "Fix bug Y"} = Enum.at(prs, 1)
    end

    test "handles empty PR list response gracefully" do
      assert GithubPrs.parse_prs("[]") == []
    end

    test "handles invalid JSON gracefully" do
      assert GithubPrs.parse_prs("not json") == []
    end
  end

  describe "time_ago/1" do
    test "returns seconds ago for recent timestamps" do
      now = DateTime.utc_now()
      thirty_sec_ago = DateTime.add(now, -30, :second)
      assert GithubPrs.time_ago(thirty_sec_ago) == "30 seconds ago"
    end

    test "returns minutes ago" do
      now = DateTime.utc_now()
      five_min_ago = DateTime.add(now, -5 * 60, :second)
      assert GithubPrs.time_ago(five_min_ago) == "5 minutes ago"
    end

    test "returns singular minute" do
      now = DateTime.utc_now()
      one_min_ago = DateTime.add(now, -90, :second)
      assert GithubPrs.time_ago(one_min_ago) == "1 minute ago"
    end

    test "returns hours ago" do
      now = DateTime.utc_now()
      three_hours_ago = DateTime.add(now, -3 * 3600, :second)
      assert GithubPrs.time_ago(three_hours_ago) == "3 hours ago"
    end

    test "returns days ago" do
      now = DateTime.utc_now()
      two_days_ago = DateTime.add(now, -2 * 86400, :second)
      assert GithubPrs.time_ago(two_days_ago) == "2 days ago"
    end

    test "returns weeks ago" do
      now = DateTime.utc_now()
      two_weeks_ago = DateTime.add(now, -14 * 86400, :second)
      assert GithubPrs.time_ago(two_weeks_ago) == "2 weeks ago"
    end

    test "returns months ago" do
      now = DateTime.utc_now()
      sixty_days_ago = DateTime.add(now, -60 * 86400, :second)
      assert GithubPrs.time_ago(sixty_days_ago) == "2 months ago"
    end

    test "returns 'just now' for future datetimes" do
      future = DateTime.add(DateTime.utc_now(), 60, :second)
      assert GithubPrs.time_ago(future) == "just now"
    end
  end

  describe "fetch_prs/1" do
    test "returns parsed PRs on successful CLI call" do
      json =
        ~s([{"number":1,"title":"Test PR","url":"https://example.com","createdAt":"2026-04-06T00:00:00Z"}])

      runner = fn _cmd, _args -> {json, 0} end

      prs = GithubPrs.fetch_prs(runner)
      assert length(prs) == 1
      assert %{"title" => "Test PR"} = hd(prs)
    end

    test "returns empty list on CLI failure" do
      runner = fn _cmd, _args -> {"error", 1} end

      assert GithubPrs.fetch_prs(runner) == []
    end
  end
end
