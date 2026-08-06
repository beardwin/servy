defmodule Servy.BearController do
  alias Servy.Convo
  alias Servy.Wildthings
  alias Servy.Bear
  alias Servy.View

  def index(%Convo{} = convo) do
    bears =
      Wildthings.list_bears()
      |> Enum.sort(&Bear.order_asc_by_name(&1, &2))

    View.render(convo, "index.heex", bears: bears)
  end

  def show(%Convo{} = convo, %{"id" => id}) do
    bear = Wildthings.get_bear(id)
    View.render(convo, "show.heex", bear: bear)
  end

  def create(%Convo{} = convo, %{"type" => type, "name" => name}) do
    %{
      convo
      | status: 201,
        resp_body: "Created a #{type} bear named #{name}"
    }
  end

  def delete(%Convo{} = convo, %{"id" => id}) do
    Wildthings.delete_bear(id)
    %{convo | resp_body: "Deleted bear #{id}", status: 204}
  end
end
