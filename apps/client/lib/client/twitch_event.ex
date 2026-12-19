defmodule Client.TwitchEvent do
  use Ecto.Schema
  import Ecto.Changeset
  alias Client.TwitchEvent

  @type t :: %__MODULE__{
          id: integer() | nil,
          channel: String.t() | nil,
          message: String.t() | nil,
          display_name: String.t() | nil,
          raw_event: String.t() | nil,
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  schema "twitch_events" do
    field(:channel, :string)
    field(:message, :string)
    field(:display_name, :string)
    field(:raw_event, :string)

    timestamps()
  end

  @doc false
  @spec changeset(t(), map()) :: Ecto.Changeset.t(t())
  def changeset(%TwitchEvent{} = event, attrs \\ %{}) do
    event
    |> cast(attrs, [:channel, :message, :display_name, :raw_event])
    |> validate_required([:channel, :message, :display_name, :raw_event])
  end
end
