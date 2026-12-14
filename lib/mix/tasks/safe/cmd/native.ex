defmodule Safe.Cmd.Native do
  @moduledoc false
  @behaviour Safe.Cmd

  @impl true
  # safe-ignore System.cmd/3
  def cmd(executable, args, opts), do: System.cmd(executable, args, opts)
end
