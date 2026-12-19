defmodule Client.ApiTokens.ApiToken do
  use Ecto.Schema
  alias Client.ApiTokens.ApiToken

  @type t :: %__MODULE__{
          id: binary() | nil,
          token: String.t() | nil,
          description: String.t() | nil,
          user_id: integer() | nil,
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  @primary_key {:id, :binary_id, autogenerate: true}

  schema "api_tokens" do
    field(:token, :string)
    field(:description, :string)
    field(:user_id, :integer)
    timestamps()
  end

  @spec changeset(t(), map()) :: Ecto.Changeset.t(t())
  def changeset(%ApiToken{} = token, attrs \\ %{}) do
    token
    |> Ecto.Changeset.cast(attrs, ~w[description]a)
    |> maybe_gen_token()
    |> Ecto.Changeset.validate_required(~w[token user_id]a)
    |> Ecto.Changeset.unique_constraint(:token, name: :api_tokens_user_id_token_index)
    |> Ecto.Changeset.unique_constraint(:description, name: :api_tokens_user_id_description_index)
  end

  @spec maybe_gen_token(Ecto.Changeset.t(t())) :: Ecto.Changeset.t(t())
  def maybe_gen_token(changeset) do
    case Ecto.Changeset.get_field(changeset, :token) do
      nil -> Ecto.Changeset.put_change(changeset, :token, gen_token())
      _ -> changeset
    end
  end

  @spec gen_token() :: String.t()
  def gen_token, do: Ecto.UUID.generate()
end
