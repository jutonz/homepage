deliberate = [
  # Dialyzer thinks there are only two return types when actually there are
  # multiple.
  {"lib/client/awair/monitor.ex", :pattern_match_cov}
]

baseline = [
  food_logs: [],
  water_logs: [],
  soap: [
    {"lib/client_web/views/soap/batch_view.ex", :missing_range, 27}
  ],
  trains: [],
  repeatable_lists: [],
  api_tokens: [],
  twitch: [
    # Twitch.StreamelementsSubscription inherits the handle_cast/2 that
    # `use WebSockex` defines, which only raises. Dialyzer reports the macro's
    # file by an absolute path when the dependency was compiled elsewhere, so
    # the pattern is not anchored to the line start.
    ~r/deps\/websockex\/lib\/websockex\.ex:2:no_return Function handle_cast\/2 only terminates with explicit exception\./,
    {"lib/client_web/controllers/twitch/subscriptions/callback_controller.ex", :unmatched_return,
     26},
    {"lib/twitch/channel.ex", :unmatched_return, 34},
    {"lib/twitch/channel.ex", :unmatched_return, 48},
    {"lib/twitch/channel_subscription_supervisor.ex", :unmatched_return, 11},
    {"lib/twitch/release.ex", :unmatched_return, 4},
    {"lib/twitch/release.ex", :unmatched_return, 9}
  ],
  other: [
    {"lib/client/application.ex", :unmatched_return, 28},
    {"lib/client/ijust_event.ex", :unmatched_return, 113},
    {"lib/client/influx/awair_subscriber.ex", :unmatched_return, 16},
    {"lib/client/influx/awair_subscriber.ex", :unmatched_return, 22},
    {"lib/client/release.ex", :unmatched_return, 4},
    {"lib/client/release.ex", :unmatched_return, 9}
  ]
]

deliberate ++ Enum.flat_map(baseline, fn {_area, entries} -> entries end)
