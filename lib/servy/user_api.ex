defmodule UserApi do
  def query(user_id) do
    api_url(user_id)
    |> send_request()
    |> handle_response()
  end

  def api_url(id) do
    "https://jsonplaceholder.typicode.com/users/#{URI.encode(id)}"
  end

  @spec build_request(String.t(), Finch.Request.method()) :: Finch.Request.t()
  def build_request(uri, method \\ :get) do
    Finch.build(method, uri)
  end

  @spec send_request(String.t(), Finch.Request.method()) :: Finch.Response.t()
  def send_request(uri, method \\ :get) do
    Finch.start_link(name: UserApiExercise)
    Finch.build(method, uri) |> Finch.request(UserApiExercise)
  end

  def handle_response({:ok, %Finch.Response{status: 200, body: body}}) do
    Jason.decode!(body)
    |> get_in(["address", "city"])
    |> then(&{:ok, &1})
  end

  def handle_response({:ok, %Finch.Response{status: _status, body: body}}) do
    Jason.decode(body, keys: :atoms) |> get_in([:messages])
  end

  def handle_response({:error, %{reason: reason}}) do
    {:error, reason}
  end
end
