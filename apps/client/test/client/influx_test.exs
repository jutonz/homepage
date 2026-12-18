defmodule Client.InfluxTest do
  use ExUnit.Case, async: true

  alias Client.Influx
  alias Client.Influx.LineData

  @line_data %LineData{
    measurement: "air_quality",
    tags: %{"server" => "test"},
    values: %{"co2" => 600},
    timestamp: ~U[2024-06-01 12:00:00Z]
  }

  describe "write/2" do
    test "returns ok when Influx accepts the write" do
      Req.Test.stub(Influx, &Plug.Conn.send_resp(&1, 204, ""))

      assert {:ok, %Req.Response{status: 204}} = Influx.write(@line_data, "data")
    end

    for status <- [400, 500] do
      test "returns an error when Influx rejects the write with #{status}" do
        Req.Test.stub(Influx, &Plug.Conn.send_resp(&1, unquote(status), "boom"))

        assert {:error, %Req.Response{status: unquote(status)}} =
                 Influx.write(@line_data, "data")
      end
    end

    test "returns an error when Influx is unreachable" do
      Req.Test.stub(Influx, &Req.Test.transport_error(&1, :econnrefused))

      assert {:error, %Req.TransportError{reason: :econnrefused}} =
               Influx.write(@line_data, "data")
    end
  end

  describe "subscribe_awair?/1" do
    test "is true when the config does not set it" do
      assert Influx.subscribe_awair?([])
    end

    test "is false when the config turns it off" do
      refute Influx.subscribe_awair?(subscribe_awair: false)
    end
  end
end
