defmodule Client.Trains.Log do
  use Ecto.Schema
  import Ecto.Changeset

  @type t :: %__MODULE__{
          id: integer() | nil,
          user_id: integer() | nil,
          location: String.t() | nil,
          inserted_at: DateTime.t() | nil,
          updated_at: DateTime.t() | nil
        }

  schema "train_logs" do
    belongs_to(:user, Client.User)
    field(:location, :string)
    timestamps(type: :utc_datetime)
  end

  @required_params ~w[location user_id]a

  @spec changeset(t(), map()) :: Ecto.Changeset.t(t())
  def changeset(log, params) do
    log
    |> cast(params, @required_params)
    |> validate_required(@required_params)
    |> unique_constraint(:location, name: :train_logs_user_id_location_index)
    |> foreign_key_constraint(:user_id, name: :train_logs_user_id_fkey)
  end
end
