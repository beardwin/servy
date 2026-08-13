defmodule PledgeServerTest do
  use ExUnit.Case

  alias Servy.PledgeServer

  setup do
    {:ok, pid} = PledgeServer.start()

    on_exit(fn ->
      ref = Process.monitor(pid)
      Process.exit(pid, :kill)

      receive do
        {:DOWN, ^ref, :process, ^pid, _reason} -> :ok
      end
    end)

    :ok
  end

  test "caches pledges in most recent order" do
    PledgeServer.create_pledge("larry", 10)
    PledgeServer.create_pledge("curly", 20)
    PledgeServer.create_pledge("moe", 30)

    pledges = PledgeServer.recent_pledges()
    assert pledges == [{"moe", 30}, {"curly", 20}, {"larry", 10}]
  end

  test "caches only the 3 most recent pledges" do
    PledgeServer.create_pledge("larry", 10)
    PledgeServer.create_pledge("curly", 20)
    PledgeServer.create_pledge("moe", 30)
    PledgeServer.create_pledge("daisy", 50)

    pledges = PledgeServer.recent_pledges()
    assert pledges == [{"daisy", 50}, {"moe", 30}, {"curly", 20}]
  end
end
