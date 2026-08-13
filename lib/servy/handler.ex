defmodule Servy.Handler do
  @moduledoc """
  Handles HTTP requests.
  """

  import Servy.Plugins,
    only: [rewrite_path: 1, log: 1, track: 1, put_content_length: 1, format_response_headers: 1]

  import Servy.Parser, only: [parse: 1]
  import Servy.FileHandler, only: [serve_file: 2]
  alias Servy.Convo
  alias Servy.BearController
  alias Servy.SensorsController

  @doc """
  Transforms the request into a response.
  """
  def handle(request) do
    request
    |> parse
    |> rewrite_path
    |> log
    |> route
    |> track
    |> put_content_length
    |> format_response
  end

  defp route(%Convo{path: "/404s"} = convo) do
    %{convo | resp_body: inspect(Servy.LostUserServer.get_all_counts())}
  end

  defp route(%Convo{path: "/about"} = convo) do
    serve_file("about.html", convo)
  end

  defp route(%Convo{method: "GET", path: "/api/bears"} = convo) do
    Servy.Api.BearController.index(convo)
  end

  defp route(%Convo{method: "POST", path: "/api/bears"} = convo) do
    Servy.Api.BearController.create(convo)
  end

  defp route(%Convo{path: "/bears"} = convo) do
    BearController.index(convo)
  end

  defp route(%Convo{method: "POST", path: "/bears"} = convo) do
    BearController.create(convo, convo.params)
  end

  defp route(%Convo{path: "/bears/new"} = convo) do
    serve_file("form.html", convo)
  end

  defp route(%Convo{method: "DELETE", path: "/bears/" <> id} = convo) do
    params = Map.put(convo.params, "id", id)
    BearController.delete(convo, params)
  end

  defp route(%Convo{path: "/bears/" <> id} = convo) do
    params = Map.put(convo.params, "id", id)
    BearController.show(convo, params)
  end

  defp route(%Convo{method: "GET", path: "/pledges"} = convo) do
    Servy.PledgeController.index(convo)
  end

  defp route(%Convo{path: "/pledges/new"} = convo) do
    Servy.PledgeController.new(convo)
  end

  defp route(%Convo{method: "POST", path: "/pledges"} = convo) do
    Servy.PledgeController.create(convo, convo.params)
  end

  defp route(%Convo{path: "/faq"} = convo) do
    serve_file("about.html", convo)
  end

  defp route(%Convo{path: "/hibernate/" <> time} = convo) do
    time |> String.to_integer() |> :timer.sleep()

    %{convo | resp_body: "I'm awake!"}
  end

  defp route(%Convo{method: "GET", path: "/kaboom"}) do
    raise "Kaboom!"
  end

  defp route(%Convo{path: "/sensors"} = convo) do
    sensor_data = Servy.SensorServer.get_sensor_data()
    %{convo | resp_body: inspect(sensor_data)}
  end

  defp route(%Convo{path: "/wildlife"} = convo) do
    %{convo | resp_body: "Bears, Lions, Tigers"}
  end

  defp route(%Convo{path: "/wildthings"} = convo) do
    %{convo | resp_body: "Bears, Lions, Tigers"}
  end

  defp route(%Convo{path: path} = convo) do
    %{convo | resp_body: "#{path} does not exist", status: 404}
  end

  defp format_response(%Convo{} = convo) do
    """
    HTTP/1.1 #{Convo.full_status(convo)}\r
    #{format_response_headers(convo)}
    \r
    #{convo.resp_body}
    """
  end
end
