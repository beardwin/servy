defmodule Timer do
  def remind(message, seconds \\ 1) do
    spawn(Timer, :set_reminder, [message, seconds * 1000])
  end

  def set_reminder(message, seconds) do
    :timer.sleep(seconds)
    IO.puts(message)
  end
end
