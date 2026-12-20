--!strict
-- Contains no networking or character mutations.
local DiveMath = {}

function DiveMath.meter(elapsed: number, period: number): number
    local cycle = (math.max(0, elapsed) / period) % 1
    return 1 - math.abs(2 * cycle - 1)
end

function DiveMath.quality(meter: number, center: number, perfectWidth: number): number
    local error = math.abs(math.clamp(meter, 0, 1) - center)
    if error <= perfectWidth then
        return 1
    end
    local maxError = math.max(center, 1 - center)
    return math.clamp(1 - (error - perfectWidth) / (maxError - perfectWidth), 0, 1)
end

function DiveMath.speed(quality: number, minimum: number, maximum: number): number
    return minimum + (maximum - minimum) * math.clamp(quality, 0, 1)
end

function DiveMath.glideSpeed(initial: number, final: number, alpha: number): number
    local t = math.clamp(alpha, 0, 1)
    return final + (initial - final) * (1 - t)^2
end

function DiveMath.rating(quality: number): string
    if quality >= 0.999 then return "PERFECT" end
    if quality >= 0.75 then return "GREAT" end
    if quality >= 0.45 then return "GOOD" end
    return "KEEP TRYING"
end

return table.freeze(DiveMath)
