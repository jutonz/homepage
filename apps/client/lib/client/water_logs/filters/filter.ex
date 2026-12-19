defmodule Client.WaterLogs.Filter do
  use Ecto.Schema
  alias Client.WaterLogs.Filter

  @type t :: %__MODULE__{
          id: Ecto.UUID.t() | nil,
          water_log_id: Ecto.UUID.t() | nil,
          lifespan: integer | nil,
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  @primary_key {:id, :binary_id, autogenerate: true}

  schema "water_log_filters" do
    field(:water_log_id, Ecto.UUID)
    field(:lifespan, :integer)
    timestamps()
  end

  @spec changeset(t(), map()) :: Ecto.Changeset.t(t())
  def changeset(%Filter{} = filter, attrs \\ %{}) do
    filter
    |> Ecto.Changeset.cast(attrs, ~w[lifespan]a)
    |> Ecto.Changeset.validate_required(~w[water_log_id]a)
    |> Ecto.Changeset.validate_number(:lifespan, greater_than: 0)
  end
end
