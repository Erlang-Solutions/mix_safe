defmodule Safe.HttpClient.Httpc do
  @moduledoc false
  @behaviour Safe.HttpClient

  # OTP's built-in :httpc (inets). Redirects are followed automatically;
  # httpc caps them at 4 (HTTP_MAX_REDIRECTS in inets).

  # httpc sends no User-Agent by default; some hosts (e.g. hex.pm) reject that.
  @user_agent ~c"mix_safe/#{Mix.Project.config()[:version]}"

  @impl true
  def get(url) do
    uri = URI.parse(url)
    host = to_charlist(uri.host)

    ssl_options = [
      verify: :verify_peer,
      cacerts: :certifi.cacerts(),
      depth: 3,
      server_name_indication: host,
      customize_hostname_check: [
        {:match_fun, :public_key.pkix_verify_hostname_match_fun(:https)}
      ]
    ]

    http_options = [
      ssl: ssl_options,
      connect_timeout: 10_000,
      # httpc's timeout covers the whole request, not each receive. The SAFE
      # release tarball is ~30 MB, so leave room for slow connections.
      timeout: 300_000,
      autoredirect: true
    ]

    case :httpc.request(:get, {to_charlist(url), [{~c"user-agent", @user_agent}]}, http_options, body_format: :binary) do
      {:ok, {{_version, 200, _reason}, _headers, body}} ->
        {:ok, body}

      {:ok, {{_version, code, _reason}, _headers, _body}} ->
        {:error, {:http_error, code}}

      {:error, reason} ->
        {:error, {:request_failed, reason}}
    end
  end
end
