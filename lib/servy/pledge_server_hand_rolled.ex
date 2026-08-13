defmodule Servy.PledgeServerHandRolled do
  require Logger
  alias Servy.GenericServer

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
  @spec start() :: pid()
  def start() do
    Servy.GenericServer.start(@callback_module, [], @name)
  end

  @doc """
  Seeds the server with five sample pledges.
  """
  @spec seed() :: :ok
  def seed() do
    alias Servy.PledgeServerHandRolled

    PledgeServerHandRolled.create_pledge("larry", 10)
    PledgeServerHandRolled.create_pledge("moe", 20)
    PledgeServerHandRolled.create_pledge("curly", 30)
    PledgeServerHandRolled.create_pledge("daisy", 40)
    PledgeServerHandRolled.create_pledge("grace", 50)
  end

  @doc """
  Creates a new pledge for `name` with the given `amount`.
  """
  @spec create_pledge(String.t(), number()) :: term()
  def create_pledge(name, amount) do
    GenericServer.call(@name, {:create_pledge, name, amount})
  end

  @doc """
  Returns the most recent pledges from the server's state.
  """
  @spec recent_pledges() :: list()
  def recent_pledges() do
    GenericServer.call(@name, :recent_pledges)
  end

  @doc """
  Returns the total amount of all pledges.
  """
  @spec total_pledged() :: number()
  def total_pledged() do
    GenericServer.call(@name, :total_pledged)
  end

  @doc """
  Clears all pledges from the server's state.
  """
  @spec clear() :: :ok
  def clear do
    GenericServer.cast(@name, :clear)
  end

  # Server callbacks

  @doc false
  def handle_call({:create_pledge, name, amount}, state) do
    {:ok, id} = send_pledge_to_service(name, amount)
    new_state = [{name, amount} | Enum.take(state, 2)]
    {id, new_state}
  end

  @doc false
  def handle_call(:recent_pledges, state), do: {state, state}

  @doc false
  def handle_call(:total_pledged, state) do
    totals = Enum.map(state, &elem(&1, 1)) |> Enum.sum()
    {totals, state}
  end

  @doc false
  def handle_cast(:clear, _state) do
    []
  end

  @doc false
  def handle_info(message, state) do
    IO.puts("Unexpected message: #{inspect(message)}")
    state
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
end
