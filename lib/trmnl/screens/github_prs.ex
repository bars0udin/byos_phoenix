defmodule Trmnl.Screens.GithubPrs do
  @behaviour Trmnl.Screen

  use Phoenix.Component

  @assignee "bars0udin"
  @fetch_timeout_ms 10_000

  def render(assigns) do
    prs = fetch_prs_to_review()

    assigns =
      assigns
      |> Map.put(:count, length(prs))
         |> Map.put(
         :prs,
         Enum.map(prs, fn pr ->
           ago =
             case DateTime.from_iso8601(pr["createdAt"] || "") do
               {:ok, created_at, _offset} -> time_ago(created_at)
               {:error, _} -> "unknown"
             end

           url_str = pr["url"] || ""
           repo_name =
             case String.split(url_str, "/") do
               [_, _, _, owner, repo, _, _] -> "#{owner}/#{repo}"
               _ -> "unknown"
             end

           pr
           |> Map.put("ago", ago)
           |> Map.put("repo_name", repo_name)
         end)
       )

    ~H"""
    <div class="w-full h-full p-6 flex flex-col">
      <div class="flex items-center justify-between mb-4">
        <h1 class="text-2xl font-bold">GitHub PRs</h1>
        <span class="text-xl font-semibold border-2 border-black rounded-full px-3 py-1">
          {@count}
        </span>
      </div>

      <%= if @count == 0 do %>
        <div class="flex-1 flex items-center justify-center text-xl">
          No open PRs assigned
        </div>
      <% else %>
        <div class="flex-1 overflow-hidden">
          <div class="space-y-2">
             <%= for pr <- @prs do %>
               <div class="flex items-baseline justify-between border-b border-black pb-2">
                 <span class="text-base font-medium truncate mr-4">
                   #{pr["number"]} [#{pr["repo_name"]}] #{pr["title"]}
                  </span>
                  <span class="text-sm whitespace-nowrap">
                    #{pr["ago"]}
                  </span>
                </div>
             <% end %>
          </div>
        </div>
      <% end %>
    </div>
    """
  end

  def fetch_prs_to_review(runner \\ &default_runner/2) do
    case runner.("gh", [
           "search",
           "prs",
           "--owner=udin-io",
           "--review-requested=@me",
           "--state=open",
           "--json",
           "number,title,url,createdAt"
         ]) do
      {json, 0} -> parse_prs(json)
      _ -> []
    end
  end

  def fetch_prs(runner \\ &default_runner/2) do
    case runner.("gh", [
           # Changed from "pr"
           "search",
           # Added "prs"
           "prs",
           "--assignee=#{@assignee}",
           "--state=open",
           "--json",
           "number,title,url,createdAt"
         ]) do
      {json, 0} -> parse_prs(json)
      _ -> []
    end
  end

  defp default_runner(cmd, args) do
    task = Task.async(fn -> System.cmd(cmd, args, stderr_to_stdout: true) end)

    case Task.yield(task, @fetch_timeout_ms) || Task.shutdown(task) do
      {:ok, result} -> result
      nil -> {"timeout", 1}
    end
  end

  def parse_prs(json) do
    case Jason.decode(json) do
      {:ok, prs} when is_list(prs) -> prs
      _ -> []
    end
  end

  def time_ago(datetime) do
    diff = DateTime.diff(DateTime.utc_now(), datetime, :second)

    cond do
      diff < 0 ->
        "just now"

      diff < 60 ->
        "#{diff} seconds ago"

      diff < 3600 ->
        minutes = div(diff, 60)
        if minutes == 1, do: "1 minute ago", else: "#{minutes} minutes ago"

      diff < 86400 ->
        hours = div(diff, 3600)
        if hours == 1, do: "1 hour ago", else: "#{hours} hours ago"

      diff < 86400 * 7 ->
        days = div(diff, 86400)
        if days == 1, do: "1 day ago", else: "#{days} days ago"

      diff < 86400 * 30 ->
        weeks = div(diff, 86400 * 7)
        if weeks == 1, do: "1 week ago", else: "#{weeks} weeks ago"

      true ->
        months = div(diff, 86400 * 30)
        if months == 1, do: "1 month ago", else: "#{months} months ago"
    end
  end
end
