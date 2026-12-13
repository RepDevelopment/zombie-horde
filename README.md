# zombie-horde

<img src="media/clip.webp" width="100%">

this is the zombie system of a survival game i work on. the server runs hundreds of zombies at the same time without Humanoids, only tables and math, and the clients draw them from a pool of models.

each zombie goes on the network as 11 bytes. position is relative to the player so it fits in 16 bits with 1/32 stud precision, and the rotation is 1 byte. every player only gets the zombies near him, the far ones update less.

for hits the server saves the last 32 positions of each zombie and goes back to the moment u shot, so if u saw the hit it counts even with lag.

### snapshot encoding

```lua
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
```

### rewind for hits

```lua
local RING = 32

function History.at(z: Zombie, t: number): CFrame
	local n = z.histN
	if n <= 0 then
		return z.cf
	end
	local ts, cfs = z.histT, z.histCf
	local base = if n < RING then 0 else z.histI - 1
	local i0 = (base % RING) + 1
	if t <= ts[i0] then
		return cfs[i0]
	end
	local iN = ((base + n - 1) % RING) + 1
	if t >= ts[iN] then
		return cfs[iN]
	end
	local prev = i0
	for k = 2, n do
		local idx = ((base + k - 1) % RING) + 1
		local t1 = ts[idx]
		if t <= t1 then
			local prevT = ts[prev]
			local span = t1 - prevT
			return if span <= 1e-4 then cfs[idx] else cfs[prev]:Lerp(cfs[idx], (t - prevT) / span)
		end
		prev = idx
	end
	return cfs[iN]
end
```

the full source is private, here are only some parts so u can see how i write it. all rights reserved.
