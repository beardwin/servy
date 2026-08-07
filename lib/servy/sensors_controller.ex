defmodule Servy.SensorsController do
  alias Servy.Convo
  alias Servy.View
  alias Servy.VideoCam
  alias Servy.View

  def index(%Convo{} = convo) do
    bigfoot_task = Task.async(fn -> Servy.Tracker.get_location("bigfoot") end)

    snapshots =
      ["cam-1", "cam-2", "cam-3"]
      |> Enum.map(&Task.async(fn -> VideoCam.get_snapshot(&1) end))
      |> Enum.map(&Task.await(&1))

    bigfoot_location = Task.await(bigfoot_task)

    View.render(convo, "sensors/index.heex",
      snapshots: snapshots,
      bigfoot_location: bigfoot_location
    )
  end
end
