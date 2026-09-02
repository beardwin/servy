defmodule Servy.SensorServer do
  use GenServer

  @name __MODULE__

  defmodule State do
    defstruct sensor_data: %{}, refresh_interval: :timer.minutes(60)
  end

  def start_link(interval) do
    IO.puts("Starting the sensor server with #{interval}min refresh...")
    refresh_interval = :timer.minutes(interval)

    GenServer.start_link(__MODULE__, %State{refresh_interval: refresh_interval}, name: @name)
  end

  def get_sensor_data do
    GenServer.call(@name, :get_sensor_data)
  end

  def set_refresh_interval(new_interval) do
    GenServer.call(@name, {:set_refresh_interval, new_interval})
  end

  @impl true
  def init(state) do
    IO.puts("init state:")
    IO.inspect(state)

    new_sensor_data = run_task_to_get_sensor_data()

    new_state = %{
      state
      | sensor_data: new_sensor_data
    }

    schedule_refresh(new_state)
    {:ok, new_state}
  end

  @impl true
  def handle_info(:refresh, state) do
    IO.puts("Refreshing the cache...")
    IO.inspect(state)

    new_state = %{state | sensor_data: run_task_to_get_sensor_data()}
    schedule_refresh(new_state)

    {:noreply, new_state}
  end

  @impl true
  def handle_info(unexpected, state) do
    IO.puts("received unexpected message: #{inspect(unexpected)}")
    {:noreply, state}
  end

  @impl true
  def handle_call(:get_sensor_data, _from, state) do
    {:reply, state, state}
  end

  @impl true
  def handle_call({:set_refresh_interval, interval}, _from, state) do
    new_state = %{state | refresh_interval: interval}
    IO.puts("new state with refresh interval: ")
    IO.inspect(new_state)

    {:reply, :ok, new_state}
  end

  defp run_task_to_get_sensor_data do
    IO.puts("Running tasks to get sensor data...")

    task = Task.async(fn -> Servy.Tracker.get_location("bigfoot") end)

    snapshots =
      ["cam1", "cam2", "cam3"]
      |> Enum.map(&Task.async(fn -> Servy.VideoCam.get_snapshot(&1) end))
      |> Enum.map(&Task.await/1)

    where_is_bigfoot = Task.await(task)

    %{snapshots: snapshots, location: where_is_bigfoot}
  end

  def schedule_refresh(state) do
    IO.puts("Scheduling refresh...")
    IO.inspect(state)
    Process.send_after(self(), :refresh, state.refresh_interval)
  end
end
