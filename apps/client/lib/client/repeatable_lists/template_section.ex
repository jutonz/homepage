defmodule Client.RepeatableLists.TemplateSection do
  use Ecto.Schema
  import Ecto.Changeset

  alias Client.RepeatableLists.{
    Template,
    TemplateItem
  }

  @type t :: %__MODULE__{
          id: binary() | nil,
          name: String.t() | nil,
          position: integer() | nil,
          template_id: binary() | nil,
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  @primary_key {:id, :binary_id, autogenerate: true}

  schema "repeatable_list_template_sections" do
    field(:name, :string)
    field(:position, :integer)
    timestamps()

    belongs_to(:template, Template, type: :binary_id)
    has_many(:items, TemplateItem, foreign_key: :section_id)
  end

  @optional_fields ~w[]a
  @required_fields ~w[name template_id]a

  @spec changeset(t(), map()) :: Ecto.Changeset.t(t())
  def changeset(section, attrs) do
    section
    |> cast(attrs, @optional_fields ++ @required_fields)
    |> validate_required(@required_fields)
  end
end
