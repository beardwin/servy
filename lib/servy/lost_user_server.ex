defmodule Servy.LostUserServer do
  @moduledoc """
  A server that tracks how many times each request path has been visited.

  Counts are stored in-memory and can be incremented, queried individually,
  or retrieved all at once.
  """

  use GenServer

  @name __MODULE__

  @doc """
  Starts the lost user server process.
  """
  def start_link(_arg) do
    IO.puts("Starting the Lost User Server...")
    GenServer.start_link(__MODULE__, %{}, name: @name)
  end

  @impl true
  def init(arg) do
    {:ok, arg}
  end

  @doc """
  Increments the visit count for the given `path`.
  """
  @spec bump_count(String.t()) :: {String.t(), integer()}
  def bump_count(path) do
    result = GenServer.call(@name, {:bump_count, path})
    IO.inspect(result)
    result
  end

  @doc """
  Returns the visit count for the given `path`.
  """
  @spec get_count(String.t()) :: integer()
  def get_count(path) do
    GenServer.call(@name, {:get_count, path})
  end

  @doc """
  Returns all path counts as a map.
  """
  @spec get_all_counts() :: map()
  def get_all_counts() do
    GenServer.call(@name, :get_all_counts)
  end

  @impl true
  def handle_call({:bump_count, path}, _from, state) do
    new_state = Map.update(state, path, 1, fn val -> val + 1 end)
    {:reply, {path, Map.get(new_state, path)}, new_state}
  end

  @impl true
  def handle_call({:get_count, path}, _from, state) do
    count = Map.get(state, path, 0)
    {:reply, count, state}
  end

  @impl true
  def handle_call(:get_all_counts, _from, state) do
    {:reply, state, state}
  end
end
