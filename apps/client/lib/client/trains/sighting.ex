defmodule Client.Trains.Sighting do
  use Ecto.Schema
  import Ecto.Changeset

  @type t :: %__MODULE__{
          id: integer() | nil,
          log_id: integer() | nil,
          cars: integer() | nil,
          direction: String.t() | nil,
          sighted_at: DateTime.t() | nil,
          sighted_date: Date.t() | nil,
          sighted_time: Time.t() | nil,
          user_id: integer() | nil,
          numbers: [integer()] | nil,
          inserted_at: DateTime.t() | nil,
          updated_at: DateTime.t() | nil
        }

  schema "train_sightings" do
    belongs_to(:log, Client.Trains.Log)
    has_many(:engine_sightings, Client.Trains.EngineSighting)
    has_many(:engines, through: [:engine_sightings, :engine])
    field(:sighted_at, :utc_datetime)
    field(:direction, :string)
    field(:cars, :integer)
    timestamps(type: :utc_datetime)

    field(:sighted_date, :date, virtual: true)
    field(:sighted_time, :time, virtual: true)
    field(:user_id, :id, virtual: true)
    field(:numbers, {:array, :integer}, virtual: true)
  end

  @required_params ~w[
    cars
    direction
    log_id
    sighted_at
  ]a

  @spec changeset(t(), map()) :: Ecto.Changeset.t(t())
  def changeset(sighting, params) do
    sighting
    |> cast(params, @required_params)
    |> validate_required(@required_params)
  end
end
