defmodule Servy.LostUserServer do
  @name __MODULE__

  def listen_loop(four_oh_fours) do
    receive do
      {sender, :bump_count, path} ->
        new_state = Map.update(four_oh_fours, path, 1, fn val -> val + 1 end)
        send(sender, {:response, {path, Map.get(new_state, path)}})
        listen_loop(new_state)

      {sender, :get_count, path} ->
        count = Map.get(four_oh_fours, path, 0)
        send(sender, {:response, {path, count}})

        listen_loop(four_oh_fours)

      {sender, :get_all_counts} ->
        send(sender, {:response, four_oh_fours})

        listen_loop(four_oh_fours)
    end
  end

  def start() do
    pid = spawn(__MODULE__, :listen_loop, [%{}])
    Process.register(pid, @name)
    pid
  end

  def bump_count(path) do
    send(@name, {self(), :bump_count, path})

    receive do
      {:response, {_path, count}} -> {path, count}
    end
  end

  def get_count(path) do
    send(@name, {self(), :get_count, path})

    receive do
      {:response, {^path, count}} -> count
    end
  end

  def get_all_counts() do
    send(@name, {self(), :get_all_counts})

    receive do
      {:response, all_counts} ->
        all_counts
    end
  end
end
