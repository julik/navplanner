A rudimentary planner for NVU-equipped acft.

Uses the built-in X-Plane nav data. Airports are not included in the bundled data set, point
`X_PLANE_INSTALL_PATH` at an X-Plane installation to have them available.

    bundle install
    bundle exec rake              # run the tests
    bundle exec puma              # start the web UI on port 9292
    bin/fpl RD PELOR KELEK ADEXU  # print a plan in the terminal
