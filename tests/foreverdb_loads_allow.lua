-- tests/foreverdb_loads_allow.lua -- the recorded exemptions the kit's ForeverDB load gate reads
-- (tests/_kit/test_foreverdb_loads.lua, kit revision 78, performance-§14).
--
-- One row, and it is the gate itself: LibKa0s-ForeverDB-1.0 is what every addon is told to ask, so its
-- two call sites are the loads the rule routes everything else through. In an addon this file is
-- usually absent; a row there names the file and the owner's ruling that allows it.

return {
  { path = "LibKa0s/ForeverDB.lua",
    reason = "the gate: Available() loads ForeverDB and LoadFull() loads ForeverDB_Full, the only two "
      .. "call sites; ForeverDBLoad.lua's scheduler calls these and never LoadAddOn (LibKa0s#150)" },
}
