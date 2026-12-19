defmodule Client.Trains.EngineSighting do
  use Ecto.Schema
  import Ecto.Changeset

  alias Client.{
    Trains.Engine,
    Trains.Sighting
  }

  @type t :: %__MODULE__{
          id: integer() | nil,
          engine_id: integer() | nil,
          sighting_id: integer() | nil,
          inserted_at: DateTime.t() | nil,
          updated_at: DateTime.t() | nil
        }

  schema "train_engine_sightings" do
    belongs_to(:engine, Engine)
    belongs_to(:sighting, Sighting)
    timestamps(type: :utc_datetime)
  end

  @required_params ~w[engine_id sighting_id]a

  @spec changeset(t(), map()) :: Ecto.Changeset.t(t())
  def changeset(engine_sighting, params) do
    engine_sighting
    |> cast(params, @required_params)
    |> validate_required(@required_params)
  end
end
