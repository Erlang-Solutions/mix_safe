defmodule Safe.Cmd.Stub do
  @moduledoc false
  @behaviour Safe.Cmd

  @impl true
  def cmd(executable, args, opts) do
    case Process.get(:cmd_stub) do
      nil -> raise "No cmd stub set for #{executable}"
      fun -> fun.(executable, args, opts)
    end
  end

  def set(fun), do: Process.put(:cmd_stub, fun)
end
