defmodule Safe.OtpVersion do
  @moduledoc """
  Checks that the running Erlang/OTP release is supported.

  mix_safe needs OTP 25+ for `:public_key.cacerts_get/0`, which loads the
  operating system's trusted CA certificates for HTTPS downloads.
  """

  @minimum 25

  @doc "The lowest supported OTP major release."
  def minimum, do: @minimum

  @doc """
  Returns `:ok` when `release` (default: the running OTP major release) is
  supported, or `{:error, {:unsupported_otp, release, minimum}}` otherwise.
  """
  def check(release \\ System.otp_release()) do
    case Integer.parse(release) do
      {major, _} when major >= @minimum -> :ok
      _ -> {:error, {:unsupported_otp, release, @minimum}}
    end
  end
end
