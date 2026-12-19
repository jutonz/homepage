defmodule Client.WaterLogs.Entry do
  use Ecto.Schema
  alias Client.WaterLogs.Entry

  @type t :: %__MODULE__{
          id: Ecto.UUID.t() | nil,
          ml: integer | nil,
          user_id: integer | nil,
          water_log_id: Ecto.UUID.t() | nil,
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  @primary_key {:id, :binary_id, autogenerate: true}

  schema "water_log_entries" do
    field(:ml, :integer)
    field(:user_id, :integer)
    field(:water_log_id, Ecto.UUID)
    timestamps()
  end

  @spec changeset(t(), map()) :: Ecto.Changeset.t(t())
  def changeset(%Entry{} = entry, attrs \\ %{}) do
    entry
    |> Ecto.Changeset.cast(attrs, ~w[ml]a)
    |> Ecto.Changeset.validate_required(~w[ml user_id water_log_id]a)
  end
end
