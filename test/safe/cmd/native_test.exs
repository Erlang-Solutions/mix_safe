defmodule Safe.Cmd.NativeTest do
  use ExUnit.Case, async: true

  alias Safe.Cmd.Native

  test "returns the command's output and exit code 0" do
    assert {"hello\n", 0} = Native.cmd("echo", ["hello"], [])
  end

  test "returns a non-zero exit code" do
    assert {"", 3} = Native.cmd("sh", ["-c", "exit 3"], [])
  end

  test "passes args as a list without shell interpretation" do
    assert {"$HOME; echo injected\n", 0} = Native.cmd("echo", ["$HOME; echo injected"], [])
  end

  @tag :tmp_dir
  test "forwards the cd option", %{tmp_dir: tmp_dir} do
    File.write!(Path.join(tmp_dir, "marker"), "")

    assert {"marker\n", 0} = Native.cmd("ls", [], cd: tmp_dir)
  end

  test "forwards the stderr_to_stdout option" do
    assert {"err\n", 0} = Native.cmd("sh", ["-c", "echo err 1>&2"], stderr_to_stdout: true)
  end
end
