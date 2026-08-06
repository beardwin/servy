defmodule Servy.Wildthings do
  alias Servy.Bear

  @spec list_bears() :: [%Bear{}]
  def list_bears do
    result = Path.expand("db", File.cwd!()) |> Path.join("bears.json") |> File.read()

    case result do
      {:error, _} ->
        result

      {:ok, content} ->
        content
        |> Jason.decode!(keys: :atoms)
        |> Map.fetch!(:bears)
        |> Enum.map(&struct(Bear, &1))
    end
  end

  def get_bear(id) when is_integer(id) do
    Enum.find(list_bears(), fn bear -> bear.id == id end)
  end

  def get_bear(id) when is_binary(id) do
    id |> String.to_integer() |> get_bear
  end

  def delete_bear(id) when is_integer(id) do
    Enum.filter(list_bears(), &(&1.id !== id))
  end

  def delete_bear(id) when is_binary(id) do
    id |> String.to_integer() |> delete_bear
  end
end
