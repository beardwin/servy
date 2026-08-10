defmodule Servy.PledgeServer do
  require Logger

  @name __MODULE__
  @pledge_service "https://jsonplaceholder.typicode.com/posts"

  # Client interface functions

  def start() do
    IO.puts("Starting the pledge server...")
    pid = spawn(__MODULE__, :listen_loop, [[]])
    Process.register(pid, @name)
    pid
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
    send(@name, {self(), :create_pledge, name, amount})

    receive do
      {:response, status} -> status
    end
  end

  def recent_pledges() do
    # returns the most recent pledges from cache
    send(@name, {self(), :recent_pledges})

    receive do
      {:response, pledges} -> pledges
    end
  end

  def total_pledged() do
    send(@name, {self(), :total_pledged})

    receive do
      {:response, total} -> total
    end
  end

  # Server functions; running in a different Process

  def listen_loop(recent_pledges) do
    IO.puts("\nwaiting for a message...")

    receive do
      {sender, :create_pledge, name, amount} ->
        {:ok, id} = send_pledge_to_service(name, amount)
        new_recent_pledges = [{name, amount} | Enum.take(recent_pledges, 2)]
        send(sender, {:response, id})
        listen_loop(new_recent_pledges)

      {sender, :recent_pledges} ->
        send(sender, {:response, recent_pledges})
        listen_loop(recent_pledges)

      {sender, :total_pledged} ->
        total = Enum.map(recent_pledges, &elem(&1, 1)) |> Enum.sum()
        send(sender, {:response, total})
        listen_loop(recent_pledges)

      unexpected ->
        IO.puts("Unexpected message: #{inspect(unexpected)}")
        listen_loop(recent_pledges)
    end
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
