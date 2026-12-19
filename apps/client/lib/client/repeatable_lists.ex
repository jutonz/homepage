defmodule Client.RepeatableLists do
  import Ecto.Query, only: [from: 2]
  alias Client.Repo

  alias Client.RepeatableLists.{
    Item,
    List,
    Section,
    Template,
    TemplateItem,
    TemplateSection
  }

  ##############################################################################
  # Index
  ##############################################################################

  @spec list_templates(integer()) :: [Template.t()]
  def list_templates(user_id) do
    query = from(t in Template, where: t.owner_id == ^user_id)
    Repo.all(query)
  end

  ##############################################################################
  # Changesets
  ##############################################################################

  @spec new_template_changeset(map()) :: Ecto.Changeset.t(Template.t())
  def new_template_changeset(attrs \\ %{}),
    do: Template.changeset(%Template{}, attrs)

  @spec template_changeset(Template.t(), map()) :: Ecto.Changeset.t(Template.t())
  def template_changeset(template, attrs \\ %{}),
    do: Template.changeset(template, attrs)

  @spec list_changeset(List.t(), map()) :: Ecto.Changeset.t(List.t())
  def list_changeset(list, attrs \\ %{}),
    do: List.changeset(list, attrs)

  @spec new_item_changeset(map()) :: Ecto.Changeset.t(Item.t())
  def new_item_changeset(attrs \\ %{}),
    do: Item.changeset(%Item{}, attrs)

  @spec item_changeset(Item.t(), map()) :: Ecto.Changeset.t(Item.t())
  def item_changeset(item, attrs \\ %{}),
    do: Item.changeset(item, attrs)

  @spec new_section_changeset(map()) :: Ecto.Changeset.t(Section.t())
  def new_section_changeset(attrs \\ %{}),
    do: Section.changeset(%Section{}, attrs)

  @spec new_template_item_changeset(map()) :: Ecto.Changeset.t(TemplateItem.t())
  def new_template_item_changeset(attrs \\ %{}),
    do: TemplateItem.changeset(%TemplateItem{}, attrs)

  @spec template_item_changeset(TemplateItem.t(), map()) :: Ecto.Changeset.t(TemplateItem.t())
  def template_item_changeset(item, attrs \\ %{}),
    do: TemplateItem.changeset(item, attrs)

  @spec new_template_section_changeset(map()) :: Ecto.Changeset.t(TemplateSection.t())
  def new_template_section_changeset(attrs \\ %{}),
    do: TemplateSection.changeset(%TemplateSection{}, attrs)

  @spec template_section_changeset(TemplateSection.t(), map()) ::
          Ecto.Changeset.t(TemplateSection.t())
  def template_section_changeset(section, attrs \\ %{}),
    do: TemplateSection.changeset(section, attrs)

  ##############################################################################
  # Create
  ##############################################################################

  @spec create_template(integer(), map()) ::
          {:ok, Template.t()} | {:error, Ecto.Changeset.t(Template.t())}
  def create_template(user_id, attrs) do
    attrs
    |> Map.put("owner_id", user_id)
    |> new_template_changeset()
    |> Repo.insert()
  end

  @spec create_template_item(binary(), map()) ::
          {:ok, TemplateItem.t()} | {:error, Ecto.Changeset.t(TemplateItem.t())}
  def create_template_item(template_id, attrs) do
    attrs
    |> Map.put("template_id", template_id)
    |> new_template_item_changeset()
    |> put_next_position(TemplateItem, :template_id, template_id)
    |> Repo.insert()
  end

  @spec create_template_section(binary(), map()) ::
          {:ok, TemplateSection.t()} | {:error, Ecto.Changeset.t(TemplateSection.t())}
  def create_template_section(template_id, attrs) do
    attrs = Map.put(attrs, "template_id", template_id)

    %TemplateSection{}
    |> template_section_changeset(attrs)
    |> put_next_position(TemplateSection, :template_id, template_id)
    |> Repo.insert()
  end

  @spec create_item(binary(), map()) :: {:ok, Item.t()} | {:error, Ecto.Changeset.t(Item.t())}
  def create_item(list_id, attrs) do
    attrs
    |> Map.put("list_id", list_id)
    |> new_item_changeset()
    |> put_next_position(Item, :list_id, list_id)
    |> Repo.insert()
  end

  defp put_next_position(changeset, schema, scope_field, scope_id) do
    highest =
      Repo.one(
        from(r in schema,
          where: field(r, ^scope_field) == ^scope_id,
          select: max(r.position)
        )
      )

    Ecto.Changeset.put_change(changeset, :position, (highest || 0) + 1)
  end

  @spec create_list_from_template(Template.t(), map()) :: {:ok, List.t()} | {:error, term()}
  defdelegate create_list_from_template(template, params \\ %{}),
    to: Client.RepeatableLists.CreateListFromTemplate,
    as: :perform

  ##############################################################################
  # Get
  ##############################################################################

  @spec get_template(integer(), binary()) :: Template.t() | nil
  def get_template(user_id, id) do
    from(t in Template,
      where: t.owner_id == ^user_id,
      where: t.id == ^id
    )
    |> Repo.one()
    |> preload_template()
  end

  defp preload_template(nil), do: nil

  defp preload_template(template) do
    %Template{} =
      Repo.preload(
        template,
        lists: [],
        items:
          from(i in TemplateItem,
            where: is_nil(i.section_id),
            order_by: [i.position, i.id]
          ),
        sections: {
          from(s in TemplateSection, order_by: [s.position, s.id]),
          items: from(i in TemplateItem, order_by: [i.position, i.id])
        }
      )
  end

  @spec get_list(integer(), binary()) :: List.t() | nil
  def get_list(user_id, id) do
    from(l in List,
      join: t in Template,
      on: l.template_id == t.id,
      where: t.owner_id == ^user_id,
      where: l.id == ^id
    )
    |> Repo.one()
    |> preload_list()
  end

  defp preload_list(nil), do: nil

  defp preload_list(list) do
    %List{} =
      Repo.preload(
        list,
        items:
          from(i in Item,
            where: is_nil(i.section_id),
            order_by: [i.position, i.id]
          ),
        sections: {
          from(s in Section, order_by: [s.position, s.id]),
          items: from(i in Item, order_by: [i.position, i.id])
        },
        template: from(t in Template, order_by: t.inserted_at)
      )
  end

  ##############################################################################
  # Update
  ##############################################################################

  @spec update_template_item(TemplateItem.t(), map()) ::
          {:ok, TemplateItem.t()} | {:error, Ecto.Changeset.t(TemplateItem.t())}
  def update_template_item(item, attrs) do
    # TODO: prevent changing template_id?
    item
    |> template_item_changeset(attrs)
    |> Repo.update()
  end

  @spec update_item(Item.t(), map()) :: {:ok, Item.t()} | {:error, Ecto.Changeset.t(Item.t())}
  def update_item(item, attrs) do
    # TODO: prevent changing template_id?
    item
    |> item_changeset(attrs)
    |> Repo.update()
  end

  ##############################################################################
  # Delete
  ##############################################################################

  @spec delete_template(Template.t()) ::
          {:ok, Template.t()} | {:error, Ecto.Changeset.t(Template.t())}
  def delete_template(template = %Template{}),
    do: Repo.delete(template)
end
