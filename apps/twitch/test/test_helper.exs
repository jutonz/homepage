{:ok, _} = Application.ensure_all_started(:ex_machina)
{:ok, _} = Application.ensure_all_started(:mox)

ExUnit.start(max_cases: min(ExUnit.configuration()[:max_cases], Twitch.Repo.config()[:pool_size]))

Ecto.Adapters.SQL.Sandbox.mode(Twitch.Repo, :manual)
