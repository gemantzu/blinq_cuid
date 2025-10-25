defmodule Blinq.Cuid do
  @moduledoc """
  Collision-resistant ids.
  """

  @doc """
  Generates and returns a new CUID.
  """
  @spec generate() :: String.t()
  def generate do
    Enum.join([
      "c",
      timestamp(),
      format_counter(),
      fingerprint(),
      random_block(),
      random_block()
    ])
    |> String.downcase()
  end

  ## Helpers

  @block_size 4
  @base 36
  @discrete_values 1_679_616

  defp format_counter do
    # Use the current timestamp as a pseudo-counter to avoid statefulness
    {{y, m, d}, {h, min, s}} = :calendar.local_time()

    "#{y}#{m}#{d}#{h}#{min}#{s}"
    |> Integer.to_string(@base)
    |> String.rjust(@block_size, ?0)
  end

  defp timestamp do
    {mega, sec, micro} = :os.timestamp()

    ((mega * 1_000_000 + sec) * 1_000_000 + micro)
    |> rem(@discrete_values * @discrete_values)
    |> Integer.to_string(@base)
  end

  defp random_block do
    :random.uniform(@discrete_values - 1)
    |> Integer.to_string(@base)
    |> String.rjust(@block_size, ?0)
  end

  @operator @base * @base

  defp fingerprint do
    pid = rem(System.pid_to_list() |> List.to_integer(), @operator) * @operator
    hostname = :inet.gethostname() |> elem(1) |> to_charlist()
    hostid = rem(Enum.sum(hostname) + Enum.count(hostname) + @base, @operator)
    (pid + hostid) |> Integer.to_string(@base)
  end
end
