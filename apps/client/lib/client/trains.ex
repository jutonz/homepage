defmodule Client.Trains do
  import Ecto.Query, only: [from: 2]

  alias Client.{
    Repo,
    Trains.CreateSighting,
    Trains.Engine,
    Trains.Log,
    Trains.Sighting
  }

  ##############################################################################
  # Logs
  ##############################################################################

  @spec new_log_changeset(map()) :: Ecto.Changeset.t(Log.t())
  def new_log_changeset(params \\ %{}) do
    log_changeset(%Log{}, params)
  end

  @spec log_changeset(Log.t(), map()) :: Ecto.Changeset.t(Log.t())
  def log_changeset(log, params) do
    Log.changeset(log, params)
  end

  @spec create_log(map()) :: {:ok, Log.t()} | {:error, Ecto.Changeset.t(Log.t())}
  def create_log(params) do
    %Log{} |> Log.changeset(params) |> Repo.insert()
  end

  @spec get_log(integer(), integer()) :: Log.t() | nil
  def get_log(user_id, log_id) do
    query =
      from(
        log in Log,
        where: log.user_id == ^user_id,
        where: log.id == ^log_id
      )

    Repo.one(query)
  end

  @spec list_logs(integer()) :: [Log.t()]
  def list_logs(user_id) do
    query = from(log in Log, where: log.user_id == ^user_id)
    Repo.all(query)
  end

  ##############################################################################
  # Engines
  ##############################################################################

  @spec create_engine(map()) :: {:ok, Engine.t()} | {:error, Ecto.Changeset.t(Engine.t())}
  def create_engine(params) do
    %Engine{} |> Engine.changeset(params) |> Repo.insert()
  end

  @spec get_engine_by_number(integer()) :: Engine.t() | nil
  def get_engine_by_number(number) do
    Repo.get_by(Engine, number: number)
  end

  ##############################################################################
  # Sightings
  ##############################################################################

  @spec new_sighting_changeset(map()) :: Ecto.Changeset.t(Sighting.t())
  def new_sighting_changeset(params \\ %{}) do
    sighting_changeset(%Sighting{}, params)
  end

  @spec sighting_changeset(Sighting.t(), map()) :: Ecto.Changeset.t(Sighting.t())
  def sighting_changeset(sighting, params) do
    Sighting.changeset(sighting, params)
  end

  @spec create_sighting(map()) :: {:ok, Sighting.t()} | {:error, Ecto.Changeset.t()}
  defdelegate create_sighting(params), to: CreateSighting

  @spec list_sightings(integer()) :: [Sighting.t()]
  def list_sightings(log_id) do
    query =
      from(
        s in Sighting,
        where: s.log_id == ^log_id,
        order_by: [desc: s.sighted_at],
        preload: :engines
      )

    Repo.all(query)
  end
end
