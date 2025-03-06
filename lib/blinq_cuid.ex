defmodule Blinq.Cuid do
  @moduledoc """
  Module for generating CUID strings.
  """

  # Base64 URL-safe alphabet used in CUID generation
  @alphabet "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"

  @doc """
  Generates a new CUID string.

  ## Examples

      iex> CuidGenerator.new()
      "cuid-xyz..."
  """
  def new do
    timestamp = System.os_time(:microsecond) |> rem(10_000_000)
    random_part = generate_randomness()
    sequence_number = :rand.uniform(999)

    "#{timestamp}-#{random_part}#{sequence_number}"
  end

  defp generate_randomness do
    Enum.map(1..21, fn _ -> String.at(@alphabet, :rand.uniform(64) - 1) end)
    |> List.to_string()
  end
end
