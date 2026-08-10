defmodule Servy.Plugins do
  require Logger
  alias Servy.Convo

  def rewrite_path(%Convo{path: path} = convo) do
    regex = ~r{\/(?<thing>\w+)\?id=(?<id>\d+)}
    captures = Regex.named_captures(regex, path)
    rewrite_path_captures(convo, captures)
  end

  def rewrite_path_captures(%Convo{} = convo, %{"thing" => thing, "id" => id}) do
    %{convo | path: "/#{thing}/#{id}"}
  end

  def rewrite_path_captures(%Convo{} = convo, nil), do: convo

  def log(%Convo{} = convo) do
    if Mix.env() == :dev do
      IO.inspect(convo)
    end

    convo
  end

  @doc "Logs 404 requests"
  def track(%Convo{status: 404, path: path} = convo) do
    if Mix.env() != :test do
      Logger.warning("Route not found: #{path}")
    end

    Servy.LostUserServer.bump_count(path)

    convo
  end

  def track(%Convo{} = convo), do: convo

  def emojify(%Convo{status: 200} = convo) do
    emojies = String.duplicate("💃", 5)
    body = emojies <> "\n#{convo.resp_body}" <> emojies

    %{convo | resp_body: body}
  end

  def emojify(%Convo{} = convo), do: convo

  def put_content_length(convo) do
    resp_headers = Map.put(convo.resp_headers, "Content-Length", String.length(convo.resp_body))

    %{convo | resp_headers: resp_headers}
  end

  def format_response_headers(%Convo{} = convo) do
    Enum.map(convo.resp_headers, fn {key, value} -> "#{key}: #{value}\r" end)
    |> Enum.sort()
    |> Enum.reverse()
    |> Enum.join("\n")
  end
end
