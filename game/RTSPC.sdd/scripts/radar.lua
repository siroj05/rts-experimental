local parabola = piece("parabola")

function script.Activate()
    Spin(parabola, y_axis, math.rad(90), math.rad(180))
end

function script.Deactivate()
    StopSpin(parabola, y_axis, math.rad(180))
end

function script.Killed() return 1 end
