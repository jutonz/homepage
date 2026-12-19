defmodule Client.RepeatableLists.CreateListFromTemplate do
  import Ecto.Query, only: [from: 2]
  alias Client.RepeatableLists
  alias Client.Repo

  alias Client.RepeatableLists.{
    List,
    Template,
    TemplateItem,
    TemplateSection
  }

  @spec perform(Template.t(), map()) :: {:ok, List.t()} | {:error, term()}
  def perform(template, list_params) do
    list_params =
      Map.merge(list_params, %{
        "template_id" => template.id,
        "name" => list_params["name"] || template.name,
        "description" => list_params["description"] || template.description
      })

    Repo.transaction(fn ->
      {:ok, list} =
        %List{}
        |> RepeatableLists.list_changeset(list_params)
        |> Repo.insert()

      section_ids = copy_sections(template, list)
      copy_items(template, list, section_ids)

      list
    end)
  end

  defp copy_sections(template, list) do
    from(ts in TemplateSection, where: ts.template_id == ^template.id)
    |> Repo.all()
    |> Map.new(fn template_section ->
      {:ok, section} =
        %{
          name: template_section.name,
          list_id: list.id,
          template_section_id: template_section.id
        }
        |> RepeatableLists.new_section_changeset()
        |> Ecto.Changeset.put_change(:position, template_section.position)
        |> Repo.insert()

      {template_section.id, section.id}
    end)
  end

  defp copy_items(template, list, section_ids) do
    from(ti in TemplateItem, where: ti.template_id == ^template.id)
    |> Repo.all()
    |> Enum.each(fn template_item ->
      {:ok, _item} =
        %{
          name: template_item.name,
          list_id: list.id,
          section_id: Map.get(section_ids, template_item.section_id)
        }
        |> RepeatableLists.new_item_changeset()
        |> Ecto.Changeset.put_change(:position, template_item.position)
        |> Repo.insert()
    end)
  end
end
