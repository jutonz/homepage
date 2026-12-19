defmodule Client.WaterLogs.DispensedAmount do
  @type t :: %__MODULE__{
          date: Date.t() | nil,
          amount: non_neg_integer() | nil,
          percentage: number() | nil
        }

  defstruct date: nil,
            amount: nil,
            percentage: nil

  alias Client.Scope

  @spec by_day(Scope.t(), String.t(), DateTime.t(), DateTime.t()) :: list(__MODULE__.t())
  @by_day_fragment """
  SELECT
    series.date::date,
    COALESCE(SUM(entry.ml), 0) AS amount
  FROM
    GENERATE_SERIES(($2)::date, ($3)::date, '1 day'::interval) AS series(date)
  LEFT JOIN
    water_log_entries entry
  ON
    ((entry.inserted_at AT TIME ZONE 'Z') AT TIME ZONE $1)::date = (series.date)::date
    AND
    entry.water_log_id = $4
    AND
    EXISTS (
      SELECT 1 FROM water_logs log
      WHERE log.id = entry.water_log_id AND log.user_id = $5
    )
  GROUP BY
    series.date
  ORDER BY
    series.date
  """
  def by_day(%Scope{} = scope, log_id, start_at, end_at) do
    zone = start_at.time_zone
    start_at = DateTime.to_date(start_at)
    end_at = DateTime.to_date(end_at)
    {:ok, uuid} = Ecto.UUID.dump(log_id)

    response =
      Client.Repo.query!(
        @by_day_fragment,
        [zone, start_at, end_at, uuid, scope.user.id]
      )

    response.rows
    |> Enum.map(fn [date, amount] -> %__MODULE__{date: date, amount: amount} end)
    |> with_percentages()
  end

  @spec with_percentages([t()]) :: [t()]
  def with_percentages(amounts) do
    max_amount = amounts |> Enum.map(& &1.amount) |> Enum.max()

    Enum.map(amounts, fn
      %__MODULE__{amount: amount} = dispensed when amount == 0 ->
        %{dispensed | percentage: 0}

      dispensed ->
        %{dispensed | percentage: dispensed.amount / max_amount * 100}
    end)
  end
end
