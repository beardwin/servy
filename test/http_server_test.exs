defmodule HttpServerTest do
  use ExUnit.Case

  alias Servy.HttpServer, as: Server

  setup_all do
    _ = spawn(Server, :start, [4000])
    Finch.start_link(name: HttpServerTestPool)
    :ok
  end

  test "can handle incoming requests" do
    parent = self()
    max_reqs = 5

    for _ <- 1..max_reqs do
      spawn(fn ->
        response = request(:get, "/wildthings")
        send(parent, response)
      end)
    end

    for _ <- 1..max_reqs do
      receive do
        {:ok, response} ->
          assert response.status == 200
          assert response.body == "Bears, Lions, Tigers"
      end
    end
  end

  defp request(method, path) do
    Finch.build(method, "http://localhost:4000#{path}")
    |> Finch.request(HttpServerTestPool)
  end
end
