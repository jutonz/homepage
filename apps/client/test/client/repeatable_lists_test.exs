defmodule Client.RepeatableListsTest do
  use Client.DataCase, async: true
  alias Client.RepeatableLists

  describe ".create_list_from_template/1" do
    test "copies the template name and desc" do
      user = insert(:user)

      template =
        insert(
          :repeatable_list_template,
          owner: user,
          name: "name!",
          description: "description!"
        )

      {:ok, list} = RepeatableLists.create_list_from_template(template)

      assert list
      assert list.name == template.name
      assert list.description == template.description
    end

    test "allows overriding template name and desc" do
      user = insert(:user)

      template =
        insert(
          :repeatable_list_template,
          owner: user,
          name: "old name",
          description: "old desc"
        )

      params = %{"name" => "new name", "description" => "new desc"}
      {:ok, list} = RepeatableLists.create_list_from_template(template, params)

      assert list
      assert list.name == params["name"]
      assert list.description == params["description"]
    end

    test "copies items" do
      user = insert(:user)
      template = insert(:repeatable_list_template, owner: user)

      template_item1 =
        insert(
          :repeatable_list_template_item,
          template: template,
          name: "item 1 name!"
        )

      template_item2 =
        insert(
          :repeatable_list_template_item,
          template: template,
          name: "item 2 name!"
        )

      {:ok, list} = RepeatableLists.create_list_from_template(template)
      list = RepeatableLists.get_list(user.id, list.id)

      assert [item1, item2] = list.items
      assert item1.name == template_item1.name
      assert item2.name == template_item2.name
    end

    test "copies sections" do
      user = insert(:user)
      template = insert(:repeatable_list_template, owner: user)

      template_section1 =
        insert(
          :repeatable_list_template_section,
          template: template,
          name: "section 1 name!"
        )

      template_section2 =
        insert(
          :repeatable_list_template_section,
          template: template,
          name: "section 2 name!"
        )

      {:ok, list} = RepeatableLists.create_list_from_template(template)
      list = RepeatableLists.get_list(user.id, list.id)

      assert [section1, section2] = list.sections
      assert section1.name == template_section1.name
      assert section2.name == template_section2.name
    end

    test "copies items in sections" do
      user = insert(:user)
      template = insert(:repeatable_list_template, owner: user)

      template_section =
        insert(
          :repeatable_list_template_section,
          template: template,
          name: "section name!"
        )

      template_item =
        insert(
          :repeatable_list_template_item,
          template: template,
          section: template_section,
          name: "item in section!"
        )

      {:ok, list} = RepeatableLists.create_list_from_template(template)
      list = RepeatableLists.get_list(user.id, list.id)

      assert [section] = list.sections
      assert section.name == template_section.name
      assert [item] = section.items
      assert item.name == template_item.name
    end

    test "gives a second clone one copy of each item in its own sections" do
      user = insert(:user)
      template = insert(:repeatable_list_template, owner: user)
      template_section = insert(:repeatable_list_template_section, template: template)
      insert(:repeatable_list_template_item, template: template, name: "loose")

      insert(:repeatable_list_template_item,
        template: template,
        section: template_section,
        name: "in section"
      )

      {:ok, first} = RepeatableLists.create_list_from_template(template)
      {:ok, second} = RepeatableLists.create_list_from_template(template)

      first = RepeatableLists.get_list(user.id, first.id)
      second = RepeatableLists.get_list(user.id, second.id)

      assert Enum.map(second.items, & &1.name) == ["loose"]
      assert [section] = second.sections
      assert section.list_id == second.id
      assert Enum.map(section.items, & &1.name) == ["in section"]
      assert [first_section] = first.sections
      assert Enum.map(first_section.items, & &1.name) == ["in section"]
    end

    test "creates an empty list from an empty template" do
      template = insert(:repeatable_list_template, owner: insert(:user))

      {:ok, list} = RepeatableLists.create_list_from_template(template)
      list = Repo.preload(list, [:items, :sections])

      assert list.items == []
      assert list.sections == []
    end
  end

  describe "positions" do
    test "appends new rows after the existing ones" do
      user = insert(:user)
      template = insert(:repeatable_list_template, owner: user)
      {:ok, _} = RepeatableLists.create_template_item(template.id, %{"name" => "a"})
      {:ok, last} = RepeatableLists.create_template_item(template.id, %{"name" => "b"})
      {:ok, _} = RepeatableLists.create_template_section(template.id, %{"name" => "s1"})
      {:ok, section} = RepeatableLists.create_template_section(template.id, %{"name" => "s2"})

      template = RepeatableLists.get_template(user.id, template.id)

      assert Enum.map(template.items, & &1.name) == ["a", "b"]
      assert Enum.map(template.sections, & &1.name) == ["s1", "s2"]
      assert last.position > hd(template.items).position
      assert section.position > hd(template.sections).position
    end

    test "appends a list item after the remaining items when one is deleted" do
      user = insert(:user)
      template = insert(:repeatable_list_template, owner: user)
      list = insert(:repeatable_list, template: template)
      {:ok, first} = RepeatableLists.create_item(list.id, %{"name" => "a"})
      {:ok, second} = RepeatableLists.create_item(list.id, %{"name" => "b"})
      Repo.delete!(first)
      {:ok, third} = RepeatableLists.create_item(list.id, %{"name" => "c"})

      assert third.position > second.position
    end

    test "ignores a position sent in params" do
      template = insert(:repeatable_list_template, owner: insert(:user))

      {:ok, item} =
        RepeatableLists.create_template_item(template.id, %{"name" => "a", "position" => "99"})

      assert item.position == 1
    end

    test "sorts rows with equal positions by id" do
      user = insert(:user)
      template = insert(:repeatable_list_template, owner: user)
      insert_list(3, :repeatable_list_template_item, template: template, position: 5)

      ids = RepeatableLists.get_template(user.id, template.id).items |> Enum.map(& &1.id)

      assert ids == Enum.sort(ids)
    end

    test "keeps a moved item's position" do
      template = insert(:repeatable_list_template, owner: insert(:user))
      section = insert(:repeatable_list_template_section, template: template)
      item = insert(:repeatable_list_template_item, template: template, position: 7)

      {:ok, moved} =
        RepeatableLists.update_template_item(item, %{
          "section_id" => section.id,
          "position" => "1"
        })

      assert moved.position == 7
    end
  end

  describe "clone order" do
    test "follows template positions, not insertion order" do
      user = insert(:user)
      template = insert(:repeatable_list_template, owner: user)
      section = insert(:repeatable_list_template_section, template: template, position: 1)

      for {name, position} <- [{"third", 3}, {"first", 1}, {"second", 2}] do
        insert(:repeatable_list_template_item,
          template: template,
          section: section,
          name: name,
          position: position
        )
      end

      insert(:repeatable_list_template_item, template: template, name: "loose b", position: 2)
      insert(:repeatable_list_template_item, template: template, name: "loose a", position: 1)

      {:ok, list} = RepeatableLists.create_list_from_template(template)
      list = RepeatableLists.get_list(user.id, list.id)

      assert Enum.map(list.items, & &1.name) == ["loose a", "loose b"]
      assert [copied] = list.sections
      assert Enum.map(copied.items, & &1.name) == ["first", "second", "third"]
    end
  end
end
