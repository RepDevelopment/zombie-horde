local ENTRY = 11
local HEADER = 22
local SCALE = 32
local MAX = 32767

local function rel(v: number): number
	return math.clamp(math.round(v * SCALE), -MAX, MAX)
end

function Codec.encode(entries: { Entry }, time: number, origin: Vector3): buffer
	local n = #entries
	local buf = buffer.create(HEADER + n * ENTRY)
	buffer.writeu16(buf, 0, n)
	buffer.writef64(buf, 2, time)
	buffer.writef32(buf, 10, origin.X)
	buffer.writef32(buf, 14, origin.Y)
	buffer.writef32(buf, 18, origin.Z)
	local offset = HEADER
	for i = 1, n do
		local e = entries[i]
		buffer.writeu16(buf, offset, e.id)
		buffer.writei16(buf, offset + 2, rel(e.x - origin.X))
		buffer.writei16(buf, offset + 4, rel(e.y - origin.Y))
		buffer.writei16(buf, offset + 6, rel(e.z - origin.Z))
		buffer.writeu8(buf, offset + 8, math.clamp(math.floor(e.yaw), 0, 255))
		buffer.writeu8(buf, offset + 9, math.clamp(math.floor(e.state), 0, 255))
		buffer.writeu8(buf, offset + 10, math.clamp(math.floor(e.kind), 0, 255))
		offset += ENTRY
	end
	return buf
end
