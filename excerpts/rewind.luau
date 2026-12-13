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
