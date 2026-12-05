// ============================================================================
// Medieval Castle Sliding Gate Block Sculptor
// Generates a deep, heavy, stable, support-free sliding medieval double-leaf
// oak & forged-iron gate block tailored precisely to medieval_castle_290x215.stl.
// ============================================================================

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <fstream>
#include <iostream>
#include <queue>
#include <string>
#include <unordered_map>
#include <vector>

#ifdef _OPENMP
#include <omp.h>
#endif

static constexpr float PI = 3.14159265358979323846f;

struct Vec3 {
    float x, y, z;
    Vec3() : x(0), y(0), z(0) {}
    Vec3(float a, float b, float c) : x(a), y(b), z(c) {}
    Vec3 operator+(const Vec3& o) const { return {x + o.x, y + o.y, z + o.z}; }
    Vec3 operator-(const Vec3& o) const { return {x - o.x, y - o.y, z - o.z}; }
    Vec3 operator*(float s) const { return {x * s, y * s, z * s}; }
};

inline float dot(const Vec3& a, const Vec3& b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
inline Vec3 cross(const Vec3& a, const Vec3& b) {
    return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x};
}
inline float length(const Vec3& v) { return std::sqrt(dot(v, v)); }
inline Vec3 normalize(const Vec3& v) {
    float l = length(v);
    return l > 1e-12f ? v * (1.0f / l) : Vec3(0, 0, 1);
}
inline float clampf(float x, float lo, float hi) { return std::max(lo, std::min(hi, x)); }
inline float lerpf(float a, float b, float t) { return a + (b - a) * t; }
inline float smoothstep(float e0, float e1, float x) {
    float t = clampf((x - e0) / (e1 - e0), 0.0f, 1.0f);
    return t * t * (3.0f - 2.0f * t);
}
inline float smin(float a, float b, float k) {
    if (k <= 1e-6f) return std::min(a, b);
    float h = clampf(0.5f + 0.5f * (b - a) / k, 0.0f, 1.0f);
    return lerpf(b, a, h) - k * h * (1.0f - h);
}
inline float smax(float a, float b, float k) { return -smin(-a, -b, k); }

// Deterministic smooth 2D value noise for subtle oak wood grain
inline float hash2(int ix, int iy, int seed) {
    uint32_t n = (uint32_t)ix * 374761393u + (uint32_t)iy * 668265263u + (uint32_t)seed * 1442695041u;
    n = (n ^ (n >> 13)) * 1274126177u;
    n ^= (n >> 16);
    return (float)(n & 0x00FFFFFFu) / 16777215.0f;
}

inline float vnoise2(float x, float y, int seed) {
    int ix = (int)std::floor(x), iy = (int)std::floor(y);
    float fx = x - ix, fy = y - iy;
    float ux = fx * fx * (3.0f - 2.0f * fx);
    float uy = fy * fy * (3.0f - 2.0f * fy);
    float a = hash2(ix, iy, seed);
    float b = hash2(ix + 1, iy, seed);
    float c = hash2(ix, iy + 1, seed);
    float d = hash2(ix + 1, iy + 1, seed);
    return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uy);
}

// Exact Gothic pointed arch 2D SDF (matches castle_sculptor.cpp CastleSpec)
inline float sdGothicArch2D(float u, float z, float hw, float z_base, float z_spring, float z_peak) {
    float au = std::fabs(u);
    float archH = z_peak - z_spring;
    float c = (archH * archH - hw * hw) / (2.0f * hw);
    float R = hw + c;
    float d_bot = z_base - z;
    float d_side = au - hw;
    float d_arc = std::hypot(au + c, z - z_spring) - R;
    float d_arch = (z <= z_spring) ? d_side : d_arc;
    return std::max(d_bot, d_arch);
}

// 2D distance to line segment AB
inline float sdSegment2D(float px, float py, float ax, float ay, float bx, float by) {
    float pax = px - ax, pay = py - ay;
    float bax = bx - ax, bay = by - ay;
    float h = clampf((pax * bax + pay * bay) / (bax * bax + bay * bay + 1e-12f), 0.0f, 1.0f);
    return std::hypot(pax - bax * h, pay - bay * h);
}

// Exact tunnel dimensions from castle_sculptor.cpp:
//   GATE_HALF_W = 19.0 mm (38.0 mm wide), z_base = 0.0 (world 15.0), z_spring = 32.0, z_peak = 56.0
//   Tunnel Y span = [-118.5, -84.5] (34.0 mm deep)
namespace GateSpec {
    static constexpr float TUNNEL_HW       = 19.0f;
    static constexpr float TUNNEL_SPRING   = 32.0f;
    static constexpr float TUNNEL_PEAK     = 56.0f;

    static constexpr float SIDE_CLEARANCE  = 0.55f;  // 0.55 mm per side -> 36.90 mm wide
    static constexpr float APEX_MAX_Z      = 55.00f; // 1.00 mm clearance below pointed arch apex
    static constexpr float BODY_HALF_Y     = 15.00f; // 30.00 mm deep prismatic block
    static constexpr float BOT_CHAMFER     = 0.70f;  // 45-deg elephant's foot chamfer at z = 0
    static constexpr float BACK_CHAMFER    = 1.00f;  // 45-deg lead-in chamfer at y = +15.0
    static constexpr float FRONT_CHAMFER   = 0.35f;  // crisp architectural bevel at y = -15.0
}

// ============================================================================
// Master Gate Block SDF (upright on z = 0; front faces -Y; courtyard faces +Y)
// ============================================================================
inline float gateSDF(const Vec3& p) {
    using namespace GateSpec;
    const float ax = std::fabs(p.x);

    // 1. Sliding outer Gothic arch envelope (zero protrusions outside this boundary!)
    float d_arch_raw = sdGothicArch2D(p.x, p.z, TUNNEL_HW, -10.0f, TUNNEL_SPRING, TUNNEL_PEAK);
    float d_arch = d_arch_raw + SIDE_CLEARANCE;
    // Smoothly cap pointed apex at z = 55.00 (1.00 mm below tunnel peak for FDM overhang safety)
    d_arch = smax(d_arch, p.z - APEX_MAX_Z, 0.45f);

    // Bottom plane z = 0 with 45-deg elephant's foot chamfer around the perimeter
    float d_bot = -p.z;
    float d_bot_chamf = d_arch + (BOT_CHAMFER - p.z); // 45-deg inward slope at z in [0, 0.7]

    // Front & back faces (y in [-15.0, +15.0]) with back lead-in chamfer and front bevel
    float d_y = std::fabs(p.y) - BODY_HALF_Y;
    float d_back_chamf  = d_arch + (p.y - (BODY_HALF_Y - BACK_CHAMFER));
    float d_front_chamf = d_arch + ((-BODY_HALF_Y + FRONT_CHAMFER) - p.y);
    float d_y_bot_chamf = (std::fabs(p.y) - (BODY_HALF_Y - BOT_CHAMFER)) - p.z;

    float d_body = std::max({d_arch, d_bot, d_y, d_bot_chamf, d_back_chamf, d_front_chamf, d_y_bot_chamf});

    // ========================================================================
    // 2. FRONT EXTERIOR FACADE (y near -15.0, facing -Y outward)
    // ========================================================================
    if (p.y < -10.5f && d_arch < 2.0f && p.z > 0.2f) {
        // 2a. Recessed double-leaf oak door field inside a 3.0 mm Gothic arched timber surround frame
        const float frameW = 3.0f;
        const float recessDepth = 1.45f; // plank field sits at y = -13.55
        float d_in_frame = d_arch + frameW; // < 0 inside oak plank field
        float d_above_sill = 2.6f - p.z;    // 2.6 mm heavy oak threshold/bottom rail
        float d_field2d = std::max(d_in_frame, d_above_sill);

        // Cut recess with crisp 45-deg beveled surround (zero overhang!)
        float y_recess = -BODY_HALF_Y + recessDepth;
        float d_recess_cut = std::max(d_field2d + 1.00f * clampf(y_recess - p.y, 0.0f, recessDepth),
                                      p.y - y_recess);
        // Carve recessed plank field cleanly out of front face
        d_body = smax(d_body, -d_recess_cut, 0.15f);

        // 2b. Vertical oak planks + deep central double-door meeting seam + wood grain (inside plank field)
        if (d_field2d < 0.8f && p.y < -12.0f && p.y > -15.2f) {
            float fieldMask = smoothstep(0.35f, -0.35f, d_field2d);
            // Deep central double-door meeting seam at x = 0
            float seamCenter = 1.05f * (1.0f - smoothstep(0.10f, 0.85f, ax));
            // Vertical plank V-grooves at |x| = 4.0, 8.0, 12.0
            float dPlank = std::min({std::fabs(ax - 4.0f), std::fabs(ax - 8.0f), std::fabs(ax - 12.0f)});
            float seamPlank = 0.52f * (1.0f - smoothstep(0.08f, 0.55f, dPlank));
            // Subtle vertical oak wood grain
            float g1 = vnoise2(p.x * 1.45f, p.z * 0.14f, 17) - 0.5f;
            float g2 = vnoise2(p.x * 3.10f, p.z * 0.32f, 53) - 0.5f;
            float grain = (0.16f * g1 + 0.08f * g2);
            // Twin Gothic-arched recessed upper panels (z = 38.5..48.5, flanking center seam)
            float px_pan = ax - 6.0f;
            float d_up_pan = sdGothicArch2D(px_pan, p.z, 3.6f, 38.8f, 43.2f, 48.2f);
            float panelRecess = 0.55f * (1.0f - smoothstep(-0.35f, 0.35f, d_up_pan));

            float carve = (std::max(seamCenter, seamPlank) + panelRecess - grain) * fieldMask;
            // Apply relief gently only on the front surface
            float frontMask = smoothstep(-11.8f, -13.0f, p.y);
            d_body += carve * frontMask;
        }

        // 2c. 3 Heavy Forged-Iron Strap Hinges per Leaf (z = 9.0, 22.5, 35.5 mm)
        //     45-deg bottom bevel on every strap -> 100% support-free!
        const float strapZ[3] = {9.0f, 22.5f, 35.5f};
        const float strapInX[3] = {3.8f, 9.6f, 4.6f}; // middle strap stops outside the pull handle!
        const float strapOutX[3] = {15.8f, 15.8f, 15.6f};
        float d_iron = 1e9f;

        for (int i = 0; i < 3; ++i) {
            float sz = p.z - strapZ[i];
            float xLo = strapInX[i], xHi = strapOutX[i];
            // Tapered medieval spearhead tip near xLo
            float tipT = clampf((ax - xLo) / 2.6f, 0.0f, 1.0f);
            float halfH = lerpf(0.35f, 1.60f, smoothstep(0.0f, 0.65f, tipT));
            // Slight decorative flare right behind the spear point
            halfH += 0.45f * std::exp(-((ax - (xLo + 2.0f)) * (ax - (xLo + 2.0f))) / 0.85f);

            float dx_s = std::max(xLo - ax, ax - xHi);
            float dz_s = std::fabs(sz) - halfH;
            float d2_s = std::max(dx_s, dz_s);

            float yFront = -14.85f; // 1.30 mm proud of plank face (-13.55), flush inside frame (-15.0)
            float yBack  = -12.8f;
            float dy_s = std::max(yFront - p.y, p.y - yBack);
            // 45-deg bottom chamfer on strap underside (sz < 0)
            float proj = std::max(0.0f, -13.55f - p.y); // how far forward from plank face
            float dz_bot_45 = (-halfH + proj * 0.85f) - sz;
            float d_strap = std::max({d2_s, dy_s, dz_bot_45}) - 0.14f;
            d_iron = std::min(d_iron, d_strap);

            // Domed forged-iron rivets along each strap
            float rivXs[3] = {xHi - 2.0f, 0.5f * (xLo + xHi) + 0.5f, xLo + 2.2f};
            int nRiv = (i == 1) ? 2 : 3;
            for (int r = 0; r < nRiv; ++r) {
                float rx = (i == 1) ? (r == 0 ? 13.8f : 11.4f) : rivXs[r];
                // 45-deg lower teardrop skirt so tiny domes print cleanly too
                float dr = length(Vec3(ax - rx, (p.y - yFront) * 1.15f, sz)) - 0.68f;
                d_iron = smin(d_iron, dr, 0.10f);
            }
        }

        // 2d. Raised wrought-iron perimeter studs along the arched timber surround frame
        //     Vertical stiles (|x| = 16.95, z = 4..34 every 6 mm)
        for (int k = 0; k < 6; ++k) {
            float bz = 5.0f + k * 5.8f;
            float db = length(Vec3(ax - 16.95f, (p.y - (-BODY_HALF_Y)) * 1.2f, p.z - bz)) - 0.72f;
            d_iron = std::min(d_iron, db);
        }
        //     Arch curve bolts (following arch curve offset inward by 1.5 mm from outer sliding profile)
        const float archBoltZ[4] = {39.5f, 44.5f, 49.0f, 52.5f};
        for (int k = 0; k < 4; ++k) {
            float bz = archBoltZ[k];
            // Exact arch radius at bz: (au + c)^2 + (z - z_spring)^2 = R^2
            float archH = TUNNEL_PEAK - TUNNEL_SPRING;
            float c = (archH * archH - TUNNEL_HW * TUNNEL_HW) / (2.0f * TUNNEL_HW);
            float R = TUNNEL_HW + c - SIDE_CLEARANCE - 1.50f;
            float dz = bz - TUNNEL_SPRING;
            float bx = std::sqrt(std::max(0.0f, R * R - dz * dz)) - c;
            if (bx > 1.8f) {
                float db = length(Vec3(ax - bx, (p.y - (-BODY_HALF_Y)) * 1.2f, p.z - bz)) - 0.72f;
                d_iron = std::min(d_iron, db);
            }
        }

        // 2e. TWIN SCULPTED MEDIEVAL FORGED-IRON RING-PULL HANDLES (x = ±5.6 mm, z = 16.5..27.0 mm)
        //     Refined rounded medieval knocker/drop-ring silhouette:
        //       - Hexagonal/rosette iron escutcheon backplate at z = 24.5
        //       - Sculpted circular forged-iron drop-ring projecting 5.2 mm forward from plank face
        //         (3.75 mm proud of the -15.0 front frame -> effortless thumb & index-finger pinch!)
        //       - Smooth 45-deg teardrop lower web & rounded flanks -> 100% support-free upright printing!
        {
            const float hx = 5.6f;
            const float dx_h = std::fabs(ax - hx);

            // Ornamental hexagonal iron rosette escutcheon at (hx, z = 24.2)
            float dz_ros = p.z - 24.2f;
            float r_ros = std::max(std::hypot(dx_h, dz_ros) * 0.94f,
                                   std::max(dx_h, std::fabs(dz_ros) * 0.866f + dx_h * 0.5f));
            float d_ros = std::max(r_ros - 2.65f, std::max(-14.70f - p.y, p.y - (-12.8f)));
            float projR = std::max(0.0f, -13.55f - p.y);
            d_ros = std::max(d_ros, (24.2f - 2.65f + projR * 0.90f) - p.z);
            d_iron = smin(d_iron, d_ros - 0.10f, 0.14f);

            // Sculpted projecting medieval iron ring-pull grip (centered at z = 22.0, radius ~3.1 mm)
            // Front peak reaches y = -18.85 (5.3 mm proud of plank face, 3.85 mm proud of front frame!)
            const float rzc = 22.0f;
            float dz_r = p.z - rzc;
            float rad2d = std::hypot(dx_h * 1.15f, dz_r * 0.88f); // graceful vertical oval/teardrop silhouette

            // Smooth 45-deg lower support slope rising from y = -13.55 at z = 16.2 up to y = -18.85 at z = 21.5
            float y_front_45 = -13.55f - clampf(p.z - 16.2f, 0.0f, 5.30f);
            // Taper the grip elegantly toward top & sides like a real forged iron drop-pull
            float r_lim = lerpf(1.70f, 2.85f, smoothstep(16.2f, 21.2f, p.z));
            // Subtle ergonomic pinch contour on outer/inner flanks behind the front ring rim
            float pinch = 0.28f * smoothstep(-14.6f, -16.0f, p.y) * smoothstep(-18.4f, -17.0f, p.y)
                        * smoothstep(19.5f, 21.2f, p.z) * smoothstep(25.8f, 24.2f, p.z);
            float d_grip_cyl = rad2d - (r_lim - pinch);
            float d_grip_y   = std::max(y_front_45 - p.y, p.y - (-12.6f));
            float d_grip_z   = std::max(16.2f - p.z, p.z - 25.6f);
            // Round the front edge of the grip cleanly
            float d_grip = std::max({d_grip_cyl, d_grip_y, d_grip_z}) - 0.28f;

            // Sculpted raised iron ring torus + recessed center dish on the front face of the pull!
            // Torus ring centered at (hx, y = -18.80, z = 22.0), major R = 1.90, minor r = 0.62
            float q_tor = std::hypot(dx_h, dz_r) - 1.85f;
            float d_ring = std::hypot(q_tor, (p.y - (-18.75f)) * 1.15f) - 0.62f;
            // Subtle concave dimple inside the ring center so it reads unmistakably as a wrought-iron pull ring!
            float d_dish = std::hypot(dx_h, dz_r) - 1.25f;
            float d_dish_cut = std::max(d_dish, p.y - (-18.05f));
            d_grip = smax(d_grip, -d_dish_cut, 0.22f);
            d_grip = smin(d_grip, d_ring, 0.16f);

            // Top pivot staple / boss mounting the ring to the rosette at z = 24.4
            float d_staple = length(Vec3(dx_h * 0.9f, (p.y - (-17.2f)) * 0.55f, (p.z - 24.4f) * 0.9f)) - 1.15f;
            d_grip = smin(d_grip, d_staple, 0.20f);

            d_iron = smin(d_iron, d_grip, 0.18f);
        }

        // Clip all iron details strictly inside the outer sliding arch envelope!
        d_iron = std::max(d_iron, d_arch + 0.05f);
        d_body = smin(d_body, d_iron, 0.14f);
    }

    // ========================================================================
    // 3. REAR COURTYARD FACADE (y near +15.0, facing +Y into courtyard)
    // ========================================================================
    if (p.y > 10.5f && d_arch < 2.0f && p.z > 0.2f) {
        const float frameW = 2.6f;
        const float recessDepth = 1.25f; // rear plank field sits at y = +13.75
        float d_in_frame = d_arch + frameW;
        float d_above_sill = 2.4f - p.z;
        float d_field2d = std::max(d_in_frame, d_above_sill);

        float y_recess = BODY_HALF_Y - recessDepth;
        float d_recess_cut = std::max(d_field2d + 1.00f * clampf(p.y - y_recess, 0.0f, recessDepth),
                                      y_recess - p.y);
        d_body = smax(d_body, -d_recess_cut, 0.15f);

        // Rear vertical planks + central meeting seam + subtle wood grain
        if (d_field2d < 0.8f && p.y > 12.0f && p.y < 15.2f) {
            float fieldMask = smoothstep(0.35f, -0.35f, d_field2d);
            float seamCenter = 0.95f * (1.0f - smoothstep(0.10f, 0.80f, ax));
            float dPlank = std::min({std::fabs(ax - 4.0f), std::fabs(ax - 8.0f), std::fabs(ax - 12.0f)});
            float seamPlank = 0.48f * (1.0f - smoothstep(0.08f, 0.55f, dPlank));
            float g1 = vnoise2(p.x * 1.45f, p.z * 0.14f, 89) - 0.5f;
            float carve = (std::max(seamCenter, seamPlank) - 0.14f * g1) * fieldMask;
            float rearMask = smoothstep(11.8f, 13.0f, p.y);
            d_body += carve * rearMask;
        }

        // Heavy timber cross-bracing (horizontal ledgers + 45-deg Z-braces on each leaf)
        float d_brace = 1e9f;
        const float yBraceOut = 14.85f;
        const float yBraceIn  = 12.80f;
        float projB = std::max(0.0f, p.y - 13.75f);

        // Lower & upper ledgers (z = 8.0 and z = 35.5) on each leaf
        const float ledZ[2] = {8.0f, 35.5f};
        for (int i = 0; i < 2; ++i) {
            float sz = p.z - ledZ[i];
            float d2 = std::max({1.1f - ax, ax - 15.8f, std::fabs(sz) - 1.65f});
            float dy = std::max(yBraceIn - p.y, p.y - yBraceOut);
            float dz45 = (-1.65f + projB * 0.95f) - sz;
            d_brace = std::min(d_brace, std::max({d2, dy, dz45}) - 0.12f);
        }

        // Diagonal 45-deg timber struts on lower bay (z=9..21) and upper bay (z=24..35)
        float d_diag1 = sdSegment2D(ax, p.z, 2.2f, 9.2f, 14.2f, 21.2f) - 1.35f;
        float d_diag2 = sdSegment2D(ax, p.z, 14.2f, 24.0f, 3.2f, 35.0f) - 1.35f;
        float d_diag = std::max(std::min(d_diag1, d_diag2), std::max(yBraceIn - p.y, p.y - 14.65f)) - 0.12f;
        d_brace = std::min(d_brace, d_diag);

        // Heavy continuous horizontal oak locking drawbar across the middle (x in [-13.8, +13.8], z = 21.0..24.8)
        // Projects gently to y = +15.70 with exact 45-deg bottom chamfer -> 100% support-free!
        {
            float zc = 22.9f, hh = 1.90f;
            float sz = p.z - zc;
            float yOut = 15.65f;
            float projD = std::max(0.0f, p.y - 13.75f);
            float d_bar = std::max({
                ax - 13.8f,
                std::fabs(sz) - hh,
                yBraceIn - p.y,
                p.y - yOut,
                (-hh + projD * 0.95f) - sz
            }) - 0.18f;
            d_brace = smin(d_brace, d_bar, 0.12f);

            // Twin forged-iron U-brackets holding the drawbar at x = ±10.5 mm
            float dx_br = std::fabs(ax - 10.5f);
            float yBrkOut = 16.15f;
            float projK = std::max(0.0f, p.y - 13.75f);
            float d_brk = std::max({
                dx_br - 1.35f,
                std::fabs(sz) - 2.65f,
                yBraceIn - p.y,
                p.y - yBrkOut,
                (-2.65f + projK * 0.95f) - sz
            }) - 0.15f;
            d_brace = smin(d_brace, d_brk, 0.12f);
        }

        d_brace = std::max(d_brace, d_arch + 0.05f);
        d_body = smin(d_body, d_brace, 0.14f);
    }

    return d_body;
}

inline Vec3 calcNormal(const Vec3& p, float eps) {
    float dx = gateSDF({p.x + eps, p.y, p.z}) - gateSDF({p.x - eps, p.y, p.z});
    float dy = gateSDF({p.x, p.y + eps, p.z}) - gateSDF({p.x, p.y - eps, p.z});
    float dz = gateSDF({p.x, p.y, p.z + eps}) - gateSDF({p.x, p.y, p.z - eps});
    return normalize({dx, dy, dz});
}

// ============================================================================
// Strict 2-Manifold Kuhn-6 Marching Tetrahedra Mesh Extractor
// ============================================================================
struct EdgeKey {
    uint64_t a, b;
    bool operator==(const EdgeKey& o) const { return a == o.a && b == o.b; }
};
struct EdgeKeyHash {
    size_t operator()(const EdgeKey& k) const {
        uint64_t x = k.a * 11400714819323198485ULL ^ (k.b + 0x9e3779b97f4a7c15ULL);
        x ^= (x >> 30);
        x *= 0xbf58476d1ce4e5b9ULL;
        x ^= (x >> 27);
        return (size_t)x;
    }
};

struct Mesh {
    std::vector<Vec3> verts;
    std::vector<std::array<uint32_t, 3>> tris;
};

static const int KUHN_TETS[6][4] = {
    {0, 1, 3, 7}, {0, 1, 5, 7}, {0, 4, 5, 7},
    {0, 4, 6, 7}, {0, 2, 6, 7}, {0, 2, 3, 7}
};

static void keepLargestComponent(Mesh& mesh) {
    size_t nV = mesh.verts.size(), nT = mesh.tris.size();
    std::vector<std::vector<uint32_t>> adj(nV);
    for (uint32_t ti = 0; ti < nT; ++ti) {
        const auto& t = mesh.tris[ti];
        adj[t[0]].push_back(ti);
        adj[t[1]].push_back(ti);
        adj[t[2]].push_back(ti);
    }
    std::vector<int> comp(nT, -1);
    int bestComp = -1;
    size_t bestCount = 0;
    int cid = 0;
    std::vector<uint32_t> q;
    for (uint32_t ti = 0; ti < nT; ++ti) {
        if (comp[ti] != -1) continue;
        q.clear();
        q.push_back(ti);
        comp[ti] = cid;
        size_t head = 0;
        while (head < q.size()) {
            uint32_t cur = q[head++];
            const auto& t = mesh.tris[cur];
            for (int k = 0; k < 3; ++k) {
                for (uint32_t nb : adj[t[k]]) {
                    if (comp[nb] == -1) { comp[nb] = cid; q.push_back(nb); }
                }
            }
        }
        if (q.size() > bestCount) { bestCount = q.size(); bestComp = cid; }
        cid++;
    }
    if (cid <= 1) return;
    std::vector<uint32_t> remap(nV, UINT32_MAX);
    std::vector<Vec3> nv;
    std::vector<std::array<uint32_t, 3>> nt;
    for (uint32_t ti = 0; ti < nT; ++ti) {
        if (comp[ti] != bestComp) continue;
        auto t = mesh.tris[ti];
        for (int k = 0; k < 3; ++k) {
            if (remap[t[k]] == UINT32_MAX) {
                remap[t[k]] = (uint32_t)nv.size();
                nv.push_back(mesh.verts[t[k]]);
            }
            t[k] = remap[t[k]];
        }
        nt.push_back(t);
    }
    std::cout << "Kept largest component: " << nt.size() << "/" << nT << " tris (removed " << (cid - 1) << " stray component(s))\n";
    mesh.verts.swap(nv);
    mesh.tris.swap(nt);
}

static Mesh extractWatertightMesh(float h) {
    const float x0 = -20.0f, x1 = 20.0f;
    const float y0 = -22.5f, y1 = 18.0f;
    const float z0 = -1.5f * h, z1 = 56.5f;

    const int nx = (int)std::ceil((x1 - x0) / h) + 2;
    const int ny = (int)std::ceil((y1 - y0) / h) + 2;
    const int nz = (int)std::ceil((z1 - z0) / h) + 2;

    auto gridNodeId = [&](int ix, int iy, int iz) -> uint64_t {
        return ((uint64_t)iz * (uint64_t)ny + (uint64_t)iy) * (uint64_t)nx + (uint64_t)ix;
    };

    auto evalSlice = [&](int iz, std::vector<float>& buf) {
        buf.resize((size_t)nx * ny);
        float z = z0 + iz * h;
        #pragma omp parallel for schedule(static)
        for (int iy = 0; iy < ny; ++iy) {
            float y = y0 + iy * h;
            for (int ix = 0; ix < nx; ++ix) {
                float x = x0 + ix * h;
                if (ix == 0 || ix == nx - 1 || iy == 0 || iy == ny - 1 || iz == 0 || iz == nz - 1) {
                    buf[(size_t)iy * nx + ix] = 10.0f; // strictly outside boundary shell -> guaranteed watertight
                } else {
                    buf[(size_t)iy * nx + ix] = gateSDF({x, y, z});
                }
            }
        }
    };

    std::vector<float> sliceA, sliceB;
    evalSlice(0, sliceA);

    Mesh mesh;
    std::unordered_map<EdgeKey, uint32_t, EdgeKeyHash> edgeVertMap;
    edgeVertMap.reserve(250000);

    struct RawTri { EdgeKey e[3]; Vec3 v[3]; };
    int maxT = 1;
#ifdef _OPENMP
    maxT = omp_get_max_threads();
#endif
    std::vector<std::vector<RawTri>> tlsTris(maxT);

    for (int iz = 0; iz < nz - 1; ++iz) {
        evalSlice(iz + 1, sliceB);
        for (auto& b : tlsTris) b.clear();

        #pragma omp parallel for schedule(dynamic, 4)
        for (int iy = 0; iy < ny - 1; ++iy) {
            int tid = 0;
#ifdef _OPENMP
            tid = omp_get_thread_num();
#endif
            auto& outTris = tlsTris[tid];
            for (int ix = 0; ix < nx - 1; ++ix) {
                float val[8] = {
                    sliceA[(size_t)iy * nx + ix],
                    sliceA[(size_t)iy * nx + (ix + 1)],
                    sliceA[(size_t)(iy + 1) * nx + ix],
                    sliceA[(size_t)(iy + 1) * nx + (ix + 1)],
                    sliceB[(size_t)iy * nx + ix],
                    sliceB[(size_t)iy * nx + (ix + 1)],
                    sliceB[(size_t)(iy + 1) * nx + ix],
                    sliceB[(size_t)(iy + 1) * nx + (ix + 1)]
                };
                bool anyIn = false, anyOut = false;
                for (int c = 0; c < 8; ++c) {
                    if (val[c] < 0.0f) anyIn = true;
                    else anyOut = true;
                }
                if (!anyIn || !anyOut) continue;

                Vec3 pos[8];
                uint64_t nid[8];
                for (int c = 0; c < 8; ++c) {
                    int cx = ix + (c & 1);
                    int cy = iy + ((c >> 1) & 1);
                    int cz = iz + ((c >> 2) & 1);
                    pos[c] = {x0 + cx * h, y0 + cy * h, z0 + cz * h};
                    nid[c] = gridNodeId(cx, cy, cz);
                }

                for (int t = 0; t < 6; ++t) {
                    const int* tet = KUHN_TETS[t];
                    int inIdx[4], outIdx[4];
                    int nIn = 0, nOut = 0;
                    for (int k = 0; k < 4; ++k) {
                        if (val[tet[k]] < 0.0f) inIdx[nIn++] = k;
                        else outIdx[nOut++] = k;
                    }
                    if (nIn == 0 || nIn == 4) continue;

                    auto makeEdge = [&](int cA, int cB, EdgeKey& ek, Vec3& vp) {
                        uint64_t idA = nid[cA], idB = nid[cB];
                        ek = (idA < idB) ? EdgeKey{idA, idB} : EdgeKey{idB, idA};
                        float fA = val[cA], fB = val[cB];
                        float alpha = clampf(fA / (fA - fB), 0.04f, 0.96f);
                        vp = pos[cA] + (pos[cB] - pos[cA]) * alpha;
                        // Snap bottom face vertices cleanly to exact z = 0.0 build plate
                        if (std::fabs(vp.z) < 0.02f) vp.z = 0.0f;
                    };

                    auto emitTri = [&](int a1, int a2, int b1, int b2, int c1, int c2) {
                        RawTri rt;
                        makeEdge(a1, a2, rt.e[0], rt.v[0]);
                        makeEdge(b1, b2, rt.e[1], rt.v[1]);
                        makeEdge(c1, c2, rt.e[2], rt.v[2]);
                        outTris.push_back(rt);
                    };

                    if (nIn == 1) {
                        int i0 = tet[inIdx[0]];
                        int o0 = tet[outIdx[0]], o1 = tet[outIdx[1]], o2 = tet[outIdx[2]];
                        if (dot(cross(pos[o1] - pos[o0], pos[o2] - pos[o0]), pos[o0] - pos[i0]) < 0.0f)
                            std::swap(o1, o2);
                        emitTri(i0, o0, i0, o1, i0, o2);
                    } else if (nIn == 3) {
                        int o0 = tet[outIdx[0]];
                        int i0 = tet[inIdx[0]], i1 = tet[inIdx[1]], i2 = tet[inIdx[2]];
                        if (dot(cross(pos[i1] - pos[i0], pos[i2] - pos[i0]), pos[o0] - pos[i0]) < 0.0f)
                            std::swap(i1, i2);
                        emitTri(i0, o0, i1, o0, i2, o0);
                    } else {
                        int i0 = tet[inIdx[0]], i1 = tet[inIdx[1]];
                        int o0 = tet[outIdx[0]], o1 = tet[outIdx[1]];
                        Vec3 nRef = cross(pos[o1] - pos[o0], pos[i1] - pos[i0]);
                        Vec3 outRef = (pos[o0] + pos[o1]) - (pos[i0] + pos[i1]);
                        if (dot(nRef, outRef) < 0.0f) std::swap(o0, o1);
                        emitTri(i0, o0, i0, o1, i1, o1);
                        emitTri(i0, o0, i1, o1, i1, o0);
                    }
                }
            }
        }

        for (const auto& buf : tlsTris) {
            for (const auto& rt : buf) {
                std::array<uint32_t, 3> tri;
                for (int k = 0; k < 3; ++k) {
                    auto it = edgeVertMap.find(rt.e[k]);
                    if (it == edgeVertMap.end()) {
                        uint32_t idx = (uint32_t)mesh.verts.size();
                        edgeVertMap.emplace(rt.e[k], idx);
                        mesh.verts.push_back(rt.v[k]);
                        tri[k] = idx;
                    } else {
                        tri[k] = it->second;
                    }
                }
                if (tri[0] != tri[1] && tri[1] != tri[2] && tri[2] != tri[0]) {
                    mesh.tris.push_back(tri);
                }
            }
        }
        std::swap(sliceA, sliceB);
    }

    // Crisp SDF projection pass (keep bottom z = 0.0 pinned flat!)
    #pragma omp parallel for schedule(static)
    for (size_t i = 0; i < mesh.verts.size(); ++i) {
        Vec3& v = mesh.verts[i];
        if (v.z <= 0.02f) { v.z = 0.0f; continue; }
        for (int it = 0; it < 2; ++it) {
            float f = gateSDF(v);
            if (std::fabs(f) > 1e-4f && std::fabs(f) < h * 0.6f) {
                Vec3 n = calcNormal(v, h * 0.30f);
                Vec3 vn = v - n * (f * 0.70f);
                if (vn.z > 0.02f) v = vn;
            }
        }
    }

    keepLargestComponent(mesh);
    return mesh;
}

// ============================================================================
// Manifold-Preserving Garland-Heckbert QEM Mesh Simplification
// ============================================================================
struct Quadric {
    double a[10];
    Quadric() { std::memset(a, 0, sizeof(a)); }
    void addPlane(double nx, double ny, double nz, double d) {
        a[0] += nx * nx; a[1] += nx * ny; a[2] += nx * nz; a[3] += nx * d;
        a[4] += ny * ny; a[5] += ny * nz; a[6] += ny * d;
        a[7] += nz * nz; a[8] += nz * d;
        a[9] += d * d;
    }
    Quadric operator+(const Quadric& o) const {
        Quadric r;
        for (int i = 0; i < 10; ++i) r.a[i] = a[i] + o.a[i];
        return r;
    }
    double eval(double x, double y, double z) const {
        return a[0]*x*x + 2*a[1]*x*y + 2*a[2]*x*z + 2*a[3]*x
             + a[4]*y*y + 2*a[5]*y*z + 2*a[6]*y
             + a[7]*z*z + 2*a[8]*z + a[9];
    }
    bool solve(Vec3& out) const {
        double m00 = a[0], m01 = a[1], m02 = a[2];
        double m11 = a[4], m12 = a[5], m22 = a[7];
        double det = m00 * (m11 * m22 - m12 * m12)
                   - m01 * (m01 * m22 - m12 * m02)
                   + m02 * (m01 * m12 - m11 * m02);
        if (std::fabs(det) < 1e-12) return false;
        double inv = 1.0 / det;
        double b0 = -a[3], b1 = -a[6], b2 = -a[8];
        double c00 = m11 * m22 - m12 * m12;
        double c01 = m02 * m12 - m01 * m22;
        double c02 = m01 * m12 - m02 * m11;
        double c11 = m00 * m22 - m02 * m02;
        double c12 = m02 * m01 - m00 * m12;
        double c22 = m00 * m11 - m01 * m01;
        out.x = float((c00 * b0 + c01 * b1 + c02 * b2) * inv);
        out.y = float((c01 * b0 + c11 * b1 + c12 * b2) * inv);
        out.z = float((c02 * b0 + c12 * b1 + c22 * b2) * inv);
        return true;
    }
};

static void simplifyManifoldQEM(Mesh& mesh, size_t targetTris, double maxError = 0.05) {
    size_t nV = mesh.verts.size();
    size_t nT = mesh.tris.size();
    if (nT <= targetTris) return;

    std::cout << "Simplifying manifold QEM (" << nT << " -> " << targetTris << " tris)...\n" << std::flush;
    std::vector<Quadric> Q(nV);
    std::vector<uint8_t> vDeleted(nV, 0), tDeleted(nT, 0);
    std::vector<uint32_t> vVer(nV, 0);
    std::vector<std::vector<uint32_t>> vTris(nV);

    for (uint32_t ti = 0; ti < nT; ++ti) {
        const auto& t = mesh.tris[ti];
        vTris[t[0]].push_back(ti);
        vTris[t[1]].push_back(ti);
        vTris[t[2]].push_back(ti);
        Vec3 p0 = mesh.verts[t[0]], p1 = mesh.verts[t[1]], p2 = mesh.verts[t[2]];
        Vec3 n = cross(p1 - p0, p2 - p0);
        double len = std::sqrt(double(n.x)*n.x + double(n.y)*n.y + double(n.z)*n.z);
        if (len > 1e-12) {
            double nx = n.x / len, ny = n.y / len, nz = n.z / len;
            double d = -(nx * p0.x + ny * p0.y + nz * p0.z);
            Q[t[0]].addPlane(nx, ny, nz, d);
            Q[t[1]].addPlane(nx, ny, nz, d);
            Q[t[2]].addPlane(nx, ny, nz, d);
        }
    }
    for (size_t i = 0; i < nV; ++i) {
        if (mesh.verts[i].z == 0.0f) Q[i].addPlane(0.0, 0.0, 10.0, 0.0);
    }

    struct CollapseItem {
        double cost;
        uint32_t u, v, verU, verV;
        Vec3 pos;
        bool operator>(const CollapseItem& o) const { return cost > o.cost; }
    };

    auto evalEdge = [&](uint32_t u, uint32_t v, Vec3& bestP) -> double {
        Quadric q = Q[u] + Q[v];
        Vec3 pu = mesh.verts[u], pv = mesh.verts[v], pm = (pu + pv) * 0.5f;
        Vec3 diff = pu - pv;
        double lenTie = 1e-6 * double(dot(diff, diff));
        bool bothBase = (pu.z == 0.0f && pv.z == 0.0f);
        bool oneBase = (pu.z == 0.0f) != (pv.z == 0.0f);
        if (oneBase) {
            bestP = (pu.z == 0.0f) ? pu : pv;
            return std::max(0.0, q.eval(bestP.x, bestP.y, bestP.z)) + 0.002 + lenTie;
        }
        Vec3 cand;
        if (q.solve(cand) && length(cand - pm) < length(diff) * 1.15f) {
            if (bothBase) cand.z = 0.0f;
            bestP = cand;
            return std::max(0.0, q.eval(cand.x, cand.y, cand.z)) + lenTie;
        }
        double eu = q.eval(pu.x, pu.y, pu.z), ev = q.eval(pv.x, pv.y, pv.z), em = q.eval(pm.x, pm.y, pm.z);
        if (em <= eu && em <= ev) { bestP = pm; if (bothBase) bestP.z = 0.0f; return std::max(0.0, em) + lenTie; }
        if (eu <= ev) { bestP = pu; return std::max(0.0, eu) + lenTie; }
        bestP = pv; return std::max(0.0, ev) + lenTie;
    };

    std::priority_queue<CollapseItem, std::vector<CollapseItem>, std::greater<CollapseItem>> pq;
    for (uint32_t ti = 0; ti < nT; ++ti) {
        const auto& t = mesh.tris[ti];
        for (int k = 0; k < 3; ++k) {
            uint32_t u = t[k], v = t[(k + 1) % 3];
            if (u < v) {
                Vec3 bp;
                double c = evalEdge(u, v, bp);
                if (c <= maxError) pq.push({c, u, v, 0, 0, bp});
            }
        }
    }

    size_t curTris = nT;
    std::vector<uint32_t> nU, nVlist;
    nU.reserve(32); nVlist.reserve(32);

    while (!pq.empty() && curTris > targetTris) {
        CollapseItem it = pq.top(); pq.pop();
        if (it.cost > maxError) break;
        uint32_t u = it.u, v = it.v;
        if (vDeleted[u] || vDeleted[v] || vVer[u] != it.verU || vVer[v] != it.verV) continue;
        if (vTris[u].size() + vTris[v].size() > 22) continue;

        nU.clear(); nVlist.clear();
        int sharedTris = 0;
        for (uint32_t ti : vTris[u]) {
            if (tDeleted[ti]) continue;
            const auto& t = mesh.tris[ti];
            if (t[0] == v || t[1] == v || t[2] == v) sharedTris++;
            for (int k = 0; k < 3; ++k) if (t[k] != u && t[k] != v) nU.push_back(t[k]);
        }
        if (sharedTris != 2) continue;

        for (uint32_t ti : vTris[v]) {
            if (tDeleted[ti]) continue;
            const auto& t = mesh.tris[ti];
            for (int k = 0; k < 3; ++k) if (t[k] != u && t[k] != v) nVlist.push_back(t[k]);
        }
        std::sort(nU.begin(), nU.end()); nU.erase(std::unique(nU.begin(), nU.end()), nU.end());
        std::sort(nVlist.begin(), nVlist.end()); nVlist.erase(std::unique(nVlist.begin(), nVlist.end()), nVlist.end());

        int commonNeighbors = 0;
        for (size_t i = 0, j = 0; i < nU.size() && j < nVlist.size(); ) {
            if (nU[i] == nVlist[j]) { commonNeighbors++; i++; j++; }
            else if (nU[i] < nVlist[j]) i++;
            else j++;
        }
        if (commonNeighbors != 2) continue;

        bool flip = false;
        auto checkFlip = [&](uint32_t vert) {
            for (uint32_t ti : vTris[vert]) {
                if (tDeleted[ti]) continue;
                const auto& t = mesh.tris[ti];
                if ((t[0] == u || t[1] == u || t[2] == u) && (t[0] == v || t[1] == v || t[2] == v)) continue;
                Vec3 a = mesh.verts[t[0]], b = mesh.verts[t[1]], c = mesh.verts[t[2]];
                Vec3 oldN = cross(b - a, c - a);
                Vec3 na = (t[0] == u || t[0] == v) ? it.pos : a;
                Vec3 nb = (t[1] == u || t[1] == v) ? it.pos : b;
                Vec3 nc = (t[2] == u || t[2] == v) ? it.pos : c;
                Vec3 newN = cross(nb - na, nc - na);
                float oldL = length(oldN), newL = length(newN);
                if (newL < 1e-7f || (oldL > 1e-7f && dot(oldN, newN) < 0.25f * oldL * newL)) {
                    flip = true; return;
                }
            }
        };
        checkFlip(u);
        if (!flip) checkFlip(v);
        if (flip) continue;

        mesh.verts[u] = it.pos;
        Q[u] = Q[u] + Q[v];
        vDeleted[v] = 1;
        vVer[u]++;

        for (uint32_t ti : vTris[v]) {
            if (tDeleted[ti]) continue;
            auto& t = mesh.tris[ti];
            if (t[0] == u || t[1] == u || t[2] == u) { tDeleted[ti] = 1; curTris--; }
            else {
                for (int k = 0; k < 3; ++k) if (t[k] == v) t[k] = u;
                vTris[u].push_back(ti);
            }
        }
        vTris[v].clear();

        size_t w = 0;
        for (size_t k = 0; k < vTris[u].size(); ++k)
            if (!tDeleted[vTris[u][k]]) vTris[u][w++] = vTris[u][k];
        vTris[u].resize(w);

        nU.clear();
        for (uint32_t ti : vTris[u]) {
            const auto& t = mesh.tris[ti];
            for (int k = 0; k < 3; ++k) if (t[k] != u) nU.push_back(t[k]);
        }
        std::sort(nU.begin(), nU.end()); nU.erase(std::unique(nU.begin(), nU.end()), nU.end());
        for (uint32_t nb : nU) {
            if (vDeleted[nb]) continue;
            Vec3 bp;
            double c = evalEdge(u, nb, bp);
            if (c <= maxError) pq.push({c, u, nb, vVer[u], vVer[nb], bp});
        }
    }

    std::vector<uint32_t> remap(nV, UINT32_MAX);
    std::vector<Vec3> newVerts; newVerts.reserve(nV);
    std::vector<std::array<uint32_t, 3>> newTris; newTris.reserve(curTris);
    for (size_t ti = 0; ti < nT; ++ti) {
        if (tDeleted[ti]) continue;
        auto t = mesh.tris[ti];
        for (int k = 0; k < 3; ++k) {
            if (remap[t[k]] == UINT32_MAX) {
                remap[t[k]] = (uint32_t)newVerts.size();
                newVerts.push_back(mesh.verts[t[k]]);
            }
            t[k] = remap[t[k]];
        }
        if (t[0] != t[1] && t[1] != t[2] && t[2] != t[0]) newTris.push_back(t);
    }
    mesh.verts.swap(newVerts);
    mesh.tris.swap(newTris);
    std::cout << "Simplified: " << mesh.verts.size() << " verts, " << mesh.tris.size() << " tris\n" << std::flush;
}

static void writeBinarySTL(const Mesh& mesh, const std::string& path) {
    std::ofstream out(path, std::ios::binary);
    char header[80] = {};
    std::string tag = "Medieval Castle Sliding Gate Block (watertight 2-manifold)";
    std::copy(tag.begin(), tag.end(), header);
    out.write(header, 80);
    uint32_t nTris = (uint32_t)mesh.tris.size();
    out.write(reinterpret_cast<const char*>(&nTris), 4);
    for (const auto& t : mesh.tris) {
        const Vec3& a = mesh.verts[t[0]];
        const Vec3& b = mesh.verts[t[1]];
        const Vec3& c = mesh.verts[t[2]];
        Vec3 n = normalize(cross(b - a, c - a));
        float buf[12] = {n.x, n.y, n.z, a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z};
        out.write(reinterpret_cast<const char*>(buf), 48);
        uint16_t attr = 0;
        out.write(reinterpret_cast<const char*>(&attr), 2);
    }
    out.close();
}

int main(int argc, char** argv) {
    std::string outPath = (argc > 1) ? argv[1] : "/home/pollen/drawings/castle/front_gate_block.stl";
    float voxelH = (argc > 2) ? std::stof(argv[2]) : 0.16f;
    size_t targetTris = (argc > 3) ? (size_t)std::stoul(argv[3]) : 160000;

    std::cout << "Sculpting medieval sliding gate block (voxel h = " << voxelH << " mm)...\n" << std::flush;
    Mesh mesh = extractWatertightMesh(voxelH);
    std::cout << "Extracted: " << mesh.verts.size() << " verts, " << mesh.tris.size() << " tris\n";
    simplifyManifoldQEM(mesh, targetTris, 0.05);

    writeBinarySTL(mesh, outPath);
    std::cout << "Wrote " << outPath << "\n";
    return 0;
}
