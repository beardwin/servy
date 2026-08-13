defmodule Servy.GenericServer do
  @moduledoc """
  A simple generic server implementation based on `spawn` and `receive` loops.

  Provides synchronous (`call`) and asynchronous (`cast`) messaging patterns
  with callbacks delegated to a user-supplied module.
  """

  @doc """
  Starts a new generic server process.

  The server process is registered under the given `name` and delegates
  callback handling to `callback_module`.
  """
  @spec start(module(), term(), atom()) :: pid()
  def start(callback_module, initial_state, name) do
    pid = spawn(__MODULE__, :listen_loop, [initial_state, callback_module])
    Process.register(pid, name)

    pid
  end

  @doc """
  Sends a synchronous message to the server and waits for a response.
  """
  @spec call(pid() | atom(), term()) :: term()
  def call(pid, message) do
    send(pid, {:call, self(), message})

    receive do
      {:response, response} -> response
    end
  end

  @doc """
  Sends an asynchronous message to the server.
  """
  @spec cast(pid() | atom(), term()) :: :ok
  def cast(pid, message) do
    send(pid, {:cast, self(), message})
  end

  @doc false
  def listen_loop(state, callback_module) do
    receive do
      {:call, sender, message} when is_pid(sender) ->
        {response, new_state} = callback_module.handle_call(message, state)
        send(sender, {:response, response})
        listen_loop(new_state, callback_module)

      {:cast, async_message} ->
        new_state = callback_module.handle_cast(async_message, state)
        listen_loop(new_state, callback_module)

      unexpected ->
        new_state = callback_module.handle_info(unexpected, state)
        listen_loop(new_state, callback_module)
    end
  end
end
