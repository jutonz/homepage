defmodule Client.Influx.AwairSubscriberTest do
  use ExUnit.Case, async: true

  alias Client.Awair.AirData
  alias Client.Influx
  alias Client.Influx.AwairSubscriber

  test "does not run in the test environment" do
    child_ids = for {id, _, _, _} <- Supervisor.which_children(Client.Supervisor), do: id

    refute AwairSubscriber in child_ids
  end

  test "writes each awair event to Influx" do
    name = unique_server_name()
    pid = start_subscriber()

    Phoenix.PubSub.broadcast(Client.PubSub, "awair", %{
      data: %AirData{co2: 600.0, timestamp: ~U[2024-06-01 12:00:00Z]},
      name: name
    })

    :sys.get_state(pid)
    assert_received {:influx_write, conn, "air_quality,server=" <> ^name <> " " <> rest}

    assert conn.method == "POST"
    assert conn.request_path == "/api/v2/write"
    config = Application.get_env(:client, :influx)
    assert conn.query_params == %{"org" => config[:org], "bucket" => "data"}
    assert Plug.Conn.get_req_header(conn, "authorization") == ["Token #{config[:token]}"]
    assert Plug.Conn.get_req_header(conn, "content-type") == ["text/plain"]
    assert rest =~ "co2=600.0"
    assert String.ends_with?(rest, " 1717243200000000000")
  end

  test "ignores messages that are not awair events" do
    pid = start_subscriber()

    send(pid, %{unexpected: true})
    :sys.get_state(pid)

    assert Process.alive?(pid)
  end

  defp start_subscriber do
    test_pid = self()

    Req.Test.stub(Influx, fn conn ->
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      conn = Plug.Conn.fetch_query_params(conn)
      send(test_pid, {:influx_write, conn, body})
      Plug.Conn.send_resp(conn, 204, "")
    end)

    pid = start_supervised!(AwairSubscriber)
    Req.Test.allow(Influx, test_pid, pid)
    :sys.get_state(pid)
    pid
  end

  defp unique_server_name, do: "server-#{System.unique_integer([:positive])}"
end
