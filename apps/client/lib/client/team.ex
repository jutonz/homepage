defmodule Client.Team do
  use Ecto.Schema
  import Ecto.Changeset
  import Ecto.Query, only: [from: 2]
  alias Client.{Team, Repo, User}

  @type t :: %__MODULE__{
          id: integer() | nil,
          name: String.t() | nil,
          users: [User.t()] | Ecto.Association.NotLoaded.t(),
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  @derive {JSON.Encoder, only: ~w[id name]a}

  schema "teams" do
    field(:name, :string)
    timestamps()

    many_to_many(
      :users,
      Client.User,
      join_through: "user_teams",
      on_replace: :delete,
      on_delete: :delete_all
    )
  end

  @spec changeset(t(), map()) :: Ecto.Changeset.t(t())
  def changeset(%Team{} = team, attrs \\ %{}) do
    team
    |> cast(attrs, ~w(name)a)
    |> validate_required(~w(name)a)
    |> unique_constraint(:name)
  end

  @spec get_team_user(integer() | String.t(), integer() | String.t()) ::
          {:ok, User.t()} | {:error, String.t()}
  def get_team_user(team_id, user_id) do
    query =
      from(
        user in User,
        left_join: team in assoc(user, :teams),
        select: user,
        where: user.id == ^user_id,
        where: team.id == ^team_id
      )

    case query |> Repo.one() do
      user = %User{} -> {:ok, user}
      _ -> {:error, "Could not find matching team"}
    end
  end

  @spec get_by_name(String.t()) :: {:ok, t()} | {:error, String.t()}
  def get_by_name(name) do
    case Team |> Repo.get_by(name: name) do
      team = %Team{} -> {:ok, team}
      _ -> {:error, "A team called #{name} does not exist."}
    end
  end
end
