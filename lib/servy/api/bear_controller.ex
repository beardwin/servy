defmodule Servy.Api.BearController do
  alias Servy.Convo
  alias Servy.Wildthings

  def index(%Convo{} = convo) do
    json = Wildthings.list_bears() |> Jason.encode!()
    convo = %{convo | resp_body: json}
    Convo.put_resp_content_type(convo, "application/json")
  end

  def create(%Convo{} = convo) do
    IO.inspect(convo)
    bear = convo.params

    %{convo | resp_body: "Created a #{bear["type"]} bear named #{bear["name"]}!", status: 201}
    |> Convo.put_resp_content_type("text/html")
  end
end
