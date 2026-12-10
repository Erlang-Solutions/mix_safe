defmodule Safe.HttpClient.Stub do
  @moduledoc false
  @behaviour Safe.HttpClient

  @impl true
  def get(url) do
    case Process.get(:http_stub) do
      nil -> raise "No HTTP stub set for #{url}"
      fun -> fun.(url)
    end
  end

  def set(fun), do: Process.put(:http_stub, fun)
end

Application.put_env(:mix_safe, :http_client, Safe.HttpClient.Stub)
Logger.configure(level: :warning)
# Mimic must copy every module it mocks before the suite starts: it replaces
# the module with a proxy that routes calls to per-process stubs, which keeps
# async tests isolated. Add a line here for each new module a test stubs.
Mimic.copy(Safe.Utilities.System)
ExUnit.start()
ExUnit.configure(exclude: [:integration])
