import Config

config :logger, level: :warning

config :mix_safe,
  cmd: Safe.Cmd.Stub,
  http_client: Safe.HttpClient.Stub
