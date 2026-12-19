defmodule Client.Trains.SightingInputTest do
  use Client.DataCase, async: true
  alias Client.Trains.SightingInput

  describe "new/1" do
    test "returns a typed input for valid params" do
      params = valid_params()

      assert {:ok, %SightingInput{} = input} = SightingInput.new(params)
      assert input.cars == params.cars
      assert input.numbers == params.numbers
      assert input.log_id == params.log_id
    end

    test "direction must be North or South" do
      params = valid_params(direction: "blah")

      {:error, changeset} = SightingInput.new(params)

      assert errors_on(changeset)[:direction] == ["must be North or South"]
      assert changeset.action == :insert
    end

    test "requires every field" do
      {:error, changeset} = SightingInput.new(%{})
      errors = errors_on(changeset)

      for field <- ~w[cars direction log_id numbers sighted_date sighted_time user_id]a do
        assert errors[field] == ["can't be blank"]
      end
    end

    test "combines sighted_date and sighted_time into sighted_at" do
      now = DateTime.now!("America/New_York")

      params =
        valid_params(sighted_date: DateTime.to_date(now), sighted_time: DateTime.to_time(now))

      {:ok, input} = SightingInput.new(params)

      expected =
        now
        |> DateTime.shift_zone!("Etc/UTC")
        |> DateTime.truncate(:second)

      assert input.sighted_at == expected
    end
  end

  defp valid_params(overrides \\ []) do
    :train_sighting
    |> params_for(log_id: 1)
    |> Map.merge(%{numbers: [100], user_id: 1})
    |> Map.merge(Map.new(overrides))
  end
end
