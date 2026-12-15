defmodule Safe.Cmd do
  @moduledoc false
  @callback cmd(executable :: String.t(), args :: [String.t()], opts :: keyword()) ::
              {Collectable.t(), non_neg_integer()}
end
