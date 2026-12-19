defmodule Client.Soap do
  import Ecto.Query, only: [from: 2]
  alias Client.Repo

  alias Client.Soap.{
    BatchIngredient,
    Ingredient,
    IngredientCreator,
    Order,
    Batch
  }

  ##############################################################################
  # Index
  ##############################################################################

  @spec list_batches(integer()) :: [Batch.t()]
  def list_batches(user_id) do
    query = from(r in Batch, where: r.user_id == ^user_id)
    Repo.all(query)
  end

  @spec list_orders(integer()) :: [Order.t()]
  def list_orders(user_id) do
    query = from(r in Order, where: r.user_id == ^user_id)
    Repo.all(query)
  end

  @spec list_ingredients(integer()) :: [Ingredient.t()]
  def list_ingredients(user_id) do
    query =
      from(
        i in Ingredient,
        join: o in Order,
        on: i.order_id == o.id,
        where: o.user_id == ^user_id,
        order_by: [asc: i.id]
      )

    Repo.all(query)
  end

  ##############################################################################
  # Changesets
  ##############################################################################

  @spec new_batch_changeset() :: Ecto.Changeset.t(Batch.t())
  @spec new_batch_changeset(map()) :: Ecto.Changeset.t(Batch.t())
  def new_batch_changeset(attrs \\ %{}),
    do: Batch.changeset(%Batch{}, attrs)

  @spec batch_changeset(Batch.t()) :: Ecto.Changeset.t(Batch.t())
  @spec batch_changeset(Batch.t(), map()) :: Ecto.Changeset.t(Batch.t())
  def batch_changeset(batch, attrs \\ %{}),
    do: Batch.changeset(batch, attrs)

  @spec new_order_changeset() :: Ecto.Changeset.t(Order.t())
  @spec new_order_changeset(map()) :: Ecto.Changeset.t(Order.t())
  def new_order_changeset(attrs \\ %{}),
    do: Order.changeset(%Order{}, attrs)

  @spec order_changeset(Order.t()) :: Ecto.Changeset.t(Order.t())
  @spec order_changeset(Order.t(), map()) :: Ecto.Changeset.t(Order.t())
  def order_changeset(order, attrs \\ %{}),
    do: Order.changeset(order, attrs)

  @spec new_ingredient_changeset() :: Ecto.Changeset.t(Ingredient.t())
  @spec new_ingredient_changeset(map()) :: Ecto.Changeset.t(Ingredient.t())
  def new_ingredient_changeset(attrs \\ %{}),
    do: Ingredient.changeset(%Ingredient{}, attrs)

  @spec ingredient_changeset(Ingredient.t()) :: Ecto.Changeset.t(Ingredient.t())
  @spec ingredient_changeset(Ingredient.t(), map()) :: Ecto.Changeset.t(Ingredient.t())
  def ingredient_changeset(ingredient, attrs \\ %{}),
    do: Ingredient.changeset(ingredient, attrs)

  @spec new_batch_ingredient_changeset() :: Ecto.Changeset.t(BatchIngredient.t())
  @spec new_batch_ingredient_changeset(map()) :: Ecto.Changeset.t(BatchIngredient.t())
  def new_batch_ingredient_changeset(attrs \\ %{}),
    do: BatchIngredient.changeset(%BatchIngredient{}, attrs)

  @spec batch_ingredient_changeset(BatchIngredient.t()) :: Ecto.Changeset.t(BatchIngredient.t())
  @spec batch_ingredient_changeset(BatchIngredient.t(), map()) ::
          Ecto.Changeset.t(BatchIngredient.t())
  def batch_ingredient_changeset(batch_ingredient, attrs \\ %{}),
    do: BatchIngredient.changeset(batch_ingredient, attrs)

  ##############################################################################
  # Create
  ##############################################################################

  @spec create_batch(map()) :: {:ok, Batch.t()} | {:error, Ecto.Changeset.t(Batch.t())}
  def create_batch(attrs),
    do: attrs |> new_batch_changeset() |> Repo.insert()

  @spec create_order(map()) :: {:ok, Order.t()} | {:error, Ecto.Changeset.t(Order.t())}
  def create_order(attrs),
    do: attrs |> new_order_changeset() |> Repo.insert()

  @spec create_ingredient(map(), integer()) ::
          {:ok, {:ok, Ingredient.t()} | {:error, Ecto.Changeset.t(Ingredient.t())}}
          | {:error, String.t() | Ecto.Changeset.t()}
  def create_ingredient(attrs, user_id),
    do: IngredientCreator.create(attrs, user_id)

  @spec create_batch_ingredient(map()) ::
          {:ok, Ingredient.t()} | {:error, String.t() | Ecto.Changeset.t()}
  def create_batch_ingredient(attrs),
    do: attrs |> new_batch_ingredient_changeset() |> BatchIngredient.insert()

  ##############################################################################
  # Get
  ##############################################################################

  @spec get_batch(integer(), integer()) :: Batch.t() | nil
  def get_batch(user_id, id) do
    query =
      from(r in Batch,
        where: r.user_id == ^user_id,
        where: r.id == ^id
      )

    Repo.one(query)
  end

  @spec get_batch_with_ingredients(integer(), integer()) :: Batch.t() | nil
  def get_batch_with_ingredients(user_id, id) do
    case get_batch(user_id, id) do
      nil -> nil
      batch -> Map.put(batch, :batch_ingredients, get_batch_ingredients(id))
    end
  end

  @spec get_batch_ingredients(integer()) :: [BatchIngredient.t()]
  def get_batch_ingredients(batch_id) do
    query =
      from(
        sbi in "soap_batch_ingredients",
        where: sbi.batch_id == ^batch_id,
        join: i in Ingredient,
        on: i.id == sbi.ingredient_id,
        join: o in Order,
        on: o.id == i.order_id,
        select: %{
          id: sbi.id,
          name: i.name,
          amount_used: sbi.amount_used,
          batch_id: sbi.batch_id,
          material_cost: sbi.material_cost,
          ingredient: %{
            id: i.id,
            quantity: i.quantity,
            material_cost: i.material_cost,
            overhead_cost: i.overhead_cost,
            total_cost: i.total_cost
          }
        },
        order_by: [asc: sbi.ingredient_id]
      )

    query
    |> Repo.all()
    |> Enum.map(fn sbi ->
      material_cost = Money.new(sbi.material_cost)

      overhead_cost =
        BatchIngredient.overhead_cost(
          sbi.ingredient.overhead_cost,
          sbi.amount_used
        )

      total_cost = Money.add(material_cost, overhead_cost)

      map =
        sbi
        |> Map.put(:material_cost, material_cost)
        |> Map.put(:overhead_cost, overhead_cost)
        |> Map.put(:total_cost, total_cost)
        |> Map.put(:ingredient_id, sbi.ingredient.id)
        |> Map.delete(:ingredient)

      struct!(BatchIngredient, map)
    end)
  end

  @spec get_batch_ingredient(integer(), integer(), integer()) :: BatchIngredient.t() | nil
  def get_batch_ingredient(user_id, batch_id, batch_ingredient_id) do
    query =
      from(
        bi in BatchIngredient,
        where: bi.batch_id == ^batch_id,
        where: bi.id == ^batch_ingredient_id,
        join: b in Batch,
        on: b.id == bi.batch_id,
        where: b.user_id == ^user_id
      )

    Repo.one(query)
  end

  @spec get_order(integer(), integer()) :: Order.t() | nil
  def get_order(user_id, id) do
    query =
      from(r in Order,
        where: r.user_id == ^user_id,
        where: r.id == ^id
      )

    Repo.one(query)
  end

  @spec get_order_with_ingredients(integer(), integer()) :: Order.t() | nil
  def get_order_with_ingredients(user_id, id) do
    preload_query = from(i in Ingredient, order_by: i.id)

    query =
      from(r in Order,
        where: r.user_id == ^user_id,
        where: r.id == ^id,
        preload: [ingredients: ^preload_query]
      )

    Repo.one(query)
  end

  @spec get_order_ingredient(integer(), integer(), integer()) :: Ingredient.t() | nil
  def get_order_ingredient(user_id, order_id, ingredient_id) do
    query =
      from(
        i in Ingredient,
        join: o in Order,
        on: o.id == ^order_id,
        on: o.user_id == ^user_id,
        where: i.id == ^ingredient_id,
        where: i.order_id == o.id
      )

    Repo.one(query)
  end

  @spec get_ingredient(integer(), integer()) :: Ingredient.t() | nil
  def get_ingredient(user_id, ingredient_id) do
    query =
      from(
        i in Ingredient,
        join: o in Order,
        on: i.order_id == o.id,
        where: o.user_id == ^user_id,
        where: i.id == ^ingredient_id
      )

    Repo.one(query)
  end

  ##############################################################################
  # Update
  ##############################################################################

  @spec update_batch(Batch.t(), map()) :: {:ok, Batch.t()} | {:error, Ecto.Changeset.t(Batch.t())}
  def update_batch(batch, params),
    do: batch |> batch_changeset(params) |> Repo.update()

  @spec update_order(Order.t(), map()) :: {:ok, Order.t()} | {:error, Ecto.Changeset.t(Order.t())}
  def update_order(order, params),
    do: order |> order_changeset(params) |> Repo.update()

  @spec update_ingredient(Ingredient.t(), map()) ::
          {:ok, Ingredient.t()} | {:error, Ecto.Changeset.t(Ingredient.t())}
  def update_ingredient(ingredient, params),
    do: ingredient |> ingredient_changeset(params) |> Repo.update()

  @spec update_batch_ingredient(BatchIngredient.t(), map()) ::
          {:ok, BatchIngredient.t()} | {:error, Ecto.Changeset.t() | String.t()}
  def update_batch_ingredient(batch_ingredient, params),
    do: batch_ingredient |> batch_ingredient_changeset(params) |> BatchIngredient.update()

  ##############################################################################
  # Delete
  ##############################################################################

  @spec delete_batch(integer(), integer()) ::
          {:ok, Batch.t()} | {:error, Ecto.Changeset.t(Batch.t())}
  def delete_batch(user_id, id),
    do: user_id |> get_batch(id) |> Repo.delete()

  @spec delete_order(integer(), integer()) ::
          {:ok, Order.t()} | {:error, Ecto.Changeset.t(Order.t())}
  def delete_order(user_id, id),
    do: user_id |> get_order(id) |> Repo.delete()

  @spec delete_batch_ingredient(integer(), integer(), integer()) ::
          {:ok, BatchIngredient.t()} | {:error, Ecto.Changeset.t(BatchIngredient.t())}
  def delete_batch_ingredient(user_id, batch_id, id) do
    user_id
    |> get_batch_ingredient(batch_id, id)
    |> Repo.delete()
  end
end
