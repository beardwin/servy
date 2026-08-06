defmodule Triple do
  def triple(list) do
    triple(list, [])
  end

  def triple([head | tail], results) do
    triple(tail, [head * 3 | results])
  end

  def triple([], results), do: Enum.reverse(results)
end
