defmodule Safe.OtpVersionTest do
  use ExUnit.Case, async: true

  alias Safe.OtpVersion

  test "accepts the minimum release" do
    assert :ok = OtpVersion.check("25")
  end

  test "accepts newer releases" do
    assert :ok = OtpVersion.check("29")
  end

  test "rejects older releases" do
    assert {:error, {:unsupported_otp, "24", 25}} = OtpVersion.check("24")
  end

  test "rejects unparseable releases" do
    assert {:error, {:unsupported_otp, "R16B", 25}} = OtpVersion.check("R16B")
  end

  test "accepts the running release" do
    assert :ok = OtpVersion.check()
  end
end
