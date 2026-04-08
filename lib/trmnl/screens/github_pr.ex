defmodule Trmnl.Screens.GithubPr do
  @moduledoc """
  A screen that displays information about assigned GitHub Pull Requests.
  """

  @behaviour Trmnl.Screen
  use Phoenix.Component

  def render(assigns) do
    assigns =
      assigns
      |> Map.put(:prs, Keyword.get(assigns, :prs, []))
      |> Map.put(:total_count, length(Keyword.get(assigns, :prs, [])))
      |> Map.put(:generated_at, DateTime.utc_now())

    ~H"""
    <div class="w-full h-full flex flex-col p-8 bg-white text-black font-sans">
      <div class="flex justify-between items-baseline border-b-2 border-black pb-2 mb-4">
        <h1 class="text-4xl font-bold uppercase">PR Review</h1>
        <span class="text-2xl font-medium">{@total_count} Pending</span>
      </div>

      <div class="flex-grow overflow-hidden">
        <%= for pr <- @prs do %>
          <div class="mb-6 border-l-4 border-black pl-4">
            <div class="text-2xl font-bold leading-tight">{@pr.title}</div>
            <div class="text-lg text-gray-700">
              <span class="font-semibold">#{@pr.number}</span> • {@pr.author} • {@pr.repo}
            </div>
            <div class="text-sm mt-1 italic text-gray-500">
              Opened {@pr.time_ago} ago
            </div>
          </div>
        <% end %>
      </div>

      <div class="text-xs text-right text-gray-400 mt-auto border-t border-gray-200 pt-2">
        Last updated: {@generated_at}
      </div>
    </div>
    """
  end
end
