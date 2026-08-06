defmodule Servy.Parser do
  alias Servy.Convo

  @moduledoc """
  Parser module for HTTP requests.

  Parses raw HTTP request strings into `Servy.Convo` structs containing
  method, path, headers, and parameters.
  """

  def parse(request) do
    [top, params_string] = String.split(request, "\r\n\r\n")
    IO.puts(inspect(%{top: top, params_string: params_string}))

    [request_line | header_lines] = String.split(top, "\r\n")
    IO.puts(inspect(%{request_line: request_line, header_lines: header_lines}))

    [method, path, _] = String.split(request_line, " ")

    headers = parse_headers(header_lines)
    params = parse_params(headers["Content-Type"], params_string)
    %Convo{method: method, path: path, params: params, headers: headers}
  end

  @doc """
  Parses the given param string of the form `key1=value1&key2=value2`
  into a map with corresponding keys and values.

  ## Examples
  iex> params_string = "name=Baloo&type=Brown"
  iex> Servy.Parser.parse_params("application/x-www-form-urlencoded", params_string)
  %{"name" => "Baloo", "type" => "Brown"}
  iex> Servy.Parser.parse_params("multipart/form-data", params_string)
  %{}
  """
  def parse_params("application/x-www-form-urlencoded", params_string) do
    params_string |> String.trim() |> URI.decode_query()
  end

  def parse_params("application/json", params_string) do
    params_string |> String.trim() |> Jason.decode!()
  end

  def parse_params(_, params_string) do
    IO.puts("failed to parse params: #{params_string}")
    %{}
  end

  def parse_headers(header_lines) do
    Enum.reduce(header_lines, %{}, fn line, headers ->
      [key, value] = String.split(line, ": ")
      Map.put(headers, key, value)
    end)
  end
end
