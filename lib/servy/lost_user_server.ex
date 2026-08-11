defmodule Servy.LostUserServer do
  @moduledoc """
  A server that tracks how many times each request path has been visited.

  Counts are stored in-memory and can be incremented, queried individually,
  or retrieved all at once.
  """

  alias Servy.GenericServer

  @name __MODULE__
  @callback_module __MODULE__

  @doc """
  Starts the lost user server process.
  """
  @spec start() :: pid()
  def start() do
    GenericServer.start(@callback_module, %{}, @name)
  end

  @doc """
  Increments the visit count for the given `path`.
  """
  @spec bump_count(String.t()) :: {String.t(), integer()}
  def bump_count(path) do
    GenericServer.call(@name, {:bump_count, path})
  end

  @doc """
  Returns the visit count for the given `path`.
  """
  @spec get_count(String.t()) :: integer()
  def get_count(path) do
    GenericServer.call(@name, {:get_count, path})
  end

  @doc """
  Returns all path counts as a map.
  """
  @spec get_all_counts() :: map()
  def get_all_counts() do
    GenericServer.call(@name, :get_all_counts)
  end

  @doc false
  def handle_call({:bump_count, path}, state) do
    new_state = Map.update(state, path, 1, fn val -> val + 1 end)
    {{path, Map.get(new_state, path)}, new_state}
  end

  @doc false
  def handle_call({:get_count, path}, state) do
    count = Map.get(state, path, 0)
    {count, state}
  end

  @doc false
  def handle_call(:get_all_counts, state) do
    {state, state}
  end
end
