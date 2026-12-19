defmodule Twitch.TwitchEvent do
  use Ecto.Schema
  alias Twitch.TwitchEvent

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

  @spec changeset(t(), map()) :: Ecto.Changeset.t()
  def changeset(%TwitchEvent{} = event, attrs \\ %{}) do
    event
    |> Ecto.Changeset.cast(attrs, ~w(channel message display_name raw_event)a)
    |> Ecto.Changeset.validate_required(~w(channel message display_name raw_event)a)
  end
end
