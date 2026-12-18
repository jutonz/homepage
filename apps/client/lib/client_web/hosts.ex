defmodule ClientWeb.Hosts do
  alias ClientWeb.Endpoint

  @spec base_url(String.t() | nil) :: String.t()
  def base_url(request_host) do
    primary = URI.parse(Endpoint.url())

    if request_host in known() do
      URI.to_string(%{primary | host: request_host})
    else
      URI.to_string(primary)
    end
  end

  defp known, do: Application.get_env(:client, :known_hosts, [Endpoint.host()])
end
