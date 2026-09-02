defmodule Servy.PledgeServer do
  require Logger

  use GenServer

  defmodule State do
    defstruct cache_size: 3, pledges: []
  end

  @moduledoc """
  A pledge server that manages pledges via a generic server process.

  Pledges are stored in-memory and can be created, queried, and cleared.
  Each new pledge is also sent to an external pledge service.
  """

  @name __MODULE__
  @callback_module __MODULE__
  @pledge_service "https://jsonplaceholder.typicode.com/posts"

  # Client interface functions

  @doc """
  Starts the pledge server process.
  """
  def start_link(_arg) do
    IO.puts("Starting the pledge server...")
    GenServer.start_link(@callback_module, %State{}, name: @name)
  end

  @doc """
  Seeds the server with five sample pledges.
  """
  @spec seed() :: :ok
  def seed() do
    alias Servy.PledgeServer

    PledgeServer.create_pledge("larry", 10)
    PledgeServer.create_pledge("moe", 20)
    PledgeServer.create_pledge("curly", 30)
    PledgeServer.create_pledge("daisy", 40)
    PledgeServer.create_pledge("grace", 50)
  end

  @doc """
  Creates a new pledge for `name` with the given `amount`.
  """
  @spec create_pledge(String.t(), number()) :: term()
  def create_pledge(name, amount) do
    GenServer.call(@name, {:create_pledge, name, amount})
  end

  @doc """
  Returns the most recent pledges from the server's state.
  """
  @spec recent_pledges() :: list()
  def recent_pledges() do
    GenServer.call(@name, :recent_pledges)
  end

  @doc """
  Returns the total amount of all pledges.
  """
  @spec total_pledged() :: number()
  def total_pledged() do
    GenServer.call(@name, :total_pledged)
  end

  @doc """
  Updates the cache's capacity to the desired size
  """
  @spec set_cache_size(number) :: :ok
  def set_cache_size(cache_size) do
    GenServer.cast(@name, {:set_cache_size, cache_size})
  end

  @doc """
  Clears all pledges from the server's state.
  """
  @spec clear() :: :ok
  def clear do
    GenServer.cast(@name, :clear)
  end

  # Server callbacks

  @impl true
  def init(state) do
    pledges = fetch_recent_pledges_from_service()
    new_state = %{state | pledges: pledges}
    {:ok, new_state}
  end

  @impl true
  def handle_info(message, state) do
    IO.puts("Can't touch this! #{inspect(message)}")
    {:noreply, state}
  end

  @impl true
  def handle_call({:create_pledge, name, amount}, _from, state) do
    {:ok, id} = send_pledge_to_service(name, amount)
    pledges = [{name, amount} | Enum.take(state.pledges, state.cache_size - 1)]
    new_state = %{state | pledges: pledges}

    {:reply, id, new_state}
  end

  @impl true
  def handle_call(:recent_pledges, _from, state) do
    {:reply, state.pledges, state}
  end

  @impl true
  def handle_call(:total_pledged, _from, state) do
    totals = Enum.map(state.pledge, &elem(&1, 1)) |> Enum.sum()
    {:reply, totals, state}
  end

  @impl true
  def handle_cast(:clear, state) do
    {:noreply, %{state | pledges: []}}
  end

  @impl true
  def handle_cast({:set_cache_size, cache_size}, state) do
    new_pledges = Enum.take(state.pledges, cache_size)
    new_state = %{state | cache_size: cache_size, pledges: new_pledges}

    {:noreply, new_state}
  end

  @doc false
  def send_pledge_to_service(name, amount) do
    result =
      Req.post(@pledge_service,
        json: %{title: "New Pledge", body: "#{name} pledged $#{amount}"}
      )

    case result do
      {:ok, response} ->
        {:ok, response.body["id"]}

      {:error, reason} ->
        Logger.error("Failed to pledge to external fealty: #{inspect(reason)}")
        {:error, reason}
    end
  end

  defp fetch_recent_pledges_from_service do
    [{"wilma", 15}, {"fred", 30}]
  end
end
