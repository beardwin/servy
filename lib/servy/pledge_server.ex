defmodule Servy.GenericServer do
  def start(callback_module, initial_state, name) do
    IO.puts("Starting the pledge server...")
    pid = spawn(__MODULE__, :listen_loop, [initial_state, callback_module])
    Process.register(pid, name)
    pid
  end

  def call(pid, message) do
    send(pid, {:call, self(), message})

    receive do
      {:response, response} -> response
    end
  end

  def cast(pid, message) do
    send(pid, {:cast, self(), message})
  end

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
        IO.puts("Unexpected message: #{inspect(unexpected)}")
        listen_loop(state, callback_module)
    end
  end
end

defmodule Servy.PledgeServer do
  require Logger
  alias Servy.GenericServer

  @name __MODULE__
  @pledge_service "https://jsonplaceholder.typicode.com/posts"

  # Client interface functions

  def start() do
    Servy.GenericServer.start(__MODULE__, [], @name)
  end

  def seed() do
    alias Servy.PledgeServer

    PledgeServer.create_pledge("larry", 10)
    PledgeServer.create_pledge("moe", 20)
    PledgeServer.create_pledge("curly", 30)
    PledgeServer.create_pledge("daisy", 40)
    PledgeServer.create_pledge("grace", 50)
  end

  def create_pledge(name, amount) do
    GenericServer.call(@name, {:create_pledge, name, amount})
  end

  def recent_pledges() do
    # returns the most recent pledges from cache
    GenericServer.call(@name, :recent_pledges)
  end

  def total_pledged() do
    GenericServer.send(@name, :total_pledged)
  end

  def clear do
    GenericServer.cast(@name, :clear)
  end

  # Server callbacks

  def handle_call({:create_pledge, name, amount}, state) do
    {:ok, id} = send_pledge_to_service(name, amount)
    new_state = [{name, amount} | Enum.take(state, 2)]
    {id, new_state}
  end

  def handle_call(:recent_pledges, state), do: {state, state}

  def handle_call(:total_pledged, state) do
    totals = Enum.map(state, &elem(&1, 1)) |> Enum.sum()
    {totals, state}
  end

  def handle_cast(:clear, _state) do
    []
  end

  def send_pledge_to_service(name, amount) do
    # send pledge to external service 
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
