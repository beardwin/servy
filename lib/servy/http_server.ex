defmodule Servy.HttpServer do
  @moduledoc """
  A simple, straight forward HttpServer. This module demonstrates how to use Erlange libraries, 
  specifically `gen_tcp`, inside Elixir.
  """

  @doc """
  Starts the server on localhost at the given `port`.
  """
  def start(port \\ 5678) when is_integer(port) and port > 1023 do
    {:ok, listen_socket} =
      :gen_tcp.listen(port, [:binary, packet: :raw, active: false, reuseaddr: true])

    IO.puts("Listening for connection requests on port #{port}...\n")

    accept_loop(listen_socket)
  end

  @doc """
  Accepts client connections on the `listen_socket`
  """
  def accept_loop(listen_socket) do
    IO.puts("Waiting to accept a client connection...\n")

    # Suspends and waits for a client connection. When a connection is accepted, `client_socket`
    # is bound to a new client socket
    {:ok, client_socket} = :gen_tcp.accept(listen_socket)

    # Receives the request and sends a response over the client socket.
    pid = spawn(fn -> serve(client_socket) end)
    :ok = :gen_tcp.controlling_process(client_socket, pid)

    # Loop back to wait and accept the next connection
    accept_loop(listen_socket)
  end

  @doc """
  Receives the request on the `client_socket` and sends a response back over the same socket
  """
  def serve(client_socket) do
    IO.puts("#{inspect(self())}: Working on it!\n")

    client_socket
    |> read_request
    |> Servy.Handler.handle()
    |> write_response(client_socket)
  end

  @doc """
  Receives a request on the `client_socket`
  """
  def read_request(client_socket) do
    # `0` -> all available bytes
    {:ok, request} = :gen_tcp.recv(client_socket, 0)

    IO.puts("#{request}\n")

    request
  end

  @doc """
  Returns a generic HTTP response.
  """
  def generate_response(_request) do
    """
    HTTP/1.1 200 OK\r
    Content-Type: text/html\r
    Content-Length: 6\r
    \r
    <html><body>Hello!</body></html>
    """
  end

  @doc """
  Sends the `response` over the `client_socket`.
  """
  def write_response(response, client_socket) do
    :ok = :gen_tcp.send(client_socket, response)

    # Closes the client socket, ending the connection.
    # Does not close the listen socket!
    :gen_tcp.close(client_socket)
  end
end
