defmodule Servy.View do
  alias Servy.Convo

  @templates_path Path.expand("templates", File.cwd!())

  def render(%Convo{} = convo, template, bindings) do
    content =
      @templates_path
      |> Path.join(template)
      |> EEx.eval_file(bindings)

    %{convo | resp_body: content}
  end
end
