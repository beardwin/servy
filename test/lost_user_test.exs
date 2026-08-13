defmodule LostUserTest do
  use ExUnit.Case

  alias Servy.LostUserServer

  setup do
    {:ok, pid} = LostUserServer.start()
    IO.inspect(pid)

    on_exit(fn ->
      ref = Process.monitor(pid)
      Process.exit(pid, :kill)

      receive do
        {:DOWN, ^ref, :process, ^pid, _reason} -> :ok
      end
    end)

    :ok
  end

  test "returns 0 for unknown missing paths" do
    assert LostUserServer.get_count("/blurg") == 0
  end

  test "reports counts of missing path requests" do
    LostUserServer.bump_count("/bigfoot")
    LostUserServer.bump_count("/nessie")
    LostUserServer.bump_count("/nessie")
    LostUserServer.bump_count("/bigfoot")
    LostUserServer.bump_count("/nessie")

    assert LostUserServer.get_count("/nessie") == 3
    assert LostUserServer.get_count("/bigfoot") == 2
  end

  test "get_all_counts returns empty map if no 404s have occured" do
    assert LostUserServer.get_all_counts() == %{}
  end

  test "get_all_counts returns all 404s which have occured" do
    LostUserServer.bump_count("/poofarts")
    LostUserServer.bump_count("/poofarts")
    LostUserServer.bump_count("/poofarts")

    LostUserServer.bump_count("/stanko")

    assert LostUserServer.get_all_counts() == %{
             "/poofarts" => 3,
             "/stanko" => 1
           }
  end
end
