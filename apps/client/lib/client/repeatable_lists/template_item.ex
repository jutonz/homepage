defmodule Client.RepeatableLists.TemplateItem do
  use Ecto.Schema
  import Ecto.Changeset

  alias Client.RepeatableLists.{
    Template,
    TemplateSection
  }

  @type t :: %__MODULE__{
          id: binary() | nil,
          name: String.t() | nil,
          position: integer() | nil,
          template_id: binary() | nil,
          section_id: binary() | nil,
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  @primary_key {:id, :binary_id, autogenerate: true}

  schema "repeatable_list_template_items" do
    field(:name, :string)
    field(:position, :integer)
    timestamps()

    belongs_to(:template, Template, type: :binary_id)
    belongs_to(:section, TemplateSection, type: :binary_id, source: :section_id)
  end

  @optional_fields ~w[section_id]a
  @required_fields ~w[name template_id]a

  @spec changeset(t(), map()) :: Ecto.Changeset.t(t())
  def changeset(item, attrs) do
    item
    |> cast(attrs, @optional_fields ++ @required_fields)
    |> validate_required(@required_fields)
  end
end
