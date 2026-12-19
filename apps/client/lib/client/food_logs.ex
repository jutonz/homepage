defmodule Client.FoodLogs do
  @moduledoc """
  Food logs and the entries kept in them.

  Every read and write takes a `Client.Scope`. A log belongs to its owner, and
  an entry belongs to whoever owns the log it hangs off — the user id an entry
  carries is provenance, a record of who logged the food, and is never
  consulted for access.

  Reads come in two shapes. `get/2` and `get_entry/2` answer `nil` for a record
  that is missing or someone else's, which is what a LiveView mount wants: a
  raise there kills the socket and the client reconnects into it. The bang
  variants raise `Ecto.NoResultsError`, which a controller turns into a 404.
  """

  alias Client.FoodLogs.Entry
  alias Client.FoodLogs.FoodLog
  alias Client.FoodLogs.Query
  alias Client.Repo
  alias Client.Scope

  @typep log_result :: {:ok, FoodLog.t()} | {:error, Ecto.Changeset.t(FoodLog.t())}
  @typep entry_result :: {:ok, Entry.t()} | {:error, Ecto.Changeset.t(Entry.t())}
  @typep timestamp :: DateTime.t() | NaiveDateTime.t()

  @spec changeset(FoodLog.t(), map()) :: Ecto.Changeset.t(FoodLog.t())
  def changeset(log, params \\ %{}),
    do: FoodLog.changeset(log, params)

  @spec entry_changeset(Entry.t(), map()) :: Ecto.Changeset.t(Entry.t())
  def entry_changeset(entry, params \\ %{}),
    do: Entry.changeset(entry, params)

  @spec new_changeset() :: Ecto.Changeset.t(FoodLog.t())
  def new_changeset,
    do: FoodLog.changeset(%FoodLog{})

  @spec create(Scope.t(), map()) :: log_result()
  def create(%Scope{} = scope, params) do
    %FoodLog{owner_id: scope.user.id}
    |> FoodLog.changeset(params)
    |> Repo.insert()
  end

  @spec list(Scope.t()) :: [FoodLog.t()]
  def list(%Scope{} = scope),
    do: FoodLog |> Query.owned_by(scope) |> Repo.all()

  @spec get(Scope.t(), Ecto.UUID.t()) :: FoodLog.t() | nil
  def get(%Scope{} = scope, id),
    do: FoodLog |> Query.owned_by(scope) |> Repo.get(id)

  @spec get!(Scope.t(), Ecto.UUID.t()) :: FoodLog.t()
  def get!(%Scope{} = scope, id),
    do: FoodLog |> Query.owned_by(scope) |> Repo.get!(id)

  @spec update(Scope.t(), Ecto.UUID.t(), map()) :: log_result()
  def update(%Scope{} = scope, id, params) do
    scope
    |> get!(id)
    |> FoodLog.changeset(params)
    |> Repo.update()
  end

  @spec delete(Scope.t(), Ecto.UUID.t()) :: log_result()
  def delete(%Scope{} = scope, id),
    do: scope |> get!(id) |> Repo.delete()

  @spec create_entry(Scope.t(), Ecto.UUID.t(), map()) :: entry_result()
  def create_entry(%Scope{} = scope, log_id, params) do
    log = get!(scope, log_id)

    %Entry{food_log_id: log.id, user_id: scope.user.id}
    |> Entry.changeset(params)
    |> Repo.insert()
  end

  @spec get_entry(Scope.t(), Ecto.UUID.t()) :: Entry.t() | nil
  def get_entry(%Scope{} = scope, id),
    do: Entry |> Entry.Query.owned_by(scope) |> Repo.get(id)

  @spec get_entry!(Scope.t(), Ecto.UUID.t()) :: Entry.t()
  def get_entry!(%Scope{} = scope, id),
    do: Entry |> Entry.Query.owned_by(scope) |> Repo.get!(id)

  @spec get_entries(Scope.t(), [Ecto.UUID.t()]) :: [Entry.t()]
  def get_entries(%Scope{} = scope, ids) do
    Entry
    |> Entry.Query.owned_by(scope)
    |> Entry.Query.by_ids(ids)
    |> Repo.all()
  end

  @spec list_entries_occurred_between(Scope.t(), Ecto.UUID.t(), timestamp(), timestamp()) ::
          [Entry.t()]
  def list_entries_occurred_between(%Scope{} = scope, log_id, start_time, end_time) do
    Entry
    |> Entry.Query.owned_by(scope)
    |> Entry.Query.in_log(log_id)
    |> Entry.Query.occurred_between(start_time, end_time)
    |> Repo.all()
  end

  @spec update_entry(Scope.t(), Ecto.UUID.t(), map()) :: entry_result()
  def update_entry(%Scope{} = scope, id, params) do
    scope
    |> get_entry!(id)
    |> Entry.changeset(params)
    |> Repo.update()
  end

  @spec delete_entry(Scope.t(), Ecto.UUID.t()) :: entry_result()
  def delete_entry(%Scope{} = scope, id),
    do: scope |> get_entry!(id) |> Repo.delete()
end
