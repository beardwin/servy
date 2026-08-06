defmodule HandlerTest do
  use ExUnit.Case

  import Servy.Handler, only: [handle: 1]

  test "GET /wildthings" do
    request = """
    GET /wildthings HTTP/1.1\r
    Host: example.com\r
    User-Agent: ExampleBrowser/1.0\r
    Accept: */*\r
    \r
    """

    response = handle(request)

    assert response == """
           HTTP/1.1 200 OK\r
           Content-Type: text/html\r
           Content-Length: 20\r
           \r
           Bears, Lions, Tigers
           """
  end

  @tag :skip
  test "DELETE /bears/<id>" do
    request = """
    DELETE /bears/1 HTTP/1.1\r
    Host: example.com\r
    User-Agent: ExampleBrowser/1.0\r
    Accept: */*\r
    \r
    """

    response = handle(request)

    assert response == """
           HTTP/1.1 204 No Content\r
           Content-Type: text/html\r
           Content-Length: 14\r
           \r
           Deleted bear 1
           """
  end

  test "GET /api/bears" do
    request = """
    GET /api/bears HTTP/1.1\r
    Host: example.com\r
    User-Agent: ExampleBrowser/1.0\r
    Accept: */*\r
    \r
    """

    response = handle(request)

    expected_response = """
    HTTP/1.1 200 OK\r
    Content-Type: application/json\r
    Content-Length: 605\r
    \r
      [
    {"id": 1, "name": "Teddy", "type": "Brown", "hibernating": true},
    {"id": 2, "name": "Smokey", "type": "Black", "hibernating": false},
    {"id": 3, "name": "Paddington", "type": "Brown", "hibernating": false},
    {"id": 4, "name": "Scarface", "type": "Grizzly", "hibernating": true},
    {"id": 5, "name": "Snow", "type": "Polar", "hibernating": false},
    {"id": 6, "name": "Brutus", "type": "Grizzly", "hibernating": false},
    {"id": 7, "name": "Rosie", "type": "Black", "hibernating": true},
    {"id": 8, "name": "Roscoe", "type": "Panda", "hibernating": false},
    {"id": 9, "name": "Iceman", "type": "Polar", "hibernating": true},
    {"id": 10, "name": "Kenai", "type": "Grizzly", "hibernating": false}
    ]
    """

    assert remove_whitespace(response) == remove_whitespace(expected_response)
  end

  @tag :skip
  test "POST /api/bears" do
    request = """
    POST /api/bears HTTP/1.1\r
    Host: example.com\r
    User-Agent: ExampleBrowser/1.0\r
    Accept: */*\r
    Content-Type: application/json\r
    Content-Length: 21\r
    \r
    {"name": "Breezly", "type": "Polar"}
    """

    response = handle(request)

    assert response == """
           HTTP/1.1 201 Created\r
           Content-Type: text/html\r
           Content-Length: 35\r
           \r
           Created a Polar bear named Breezly!
           """
  end

  @whitespace_regex ~r{\s}

  defp remove_whitespace(text) do
    String.replace(text, @whitespace_regex, "")
  end
end
