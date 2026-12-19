defmodule Client.Influx do
  require Logger

  @path "/api/v2/write"
  @spec write(Client.Influx.LineData.t(), String.t()) ::
          {:ok, Req.Response.t()} | {:error, Req.Response.t() | Exception.t()}
  def write(line_data, bucket) do
    [
      method: :post,
      base_url: host(),
      url: @path,
      params: [org: org(), bucket: bucket],
      headers: headers(),
      body: Client.Influx.LineData.to_string(line_data)
    ]
    |> Keyword.merge(req_options())
    |> Req.request()
    |> handle_response()
  end

  def subscribe_awair?(config \\ config()) do
    Keyword.get(config, :subscribe_awair, true)
  end

  defp handle_response({:ok, %{status: 204} = resp}), do: {:ok, resp}

  defp handle_response({:ok, %{status: status, body: body} = resp}) do
    warn("Failed to write to InfluxDB (#{status}): #{inspect(body)}")
    {:error, resp}
  end

  defp handle_response({:error, err}) do
    warn("Failed to write to InfluxDB: #{Exception.message(err)}")
    {:error, err}
  end

  defp warn(message) do
    if config()[:log_errors] do
      Logger.warning("[#{__MODULE__}] #{message}")
    end
  end

  defp config, do: Application.get_env(:client, :influx)
  defp host, do: config()[:host]
  defp org, do: config()[:org]
  defp token, do: config()[:token]
  defp req_options, do: config()[:req_options] || []

  defp headers do
    [
      {"authorization", "Token #{token()}"},
      {"content-type", "text/plain"}
    ]
  end
end
