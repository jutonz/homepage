defmodule Client.Trains.SightingInput do
  use Ecto.Schema
  import Ecto.Changeset

  @type t :: %__MODULE__{
          cars: integer() | nil,
          direction: String.t() | nil,
          log_id: integer() | nil,
          numbers: [integer()] | nil,
          sighted_at: DateTime.t() | nil,
          sighted_date: Date.t() | nil,
          sighted_time: Time.t() | nil,
          user_id: integer() | nil
        }

  @primary_key false
  embedded_schema do
    field(:cars, :integer)
    field(:direction, :string)
    field(:log_id, :id)
    field(:numbers, {:array, :integer})
    field(:sighted_at, :utc_datetime)
    field(:sighted_date, :date)
    field(:sighted_time, :time)
    field(:user_id, :id)
  end

  @required_params ~w[
    cars
    direction
    log_id
    numbers
    sighted_at
    sighted_date
    sighted_time
    user_id
  ]a

  @spec changeset(map()) :: Ecto.Changeset.t(t())
  def changeset(params) do
    %__MODULE__{}
    |> cast(params, @required_params)
    |> update_sighted_at()
    |> validate_required(@required_params)
    |> validate_inclusion(:direction, ~w[North South], message: "must be North or South")
  end

  @spec new(map()) :: {:ok, t()} | {:error, Ecto.Changeset.t(t())}
  def new(params) do
    params |> changeset() |> apply_action(:insert)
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
