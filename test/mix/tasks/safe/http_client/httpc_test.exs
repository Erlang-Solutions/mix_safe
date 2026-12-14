defmodule Safe.HttpClient.HttpcTest do
  use ExUnit.Case, async: true

  alias Safe.HttpClient.Httpc

  # Minimal HTTP/1.1 server on an ephemeral port. `respond` maps a request
  # path to a raw response; each raw request is sent to the test process.
  defp start_server(respond) do
    test = self()

    spawn_link(fn ->
      {:ok, listen} = :gen_tcp.listen(0, [:binary, active: false])
      {:ok, port} = :inet.port(listen)
      send(test, {:port, port})
      accept_loop(listen, test, respond)
    end)

    receive do
      {:port, port} -> port
    end
  end

  defp accept_loop(listen, test, respond) do
    {:ok, socket} = :gen_tcp.accept(listen)
    request = recv_headers(socket, "")
    [_method, path | _] = String.split(request, " ", parts: 3)
    send(test, {:request, request})
    :ok = :gen_tcp.send(socket, respond.(path))
    :gen_tcp.close(socket)
    accept_loop(listen, test, respond)
  end

  defp recv_headers(socket, acc) do
    if String.contains?(acc, "\r\n\r\n") do
      acc
    else
      {:ok, data} = :gen_tcp.recv(socket, 0, 5_000)
      recv_headers(socket, acc <> data)
    end
  end

  defp response(status, body, headers \\ []) do
    header_lines = Enum.map_join(headers, fn {k, v} -> "#{k}: #{v}\r\n" end)

    "HTTP/1.1 #{status} X\r\n" <>
      "Content-Length: #{byte_size(body)}\r\n" <>
      "Connection: close\r\n" <>
      header_lines <> "\r\n" <> body
  end

  test "returns the body on 200" do
    port = start_server(fn _path -> response(200, "hello") end)

    assert {:ok, "hello"} = Httpc.get("http://127.0.0.1:#{port}/file")
  end

  test "returns the body as a binary, not a charlist" do
    body = <<0, 1, 2, 255>>
    port = start_server(fn _path -> response(200, body) end)

    assert {:ok, ^body} = Httpc.get("http://127.0.0.1:#{port}/bin")
  end

  test "sends a mix_safe User-Agent" do
    port = start_server(fn _path -> response(200, "") end)

    Httpc.get("http://127.0.0.1:#{port}/")

    assert_received {:request, request}
    assert request =~ ~r/user-agent: mix_safe\/\d+\.\d+\.\d+/i
  end

  test "returns {:error, {:http_error, code}} on non-200" do
    port = start_server(fn _path -> response(404, "not found") end)

    assert {:error, {:http_error, 404}} = Httpc.get("http://127.0.0.1:#{port}/missing")
  end

  test "follows redirects" do
    port =
      start_server(fn
        "/old" -> response(302, "", [{"Location", "/new"}])
        "/new" -> response(200, "moved")
        _other -> response(500, "unexpected path")
      end)

    assert {:ok, "moved"} = Httpc.get("http://127.0.0.1:#{port}/old")
  end

  test "returns {:error, {:request_failed, reason}} when the connection fails" do
    {:ok, listen} = :gen_tcp.listen(0, [])
    {:ok, port} = :inet.port(listen)
    :gen_tcp.close(listen)

    assert {:error, {:request_failed, _reason}} = Httpc.get("http://127.0.0.1:#{port}/")
  end
end
