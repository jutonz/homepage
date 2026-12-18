Application.put_env(:wallaby, :base_url, ClientWeb.Endpoint.url())

{:ok, _} = Application.ensure_all_started(:mox)
{:ok, _} = Application.ensure_all_started(:ex_machina)
{:ok, _} = Application.ensure_all_started(:wallaby)

pool_sizes = Enum.map([Client.Repo, Twitch.Repo], & &1.config()[:pool_size])
ExUnit.start(max_cases: Enum.min([ExUnit.configuration()[:max_cases] | pool_sizes]))

Ecto.Adapters.SQL.Sandbox.mode(Client.Repo, :manual)
Ecto.Adapters.SQL.Sandbox.mode(Twitch.Repo, :manual)
