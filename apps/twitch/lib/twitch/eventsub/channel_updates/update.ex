defmodule Twitch.Eventsub.ChannelUpdates.Update do
  use Ecto.Schema
  import Ecto.Changeset

  @type t :: %__MODULE__{
          id: integer() | nil,
          twitch_user_id: String.t() | nil,
          title: String.t() | nil,
          category_id: String.t() | nil,
          category_name: String.t() | nil,
          type: String.t() | nil,
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  schema "twitch_channel_updates" do
    field(:twitch_user_id, :string)
    field(:title, :string)
    field(:category_id, :string)
    field(:category_name, :string)
    field(:type, :string)
    timestamps()
  end

  @required_attrs ~w[twitch_user_id type]a
  @optional_attrs ~w[title category_id category_name]a
  @attrs @required_attrs ++ @optional_attrs
  @spec changeset(t(), map()) :: Ecto.Changeset.t()
  def changeset(%__MODULE__{} = sub, attrs \\ %{}) do
    sub
    |> cast(attrs, @attrs)
    |> validate_required(@required_attrs)
  end
end
