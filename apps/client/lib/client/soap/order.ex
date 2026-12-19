defmodule Client.Soap.Order do
  use Ecto.Schema
  import Ecto.Changeset

  @type t :: %__MODULE__{
          id: integer() | nil,
          user_id: integer() | nil,
          name: String.t() | nil,
          shipping_cost: Money.t() | nil,
          tax: Money.t() | nil,
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  schema "soap_orders" do
    belongs_to(:user, Client.User)
    has_many(:ingredients, Client.Soap.Ingredient)
    field(:name, :string)
    field(:shipping_cost, Money.Ecto.Amount.Type)
    field(:tax, Money.Ecto.Amount.Type)
    timestamps()
  end

  @spec changeset(t(), map()) :: Ecto.Changeset.t(t())
  def changeset(order, attrs \\ %{}) do
    order
    |> cast(attrs, ~w[name shipping_cost tax user_id]a)
    |> validate_required(~w[name shipping_cost tax user_id]a)
  end

  @spec total_overhead(t()) :: Money.t()
  def total_overhead(order),
    do: Money.add(order.tax, order.shipping_cost)
end
