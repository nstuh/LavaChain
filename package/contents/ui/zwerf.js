// Lava lamp physics: clean 4-state lifecycle (hidden -> emerging -> floating -> sinking)
// on a 1920x1080 canvas.

function start(rustig) {
    return rustig
    ? [[1500,250,125],[1560,600,125],[960,870,125],[380,420,165],[960,450,235],[420,820,150],[1640,840,150],[960,900,120]].map(c => ({ x: c[0], y: c[1], r: c[2], w: c[2] }))
    : [[480,522,185],[1440,522,185],[660,860,125],[1260,860,125],[1260,190,125],[660,190,125],[960,522,205],[1700,190,125],[960,530,236],[400,200,118],[1500,860,118],[1400,530,170],[420,860,118]].map(c => ({ x: c[0], y: c[1], r: c[2], w: c[2] }))
}

function tussen(a, b) {
    return a + Math.random() * (b - a)
}

function pickSpacedX(p, blobs, n, selfIdx) {
    let bestX = tussen(280, 1640)
    let bestDist = -1
    for (let t = 0; t < 24; t++) {
        const cand = tussen(280, 1640)
        let minD = 1e9
        for (let j = 0; j < n; j++) {
            if (j !== selfIdx && blobs[j].state !== "hidden") {
                let d = Math.abs(cand - p[j].x)
                // Extra clearance between focus card (8) and clock (6)
                if ((selfIdx === 8 && j === 6) || (selfIdx === 6 && j === 8)) d *= 0.65
                minD = Math.min(minD, d)
            }
        }
        if (minD > bestDist) {
            bestDist = minD
            bestX = cand
        }
    }
    return bestX
}

function ketting(rustig, n, rug) {
    const blobs = []
    for (let i = 0; i < n; i++) {
        blobs.push({
            state: "hidden",
            vy: 0,
            vx: 0,
            wobbleFreq: tussen(0.22, 0.45),
            wobblePhase: Math.random() * Math.PI * 2,
            pulseFreq: tussen(0.16, 0.32),
            pulsePhase: Math.random() * Math.PI * 2,
            buoyancy: -1,
            speedMul: tussen(0.85, 1.15)
        })
    }
    return {
        blobs,
        t: 0,
        nextSpawnAt: 0.4,
        spawnGap: 4.5,
        g: null
    }
}

function schakel(p, k, dt, o) {
    const speedMulCfg = (o && typeof o.speed === "number" && o.speed > 0) ? o.speed : 1.0; const sdt = Math.min(dt, 0.05) * speedMulCfg
    k.t += sdt

    if (k.g === null) {
        k.g = p.map(() => 0)
        for (let i = 0; i < o.n; i++) {
            const r = p[i].w || p[i].r
            p[i].y = 1080 + r + 85
            p[i].r = r
        }
    }

    if (k.t >= k.nextSpawnAt) {
        for (let i = 0; i < o.n; i++) {
            if (o.wil[i] && k.blobs[i].state === "hidden") {
                const b = k.blobs[i]
                const r = p[i].w || p[i].r
                p[i].x = pickSpacedX(p, k.blobs, o.n, i)
                p[i].y = 1080 + r + 85
                p[i].r = r
                b.vy = -6
                b.vx = 0
                b.buoyancy = -1
                b.state = "emerging"
                k.g[i] = 0.01
                k.nextSpawnAt = k.t + k.spawnGap
                break
            }
        }
    }

    for (let i = 0; i < o.n; i++) {
        const b = k.blobs[i]
        const want = !!o.wil[i]
        const targetR = p[i].w || p[i].r
        const r = b.state === "hidden" ? targetR : p[i].r + (targetR - p[i].r) * Math.min(1, sdt * 1.8)
        p[i].r = r

        if (b.state === "hidden") {
            p[i].y = 1080 + r + 85
            k.g[i] = 0
            continue
        }

        if (!want && (b.state === "emerging" || b.state === "floating")) {
            b.state = "sinking"
            b.buoyancy = 1
        } else if (want && b.state === "sinking") {
            b.state = "emerging"
            b.buoyancy = -1
        }

        k.g[i] = Math.min(1, k.g[i] + sdt * 0.45)

        if (b.state === "emerging") {
            const targetVy = (p[i].y > 960 ? -48 : -16) * b.speedMul
            b.vy += (targetVy - b.vy) * Math.min(1, sdt * 0.6)
            b.vx *= Math.exp(-sdt * 2.0)
            p[i].y += b.vy * sdt
            if (p[i].y < 930) {
                b.state = "floating"
            }
        } else if (b.state === "sinking") {
            const targetVy = 16 * b.speedMul
            b.vy += (targetVy - b.vy) * Math.min(1, sdt * 0.5)
            b.vx *= Math.exp(-sdt * 2.0)
            p[i].y += b.vy * sdt
            if (p[i].y > 1080 + r + 85) {
                b.state = "hidden"
                b.vy = 0
                b.vx = 0
                k.g[i] = 0
            }
        } else {
            const normY = p[i].y / 1080
            if (normY > 0.90) b.buoyancy = -1
            if (normY < 0.10) b.buoyancy = 1

            const targetVy = b.buoyancy * b.speedMul * (12 + 5 * Math.sin(k.t * 0.22 + b.wobblePhase))
            b.vy += (targetVy - b.vy) * Math.min(1, sdt * 0.45)

            b.vx += Math.sin(k.t * b.wobbleFreq + b.wobblePhase) * 3.5 * sdt
            b.vx *= Math.exp(-sdt * 1.4)

            p[i].x += b.vx * sdt
            p[i].y += b.vy * sdt

            const margin = r * 0.85 + 30
            if (p[i].x < margin) {
                p[i].x = margin
                b.vx = Math.abs(b.vx) * 0.35 + 2
            } else if (p[i].x > 1920 - margin) {
                p[i].x = 1920 - margin
                b.vx = -Math.abs(b.vx) * 0.35 - 2
            }
        }
    }

    for (let i = 0; i < o.n; i++) {
        if (k.blobs[i].state !== "floating") continue
        for (let j = i + 1; j < o.n; j++) {
            if (k.blobs[j].state !== "floating") continue
            const dx = p[j].x - p[i].x
            const dy = p[j].y - p[i].y
            const dist = Math.hypot(dx, dy) || 1
            const repBase = (o && typeof o.repulsion === "number" && o.repulsion > 0) ? o.repulsion : 1.18; const pairMul = ((i === 6 && j === 8) || (i === 8 && j === 6)) ? repBase * 1.17 : ((i === 9 || j === 9) ? repBase * 1.28 : repBase)
            const minDist = (p[i].r + p[j].r) * pairMul
            if (dist < minDist) {
                const overlap = minDist - dist
                const nx = dx / dist
                const ny = dy / dist
                // Pure velocity-based soft push: zero coordinate snapping/jitter
                const force = Math.min(45, overlap * 0.35) * sdt
                k.blobs[i].vx -= nx * force
                k.blobs[j].vx += nx * force
                k.blobs[i].vy -= ny * force * 0.35
                k.blobs[j].vy += ny * force * 0.35
            }
        }
    }

    return p
}
