defmodule Servy.HttpClient do
  # client() ->
  #     SomeHostInNet = "localhost", % to make it runnable on one machine
  #     {ok, Sock} = gen_tcp:connect(SomeHostInNet, 5678,
  #                                  [binary, {packet, 0}]),
  #     ok = gen_tcp:send(Sock, "Some Data"),
  #     ok = gen_tcp:close(Sock).
  def send(host \\ ~c"localhost", port \\ 5678) do
    {:ok, socket} = :gen_tcp.connect(host, port, [:binary, packet: :raw, active: false])

    :ok =
      :gen_tcp.send(socket, """
      GET /wildthings HTTP/1.1\r
      Host: example.com\r
      User-Agent: ExampleBrowser/1.0\r
      Accept: */*\r
      \r
      """)

    {:ok, response} = :gen_tcp.recv(socket, 0)
    :ok = :gen_tcp.close(socket)

    response
  end
end
