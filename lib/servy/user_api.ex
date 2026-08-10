defmodule UserApi do
  def query(user_id) do
    api_url(user_id)
    |> send_request()
    |> handle_response()
  end

  def api_url(id) do
    "https://jsonplaceholder.typicode.com/users/#{URI.encode(id)}"
  end

  @spec build_request(String.t(), atom()) :: Req.Request.t()
  def build_request(uri, method \\ :get) do
    Req.new(method: method, url: uri)
  end

  @spec send_request(String.t(), atom()) :: {:ok, Req.Response.t()} | {:error, Exception.t()}
  def send_request(uri, method \\ :get) do
    Req.request(method: method, url: uri)
  end

  def handle_response({:ok, %Req.Response{status: 200, body: body}}) do
    body
    |> get_in(["address", "city"])
    |> then(&{:ok, &1})
  end

  def handle_response({:ok, %Req.Response{status: _status, body: body}}) do
    get_in(body, ["messages"])
  end

  def handle_response({:error, %{reason: reason}}) do
    {:error, reason}
  end
end
