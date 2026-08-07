defmodule HttpServerTest do
  use ExUnit.Case

  alias Servy.HttpServer, as: Server

  setup_all do
    _ = spawn(Server, :start, [4000])
    Finch.start_link(name: HttpServerTestPool)
    :ok
  end

  test "can handle incoming requests" do
    assert_successful_response = fn {:ok, response} ->
      assert response.status == 200
      assert response.body == "Bears, Lions, Tigers"
    end

    1..5
    |> Enum.map(fn _ -> Task.async(fn -> fetch(:get, "/wildthings") end) end)
    |> Enum.map(&Task.await/1)
    |> Enum.each(&assert_successful_response.(&1))
  end

  defp fetch(method, path) do
    Finch.build(method, "http://localhost:4000#{path}")
    |> Finch.request(HttpServerTestPool)
  end

  test "sanity check various endpoints" do
    assert_successful_response = fn {:ok, response} -> assert response.status == 200 end

    ["/sensors", "/wildthings", "/wildlife", "/about", "/bears", "/api/bears", "/bears/1"]
    |> Enum.map(&Task.async(fn -> fetch(:get, &1) end))
    |> Enum.map(&Task.await/1)
    |> Enum.each(&assert_successful_response.(&1))
  end
end
