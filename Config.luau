--!strict
-- Tune all timing, scoring and movement parameters here.
return table.freeze({
    MeterPeriod = 1.65,
    ChargeTimeout = 8,
    Cooldown = 1.4,
    IdealCenter = 0.78,
    PerfectWidth = 0.095,
    MinLaunchSpeed = 40,
    MaxLaunchSpeed = 96,
    LaunchUpSpeed = 15,
    SwimDuration = 2.6,
    SwimEndSpeed = 14,
    SwimSpeedFraction = 0.82,
    DiveDepth = 5,
    MaxRunDuration = 6,
    MaxDistance = 300,
    WaterSurface = 0,
    LaneWidth = 48,
    StartPosition = Vector3.new(0, 7, 0),
    LaunchDirection = Vector3.new(0, 0, -1),
})
