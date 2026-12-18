defmodule Client.Repo.Migrations.AddPositionToRepeatableListRows do
  use Ecto.Migration

  @scopes [
    {"repeatable_list_template_items", "template_id"},
    {"repeatable_list_template_sections", "template_id"},
    {"repeatable_list_items", "list_id"},
    {"repeatable_list_sections", "list_id"}
  ]

  def up do
    for {table, scope} <- @scopes do
      alter table(table) do
        add(:position, :integer)
      end

      execute("""
      UPDATE #{table} AS target
      SET position = ranked.position
      FROM (
        SELECT id,
          row_number() OVER (PARTITION BY #{scope} ORDER BY inserted_at, id) AS position
        FROM #{table}
      ) AS ranked
      WHERE target.id = ranked.id
      """)

      alter table(table) do
        modify(:position, :integer, null: false)
      end
    end
  end

  def down do
    for {table, _scope} <- @scopes do
      alter table(table) do
        remove(:position)
      end
    end
  end
end
