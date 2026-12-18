defmodule Client.Application do
  use Application
  require Logger

  # @file_renamer_path Application.compile_env!(:client, :file_renamer_path)

  # See https://hexdocs.pm/elixir/Application.html for more information on OTP
  # Applications
  def start(_type, _args) do
    redis_url = Application.get_env(:client, :redis_url)

    children =
      [
        Client.Repo,
        {Redix, {redis_url, [name: :redix]}},
        {Phoenix.PubSub, name: Client.PubSub},
        ClientWeb.Endpoint,
        Client.TwitchServer,
        ClientWeb.Telemetry,
        {Finch, name: ClientFinch}
      ] ++ awair_subscriber_children() ++ [Client.Awair.Supervisor]

    # See https://hexdocs.pm/elixir/Supervisor.html for other strategies and
    # supported options
    opts = [strategy: :one_for_one, name: Client.Supervisor]

    case :logger.add_handler(:sentry_handler, Sentry.LoggerHandler, %{}) do
      :ok ->
        :ok

      {:error, reason} ->
        Logger.warning("Failed to add the Sentry logger handler: #{inspect(reason)}")
    end

    Supervisor.start_link(children, opts)
  end

  defp awair_subscriber_children do
    if Client.Influx.subscribe_awair?(), do: [Client.Influx.AwairSubscriber], else: []
  end

  # Tell Phoenix to update the endpoint configuration whenever the application
  # is updated.
  def config_change(changed, _new, removed) do
    ClientWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
