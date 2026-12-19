deliberate = [
  # Dialyzer thinks there are only two return types when actually there are
  # multiple.
  {"lib/client/awair/monitor.ex", :pattern_match_cov}
]

baseline = [
  food_logs: [],
  water_logs: [],
  soap: [],
  trains: [],
  repeatable_lists: [],
  api_tokens: [],
  twitch: [],
  other: []
]

deliberate ++ Enum.flat_map(baseline, fn {_area, entries} -> entries end)
