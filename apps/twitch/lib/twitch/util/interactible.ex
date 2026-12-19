defmodule Twitch.Util.Interactible do
  @type context :: map()

  @type result :: {:ok, context()} | {:error, context()}

  @callback up(context(), list()) :: result()
  @callback down(context(), list()) :: result()
end
