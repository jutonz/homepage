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
    numbers
    user_id
    sighted_date
    sighted_time
  ]a

  @optional_params ~w[
  ]a

  @params @required_params ++ @optional_params

  @spec changeset(t(), map()) :: Ecto.Changeset.t(t())
  def changeset(sighting, params) do
    sighting
    |> cast(params, @params)
    |> update_sighted_at()
    |> validate_required(@required_params)
    |> validate_inclusion(:direction, ~w[North South], message: "must be North or South")
  end

  defp update_sighted_at(changeset) do
    date = get_change(changeset, :sighted_date)
    time = get_change(changeset, :sighted_time)

    if date && time do
      {:ok, naive} = NaiveDateTime.new(date, time)
      timezone = Application.fetch_env!(:client, :default_timezone)

      datetime =
        naive
        |> DateTime.from_naive!(timezone)
        |> DateTime.shift_zone!("Etc/UTC")

      put_change(changeset, :sighted_at, datetime)
    else
      changeset
    end
  end
end
