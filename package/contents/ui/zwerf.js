// Lava lamp physics: slow, buoyant drifting blobs on a 1920x1080 canvas.
function start(rustig) {
    return rustig
    ? [[1500,250,125],[1560,600,125],[960,870,125],[380,420,165],[960,450,235],[420,820,150],[1640,840,150],[960,900,120]].map(c => ({ x: c[0], y: c[1], r: c[2], w: c[2] }))
    : [[480,522,185],[1440,522,185],[660,860,125],[1260,860,125],[1260,190,125],[660,190,125],[960,522,205],[1700,190,125],[960,530,236],[400,200,118],[1500,860,118],[1400,530,170],[420,860,118]].map(c => ({ x: c[0], y: c[1], r: c[2], w: c[2] }))
}

function tussen(a, b) { return a + Math.random() * (b - a) }

function ketting(rustig, n, rug) {
    const blobs = []
    for (let i = 0; i < n; i++) {
        blobs.push({
            vy: (i % 2 === 0 ? -1 : 1) * tussen(12, 28), // slow rise/sink speed
                   vx: tussen(-10, 10),
                   wobbleFreq: tussen(0.25, 0.55),
                   wobblePhase: Math.random() * Math.PI * 2,
                   pulseFreq: tussen(0.18, 0.4),
                   pulsePhase: Math.random() * Math.PI * 2,
                   buoyancy: Math.random() < 0.5 ? -1 : 1
        })
    }
    return { blobs: blobs, rug: rug || [], losNr: [], g: null, t: 0 }
}

function schakel(oud, k, dt, o) {
    const speed = (o && o.speed > 0) ? o.speed : 1.0
    const repulsion = (o && o.repulsion > 0) ? o.repulsion : 1.25
    const sdt = dt * speed

    const p = oud.map(c => ({ x: c.x, y: c.y, r: c.r, w: c.w || c.r }))
    if (k.g === null) k.g = p.map((_, i) => o.wil[i] ? 1 : 0)
        k.t += sdt

        const v = o.vak || [0, 0, 0, 0]
        for (let i = 0; i < o.n; i++) {
            const doel = o.wil[i] ? 1 : 0
            const wasHidden = k.g[i] <= 0.02
            k.g[i] = doel > k.g[i] ? Math.min(1, k.g[i] + dt / 4.5) : o.er[i] > 0 ? k.g[i] : Math.max(0, k.g[i] - dt / 4.5)

            const b = k.blobs[i]

            // Newly spawned blobs (e.g. when a program opens) rise out of the bottom heating coil
            if (wasHidden && doel === 1) {
                p[i].x = tussen(360, 1560)
                p[i].y = 1080 + p[i].r * 0.45
                b.buoyancy = -1
                b.vy = -42
                b.vx = tussen(-8, 8)
            }

            // Smooth target radius + gentle organic breathing
            const pulse = 1 + 0.06 * Math.sin(k.t * b.pulseFreq + b.pulsePhase)
            const targetR = (p[i].w || p[i].r) * pulse
            p[i].r += Math.max(-14 * dt, Math.min(14 * dt, targetR - p[i].r))

            if (k.g[i] <= 0.02) continue

                // Lava lamp convection: warm up near bottom, cool down near top
                const normY = p[i].y / 1080
                if (normY > 0.78) b.buoyancy = -1 // heat up -> rise
                    if (normY < 0.22) b.buoyancy = 1  // cool down -> sink

                        // Apply buoyant drift and gentle sinusoidal sway
                        const targetVy = b.buoyancy * (14 + 10 * Math.sin(k.t * 0.2 + b.wobblePhase))
                        b.vy += (targetVy - b.vy) * Math.min(1, sdt * 0.6)
                        const swayX = Math.sin(k.t * b.wobbleFreq + b.wobblePhase) * 18

                        p[i].x += (b.vx + swayX) * sdt
                        p[i].y += b.vy * sdt

                        // Soft containment inside screen bounds
                        const margin = p[i].r * 0.95
                        if (p[i].x < margin) { p[i].x = margin; b.vx = Math.abs(b.vx) * 0.8 + 4 }
                        if (p[i].x > 1920 - margin) { p[i].x = 1920 - margin; b.vx = -Math.abs(b.vx) * 0.8 - 4 }
                        if (p[i].y < margin) { p[i].y = margin; b.buoyancy = 1; b.vy = Math.abs(b.vy) * 0.5 }
                        // Only clamp the bottom edge when sinking so newly spawned blobs can rise out of the pool
                        if (p[i].y > 1040 - margin && b.vy >= 0) {
                            p[i].y = 1040 - margin
                            b.buoyancy = -1
                            b.vy = -Math.abs(b.vy) * 0.5
                        }

                        // Keep out of the reserved info box (vrijVak)
                        const cx = Math.max(v[0], Math.min(v[2], p[i].x))
                        const cy = Math.max(v[1], Math.min(v[3], p[i].y))
                        const dx = p[i].x - cx, dy = p[i].y - cy
                        const dist = Math.hypot(dx, dy)
                        if (dist < margin && dist > 0.01) {
                            const push = (margin - dist) * Math.min(1, dt * 3)
                            p[i].x += (dx / dist) * push
                            p[i].y += (dy / dist) * push
                        }
        }

        // Gentle, capped blob-to-blob repulsion so blobs stay distinct without launching apart
        for (let i = 0; i < o.n; i++) {
            if (k.g[i] <= 0.1) continue
                for (let j = i + 1; j < o.n; j++) {
                    if (k.g[j] <= 0.1) continue
                        const dx = p[j].x - p[i].x, dy = p[j].y - p[i].y
                        const d = Math.hypot(dx, dy) || 1
                        const minD = (p[i].r + p[j].r) * repulsion
                        if (d < minD) {
                            const f = Math.min(25 * dt, (minD - d) * 0.5 * Math.min(1, dt * 0.8))
                            const nx = dx / d, ny = dy / d
                            p[i].x -= nx * f; p[i].y -= ny * f
                        p[j].x += nx * f; p[j].y += ny * f
                    }
            }
    }
    return p
}

// No mechanical hinges in lava lamp mode
function knopen(p, k, er) {
    return []
}
