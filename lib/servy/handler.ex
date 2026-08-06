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
  alias Servy.VideoCam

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

  defp route(%Convo{method: "GET", path: "/snapshots"} = conv) do
    parent = self()
    spawn(fn -> send(parent, {:result, VideoCam.get_snapshot("cam-1")}) end)
    spawn(fn -> send(parent, {:result, VideoCam.get_snapshot("cam-2")}) end)
    spawn(fn -> send(parent, {:result, VideoCam.get_snapshot("cam-3")}) end)

    snapshot1 =
      receive do
        {:result, filename} -> filename
      end

    snapshot2 =
      receive do
        {:result, filename} -> filename
      end

    snapshot3 =
      receive do
        {:result, filename} -> filename
      end

    # pid2 = spawn(VideoCam, :get_snapshot, ["cam-2"])
    # pid3 = spawn(VideoCam, :get_snapshot, ["cam-3"])

    # snapshots = [snapshot1, snapshot2, snapshot3]

    snapshots = [snapshot1, snapshot2, snapshot3]

    %{conv | status: 200, resp_body: inspect(snapshots)}
  end

  defp route(%Convo{method: "GET", path: "/kaboom"}) do
    raise "Kaboom!"
  end

  defp route(%Convo{path: "/hibernate/" <> time} = convo) do
    time |> String.to_integer() |> :timer.sleep()

    %{convo | resp_body: "I'm awake!"}
  end

  defp route(%Convo{path: "/wildthings"} = convo) do
    %{convo | resp_body: "Bears, Lions, Tigers"}
  end

  defp route(%Convo{path: "/wildlife"} = convo) do
    %{convo | resp_body: "Bears, Lions, Tigers"}
  end

  defp route(%Convo{path: "/about"} = convo) do
    serve_file("about.html", convo)
  end

  defp route(%Convo{path: "/faq"} = convo) do
    serve_file("about.html", convo)
  end

  defp route(%Convo{path: "/bears"} = convo) do
    BearController.index(convo)
  end

  defp route(%Convo{path: "/api/bears"} = convo) do
    Servy.Api.BearController.index(convo)
  end

  defp route(%Convo{method: "POST", path: "/api/bears"} = convo) do
    Servy.Api.BearController.create(convo)
  end

  defp route(%Convo{path: "/bears/new"} = convo) do
    serve_file("form.html", convo)
  end

  defp route(%Convo{path: "/bears/" <> id} = convo) do
    params = Map.put(convo.params, "id", id)
    BearController.show(convo, params)
  end

  defp route(%Convo{method: "DELETE", path: "/bears/" <> id} = convo) do
    params = Map.put(convo.params, "id", id)
    BearController.delete(convo, params)
  end

  defp route(%Convo{method: "POST", path: "/bears"} = convo) do
    BearController.create(convo, convo.params)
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

defmodule Servy.Handler.TestRequests do
  def about_req do
    """
    GET /about HTTP/1.1
    Host: example.com
    User-Agent: ExampleBrowser/1.0
    Accept: */*

    """
  end

  def wildlife_req do
    """
    GET /wildlife HTTP/1.1
    Host: example.com
    User-Agent: ExampleBrowser/1.0
    Accept: */*

    """
  end

  def bears_req do
    """
    GET /bears HTTP/1.1
    Host: example.com
    User-Agent: ExampleBrowser/1.0
    Accept: */*

    """
  end

  def bears_new_req do
    """
    GET /bears/new HTTP/1.1
    Host: example.com
    User-Agent: ExampleBrowser/1.0
    Accept: */*

    """
  end

  def bears_1_req do
    """
    GET /bears?id=1 HTTP/1.1
    Host: example.com
    User-Agent: ExampleBrowser/1.0
    Accept: */*

    """
  end

  def bear_req do
    """
    GET /bears/1 HTTP/1.1
    Host: example.com
    User-Agent: ExampleBrowser/1.0
    Accept: */*

    """
  end

  def bears_post do
    """
    POST /bears HTTP/1.1
    Host: example.com
    User-Agent: ExampleBrowser/1.0
    Accept: */*
    Content-Type: application/x-www-form-urlencoded
    Content-Length: 21

    name=Baloo&type=Brown
    """
  end

  def del_req do
  end

  def bigfoot_req do
    """
    GET /bigfoot HTTP/1.1
    Host: example.com
    User-Agent: ExampleBrowser/1.0
    Accept: */*

    """
  end
end
