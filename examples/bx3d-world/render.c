/* BX3D-ST world: offline renderer of an original island seen from VIEWS
 * camera angles, plus the hero sprites and the height map. Host tool.
 *   render OUTDIR
 * Writes views.rgb (VIEWS x H x W x 3), views.dep (uint16, depth x 256),
 * height.bin (HMN x HMN bytes, (h + 0.5) x 32, 255 = wall),
 * coins.rgba (SIZES x GFR pictures like the hero's: the coin to collect),
 * sprites.rgba (SIZES x DIRS x POSES x SH x SW x 4) and gem.rgba (SIZES).
 *
 * Projection: the image plane is vertical (shifted lens), so with
 *   u = x cos A - z sin A,  v = x sin A + z cos A,  d = CAMR - v
 *   screen x = W/2 + F u / d      screen y = F (CAMY - y) / d - TOP
 * the Atari projects any 3D point with one table lookup and two multiplies,
 * and a vertical object keeps its proportions: scale = F / d. */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "scene.h"

typedef struct { float x, y, z; } V;
static V v3(float x, float y, float z) { V r = {x, y, z}; return r; }
static V add(V a, V b) { return v3(a.x+b.x, a.y+b.y, a.z+b.z); }
static V mul(V a, float k) { return v3(a.x*k, a.y*k, a.z*k); }
static float dot(V a, V b) { return a.x*b.x + a.y*b.y + a.z*b.z; }
static V norm(V a) { return mul(a, 1/sqrtf(dot(a, a))); }
static V mixc(V a, V b, float t) { return add(mul(a, 1-t), mul(b, t)); }
static float clampf(float x, float a, float b) { return x < a ? a : x > b ? b : x; }
static float ss(float a, float b, float x) { x = clampf((x-a)/(b-a), 0, 1); return x*x*(3-2*x); }

/* ---- terrain ---------------------------------------------------------- */
static float gauss(float x, float z, float cx, float cz, float r, float h)
{ float dx = x-cx, dz = z-cz; return h*expf(-(dx*dx+dz*dz)/(r*r)); }
static float river(float z) { return 1.0f + 1.5f*sinf(z*0.42f+0.6f) + 0.10f*z; }
static float shore(float x, float z)
{ float a = atan2f(z, x); return ISLE + 0.35f*sinf(3*a+1) + 0.25f*sinf(7*a); }

static float terrain0(float x, float z)
{
    float r = sqrtf(x*x+z*z), sh = shore(x, z);
    float h = 0.50f + 0.16f*sinf(x*0.9f+1)*sinf(z*0.8f)
        + gauss(x,z,-5.5f,-3.5f,2.4f,2.1f) + gauss(x,z,5.8f,-4.2f,2.1f,1.5f)
        + gauss(x,z,-4.8f,4.6f,1.9f,1.1f) + gauss(x,z,6.0f,3.6f,2.3f,1.7f)
        + gauss(x,z,-1.2f,-7.0f,1.6f,0.9f);
    float w = fabsf(x-river(z));
    h = h*ss(0.55f, 1.7f, w) - 0.25f*(1-ss(0.45f, 0.95f, w));      /* river */
    { float p = sqrtf((x+1.8f)*(x+1.8f)+(z-1.4f)*(z-1.4f));        /* pond */
      h = h*ss(0.8f, 1.8f, p) - 0.25f*(1-ss(0.6f, 1.1f, p)); }
    h = h*ss(sh+0.1f, sh-1.3f, r) - 0.7f*ss(sh-0.5f, sh+0.8f, r);
    return h;
}
#define GN 1024
#define GR 13.0f
static float grid[GN+1][GN+1];
static float terrain(float x, float z)
{
    float fx = (x+GR)*(GN/(2*GR)), fz = (z+GR)*(GN/(2*GR));
    int i, j;
    if (fx < 0 || fz < 0 || fx >= GN || fz >= GN) return -0.7f;
    i = (int)fx; j = (int)fz; fx -= i; fz -= j;
    return (grid[j][i]*(1-fx)+grid[j][i+1]*fx)*(1-fz) + (grid[j+1][i]*(1-fx)+grid[j+1][i+1]*fx)*fz;
}

/* ---- primitives: ellipsoids and cone frusta --------------------------- */
typedef struct { int kind; V c, r; float y0, y1, r0, r1; int mat; } Prim;
enum { ELL, CONE };
enum { M_LEAF, M_PINE, M_WOOD, M_ROCK, M_ROCKTOP, M_TOWER, M_ROOF, M_GLASS,
       M_SUIT, M_WHITE, M_VISOR, M_PACK, M_BOOT, M_GEM };
typedef struct { Prim p[200]; int n; } Scene;
static Scene world;

static Prim *ell(Scene *s, V c, V r, int mat)
{ Prim *p = &s->p[s->n++]; p->kind = ELL; p->c = c; p->r = r; p->mat = mat; return p; }
static Prim *cone(Scene *s, float x, float z, float y0, float y1, float r0, float r1, int mat)
{ Prim *p = &s->p[s->n++]; p->kind = CONE; p->c = v3(x,0,z); p->y0 = y0; p->y1 = y1; p->r0 = r0; p->r1 = r1; p->mat = mat; return p; }

static float hit(const Prim *p, V o, V d, V *n)
{
    float best = 1e9f;
    if (p->kind == ELL) {
        V a = v3((o.x-p->c.x)/p->r.x, (o.y-p->c.y)/p->r.y, (o.z-p->c.z)/p->r.z);
        V b = v3(d.x/p->r.x, d.y/p->r.y, d.z/p->r.z);
        float A = dot(b,b), B = dot(a,b), C = dot(a,a)-1, D = B*B-A*C, t;
        if (D < 0) return best;
        t = (-B-sqrtf(D))/A;
        if (t < 1e-3f) return best;
        a = add(a, mul(b, t));
        *n = norm(v3(a.x/p->r.x, a.y/p->r.y, a.z/p->r.z));
        return t;
    } else {
        float k = (p->r1-p->r0)/(p->y1-p->y0), ox = o.x-p->c.x, oz = o.z-p->c.z;
        float q = p->r0+k*(o.y-p->y0), e = k*d.y;
        float A = d.x*d.x+d.z*d.z-e*e, B = ox*d.x+oz*d.z-q*e, C = ox*ox+oz*oz-q*q, D = B*B-A*C;
        if (D >= 0 && fabsf(A) > 1e-9f) {
            float sq = sqrtf(D); int i;
            for (i = 0; i < 2; i++) {
                float t = (-B+(i ? sq : -sq))/A, y = o.y+t*d.y;
                if (t > 1e-3f && t < best && y >= p->y0 && y <= p->y1 && p->r0+k*(y-p->y0) >= 0) {
                    best = t; *n = norm(v3(ox+t*d.x, -k*(p->r0+k*(y-p->y0)), oz+t*d.z));
                }
            }
        }
        if (fabsf(d.y) > 1e-9f) {       /* top cap */
            float t = (p->y1-o.y)/d.y, x = ox+t*d.x, z = oz+t*d.z;
            if (t > 1e-3f && t < best && x*x+z*z <= p->r1*p->r1) { best = t; *n = v3(0,1,0); }
        }
        return best;
    }
}

static const struct { float x, z, s; } trees[] = {
    {-7.2f,-1.2f,1.0f},{-3.2f,-5.2f,1.15f},{4.6f,-1.8f,1.0f},{7.4f,-1.5f,0.9f},{3.9f,6.6f,1.05f},
    {-1.6f,7.2f,0.95f},{-7.4f,2.6f,1.1f},{7.6f,1.2f,0.85f},{-2.9f,4.0f,0.8f},{3.4f,-7.3f,1.0f} };
static const struct { float x, z, s; } pines[] = {
    {-6.4f,-5.6f,1.0f},{-4.6f,-6.9f,1.2f},{-7.9f,-3.4f,0.9f},{5.2f,-6.4f,1.2f},{7.2f,-4.6f,1.0f},
    {6.4f,5.9f,1.1f},{-5.9f,6.2f,1.2f},{-0.6f,-8.3f,1.0f},{0.3f,-4.6f,0.9f},{-4.2f,0.2f,0.9f} };
/* Flat-topped rocks: the platforms. top = height above the ground. */
static const struct { float x, z, r, top; } rocks[] = {
    {-3.2f,-1.8f,0.85f,0.9f},{-1.2f,-2.9f,0.75f,1.8f},{-3.3f,-3.4f,0.65f,1.8f},
    {4.9f,1.0f,0.90f,0.9f},{6.1f,-0.3f,0.70f,1.8f},{0.0f,4.6f,0.80f,1.0f},{-4.9f,2.6f,0.65f,1.0f} };
#define N(a) ((int)(sizeof(a)/sizeof(a[0])))
#define LHX 7.0f
#define LHZ 3.6f

static void build(void)
{
    int i, j;
    for (j = 0; j <= GN; j++) for (i = 0; i <= GN; i++)
        grid[j][i] = terrain0(i*(2*GR/GN)-GR, j*(2*GR/GN)-GR);
    for (i = 0; i < N(trees); i++) {
        float x = trees[i].x, z = trees[i].z, s = trees[i].s, g = terrain(x, z);
        cone(&world, x, z, g-0.3f, g+1.2f*s, 0.17f*s, 0.12f*s, M_WOOD);
        ell(&world, v3(x, g+1.75f*s, z), v3(0.95f*s, 0.90f*s, 0.95f*s), M_LEAF);
        ell(&world, v3(x+0.35f*s, g+2.35f*s, z-0.15f*s), v3(0.62f*s, 0.55f*s, 0.62f*s), M_LEAF);
    }
    for (i = 0; i < N(pines); i++) {
        float x = pines[i].x, z = pines[i].z, s = pines[i].s, g = terrain(x, z);
        cone(&world, x, z, g-0.3f, g+0.7f*s, 0.13f*s, 0.12f*s, M_WOOD);
        for (j = 0; j < 3; j++)
            cone(&world, x, z, g+(0.55f+0.6f*j)*s, g+(1.55f+0.62f*j)*s, (0.78f-0.17f*j)*s, 0.02f, M_PINE);
    }
    for (i = 0; i < N(rocks); i++) {
        float x = rocks[i].x, z = rocks[i].z, r = rocks[i].r, g = terrain(x, z), t = g+rocks[i].top;
        cone(&world, x, z, g-0.6f, t-0.18f, r*0.80f, r*0.90f, M_ROCK);
        cone(&world, x, z, t-0.18f, t, r, r*0.96f, M_ROCKTOP);
    }
    { float g = terrain(LHX, LHZ);
      cone(&world, LHX, LHZ, g-0.4f, g+2.4f, 0.60f, 0.42f, M_TOWER);
      cone(&world, LHX, LHZ, g+2.4f, g+2.52f, 0.60f, 0.60f, M_ROCK);
      cone(&world, LHX, LHZ, g+2.5f, g+2.95f, 0.33f, 0.33f, M_GLASS);
      cone(&world, LHX, LHZ, g+2.95f, g+3.5f, 0.50f, 0.02f, M_ROOF); }
}

/* Solid height for the game: ground, rock tops; trunks, tower and sea are walls (99). */
static float solid(float x, float z)
{
    float h = terrain(x, z), r = sqrtf(x*x+z*z); int i;
    if (r > shore(x, z)-0.75f) return 99;
    if (h < -0.22f) h = -0.22f;      /* the river and the pond can be waded */
#define DISC(cx,cz,rad,top) { float dx = x-(cx), dz = z-(cz); if (dx*dx+dz*dz < (rad)*(rad) && (top) > h) h = (top); }
    for (i = 0; i < N(rocks); i++) DISC(rocks[i].x, rocks[i].z, rocks[i].r+0.05f, terrain(rocks[i].x, rocks[i].z)+rocks[i].top)
    for (i = 0; i < N(trees); i++) DISC(trees[i].x, trees[i].z, 0.34f, 99)
    for (i = 0; i < N(pines); i++) DISC(pines[i].x, pines[i].z, 0.36f, 99)
    DISC(LHX, LHZ, 0.82f, 99)
    return h;
}

/* ---- shading ---------------------------------------------------------- */
static const V SUN = { -0.52f, 0.72f, 0.46f };
static V rgb(int r, int g, int b) { return v3(r/255.f, g/255.f, b/255.f); }
static float hash(int x, int z) { unsigned n = (unsigned)x*374761393u+(unsigned)z*668265263u; n = (n^(n>>13))*1274126177u; return ((n^(n>>16))&0xffff)/65535.f; }
static float noise(float x, float z)
{ int i = (int)floorf(x), j = (int)floorf(z); float fx = ss(0,1,x-i), fz = ss(0,1,z-j);
  return (hash(i,j)*(1-fx)+hash(i+1,j)*fx)*(1-fz)+(hash(i,j+1)*(1-fx)+hash(i+1,j+1)*fx)*fz; }

static int shadowed(V p)
{
    V l = norm(SUN), n; int i; float t;
    for (i = 0; i < world.n; i++) if (hit(&world.p[i], p, l, &n) < 1e8f) return 1;
    for (t = 0.15f; t < 6; t += 0.15f) { V q = add(p, mul(l, t)); if (q.y > 4) break; if (terrain(q.x, q.z) > q.y) return 1; }
    return 0;
}
static V lit(V base, V n, float sh) { float k = dot(n, norm(SUN)); if (k < 0) k = 0; return mul(base, 0.42f+0.18f*n.y+0.62f*k*sh); }

static V material(int m, V p, V n)
{
    switch (m) {
    case M_LEAF: return mixc(rgb(60,160,40), rgb(120,200,50), noise(p.x*5+p.y*3, p.z*5));
    case M_PINE: return rgb(35,120,60);
    case M_WOOD: return rgb(135,85,40);
    case M_ROCK: return mixc(rgb(165,125,80), rgb(120,90,60), noise((p.x+p.z)*3, p.y*7));
    case M_ROCKTOP: return n.y > 0.7f ? rgb(235,205,135) : rgb(190,150,95);
    case M_TOWER: return fmodf(p.y+10, 1.0f) < 0.5f ? rgb(235,60,35) : rgb(255,255,255);
    case M_ROOF: return rgb(225,50,30);
    case M_GLASS: return rgb(255,225,130);
    case M_SUIT: return rgb(255,150,20);
    case M_WHITE: return rgb(255,255,255);
    case M_VISOR: return n.y > 0.45f ? rgb(150,220,255) : rgb(35,90,215);
    case M_PACK: return rgb(150,150,165);
    case M_BOOT: return rgb(225,45,15);
    case M_GEM: return rgb(255,200,30);
    }
    return v3(1,0,1);
}

/* Sky: depends on the compass direction only, so it turns with the camera. */
static V sky(float az, float t)
{
    float hill = 0.20f+0.07f*sinf(az*5+1)+0.05f*sinf(az*11)+0.03f*sinf(az*23+2);
    float cl = sinf(az*3+t*5)+0.6f*sinf(az*7-t*9+1)+0.4f*sinf(az*13+t*14);
    V c = mixc(rgb(205,235,255), rgb(90,165,250), clampf((t-0.15f)/0.85f, 0, 1));
    if (t > 0.42f && cl > 0.75f) c = mixc(c, rgb(255,255,255), clampf((cl-0.75f)*3, 0, 1));
    if (t < hill) c = mixc(rgb(150,205,215), rgb(95,170,160), clampf(t/hill, 0, 1));
    return c;
}

static V trace(V o, V d, float az, float ys, float *dep)
{
    float best = 1e9f, sw = -o.y/d.y, s; V n = {0,1,0}, m, p, c; int i, mat = -1;
    for (i = 0; i < world.n; i++) { float t = hit(&world.p[i], o, d, &m); if (t < best) { best = t; n = m; mat = world.p[i].mat; } }
    for (s = (o.y-4.5f)/-d.y; s < sw && s < best; s += 0.04f) {
        if (terrain(o.x+s*d.x, o.z+s*d.z) >= o.y+s*d.y) {
            float a = s-0.04f, b = s; int k;
            for (k = 0; k < 8; k++) { float q = (a+b)/2; if (terrain(o.x+q*d.x, o.z+q*d.z) >= o.y+q*d.y) b = q; else a = q; }
            if (b < best) { best = b; mat = -2; }
            break;
        }
    }
    if (best > sw) {                                     /* water, then sky */
        float yh = F*CAMY/SKYD-TOP;                      /* screen row where the water stops */
        if (sw > SKYD || sw < 0) { *dep = 200; return sky(az, (yh-ys)/yh); }
        p = add(o, mul(d, sw)); *dep = sw;
        { float g = terrain(p.x, p.z), w = noise(p.x*2.2f+7, p.z*4.5f)*0.6f+noise(p.x*5, p.z*9)*0.4f;
          c = mixc(rgb(25,75,185), rgb(50,120,235), clampf(w*1.3f,0,1));
          if (w > 0.74f) c = rgb(130,205,250);
          if (g > -0.13f) c = mixc(c, rgb(225,245,255), ss(-0.13f,-0.02f,g));
          if (sw < 40 && shadowed(v3(p.x,0.02f,p.z))) c = mul(c, 0.62f);
          c = mixc(c, rgb(150,205,235), ss(30, SKYD, sw)); }
        return c;
    }
    p = add(o, mul(d, best)); *dep = best;
    if (mat == -2) {
        float e = 0.03f; int chk;
        n = norm(v3(terrain(p.x-e,p.z)-terrain(p.x+e,p.z), 2*e, terrain(p.x,p.z-e)-terrain(p.x,p.z+e)));
        chk = ((int)floorf(p.x/1.6f+20)+(int)floorf(p.z/1.6f+20))&1;       /* fields: a depth cue */
        c = mixc(chk ? rgb(160,220,55) : rgb(95,185,25), rgb(70,150,30), 0.35f*noise(p.x*2.3f, p.z*2.3f));
        c = mixc(rgb(245,215,140), c, ss(0.10f, 0.24f, p.y+0.06f*noise(p.x*4,p.z*4)));   /* beaches */
        if (n.y < 0.72f) c = mixc(c, rgb(150,105,60), 0.7f);
    } else c = material(mat, p, n);
    return lit(c, n, shadowed(add(p, mul(n, 0.02f))) ? 0.15f : 1);
}

static unsigned char b8(float x) { return (unsigned char)(clampf(x,0,1)*255+0.5f); }
static FILE *out(const char *dir, const char *name)
{ char path[600]; snprintf(path, sizeof path, "%s/%s", dir, name); return fopen(path, "wb"); }

static void views(const char *dir)
{
    unsigned char *img = malloc((size_t)W*H*3*VIEWS); unsigned short *dep = malloc((size_t)W*H*2*VIEWS);
    int job; FILE *f;
    #pragma omp parallel for schedule(dynamic)
    for (job = 0; job < VIEWS*H; job++) {
        int k = job/H, y = job%H, x, a, b;
        float A = k*(2*(float)M_PI/VIEWS), sa = sinf(A), ca = cosf(A);
        V o = v3(CAMR*sa, CAMY, CAMR*ca);
        for (x = 0; x < W; x++) {
            V c = {0,0,0}; float dd = 0; size_t q = (size_t)job*W+x;
            for (b = 0; b < 2; b++) for (a = 0; a < 2; a++) {
                float u = (x+0.25f+0.5f*a-W/2)/F, e = -(y+0.25f+0.5f*b+TOP)/F, t;
                /* forward = (-sa,0,-ca), right = (ca,0,-sa): t is the depth along forward */
                c = add(c, trace(o, v3(-sa+u*ca, e, -ca-u*sa), A-atanf(u), y+0.5f, &t));
                if (a == 0 && b == 0) dd = t;
            }
            img[q*3] = b8(c.x/4); img[q*3+1] = b8(c.y/4); img[q*3+2] = b8(c.z/4);
            dep[q] = (unsigned short)(dd > 255 ? 65535 : dd*256);
        }
    }
    f = out(dir, "views.rgb"); fwrite(img, 1, (size_t)W*H*3*VIEWS, f); fclose(f);
    f = out(dir, "views.dep"); fwrite(dep, 2, (size_t)W*H*VIEWS, f); fclose(f);
}

/* ---- sprites ---------------------------------------------------------- */
static void hero(Scene *s, int pose)
{
    float l = pose == 1 ? 0.17f : pose == 2 ? -0.17f : 0, up = pose == 3 ? 0.06f : 0;
    float arm = pose == 3 ? 0.20f : 0, tuck = pose == 3 ? 0.07f : 0;
    s->n = 0;
    ell(s, v3( 0.12f, 0.20f+tuck, l), v3(0.085f,0.17f,0.095f), M_WHITE);
    ell(s, v3(-0.12f, 0.20f+tuck,-l), v3(0.085f,0.17f,0.095f), M_WHITE);
    ell(s, v3( 0.12f, 0.07f+tuck+(l>0?0.04f:0), l*1.25f+0.04f), v3(0.10f,0.075f,0.15f), M_BOOT);
    ell(s, v3(-0.12f, 0.07f+tuck+(l<0?0.04f:0),-l*1.25f+0.04f), v3(0.10f,0.075f,0.15f), M_BOOT);
    ell(s, v3(0,0.43f+up,0), v3(0.23f,0.21f,0.18f), M_SUIT);
    ell(s, v3( 0.28f,0.44f+up+arm,-l*0.8f), v3(0.08f,0.14f,0.09f), M_SUIT);
    ell(s, v3(-0.28f,0.44f+up+arm, l*0.8f), v3(0.08f,0.14f,0.09f), M_SUIT);
    ell(s, v3(0,0.46f+up,-0.20f), v3(0.17f,0.18f,0.10f), M_PACK);
    ell(s, v3(0,0.76f+up,0), v3(0.28f,0.25f,0.26f), M_WHITE);
    ell(s, v3(0,0.75f+up,0.09f), v3(0.215f,0.155f,0.21f), M_VISOR);
}

static void sprite(const Scene *s, float px, float A, unsigned char (*img)[SW][4])
{
    float sa = sinf(A), ca = cosf(A), tilt = CAMY/(float)CAMR; int x, y, a, b, i;
    for (y = 0; y < SH; y++) for (x = 0; x < SW; x++) {
        V c = {0,0,0}; int cov = 0;
        for (b = 0; b < 3; b++) for (a = 0; a < 3; a++) {
            float u = (x-SW/2+(a+0.5f)/3)/px, e = (SH-2-y-(b+0.5f)/3)/px, best = 1e9f; V n = {0,1,0}, m; int mat = 0;
            V d = v3(-sa, -tilt, -ca), o = v3(u*ca+4*sa, e+4*tilt, -u*sa+4*ca);
            for (i = 0; i < s->n; i++) { float t = hit(&s->p[i], o, d, &m); if (t < best) { best = t; n = m; mat = s->p[i].mat; } }
            if (best < 1e8f) {
                /* light in screen space (from the upper left, in front) so that it looks right from every side */
                float right = n.x*ca-n.z*sa, front = n.x*sa+n.z*ca;
                V q = add(o, mul(d, best));
                c = add(c, mul(material(mat, q, n), clampf(0.62f+0.30f*n.y-0.18f*right+0.20f*front, 0.35f, 1.0f))); cov++;
            }
        }
        memset(img[y][x], 0, 4);
        if (cov >= 5) { img[y][x][0] = b8(c.x/cov); img[y][x][1] = b8(c.y/cov); img[y][x][2] = b8(c.z/cov); img[y][x][3] = 255; }
    }
}

static void sprites(const char *dir)
{
    static unsigned char img[SIZES][DIRS][POSES][SH][SW][4];
    int job; FILE *f;
    #pragma omp parallel for schedule(dynamic)
    for (job = 0; job < SIZES*DIRS*POSES; job++) {
        int z = job/(DIRS*POSES), r = job/POSES%DIRS, p = job%POSES; Scene s;
        hero(&s, p);
        sprite(&s, SMIN*powf(SMAX/(float)SMIN, z/(float)(SIZES-1)), r*2*(float)M_PI/DIRS, img[z][r][p]);
    }
    f = out(dir, "sprites.rgba"); fwrite(img, 1, sizeof img, f); fclose(f);
}

/* The coin to collect: a thick disc standing on its edge, seen through half a turn. */
static void coins(const char *dir)
{
    static unsigned char img[SIZES][GFR][SH][SW][4];
    int job; FILE *f;
    #pragma omp parallel for schedule(dynamic)
    for (job = 0; job < SIZES*GFR; job++) {
        int z = job/GFR, r = job%GFR; Scene s;
        s.n = 0;
        ell(&s, v3(0,0.27f,0), v3(0.25f,0.25f,0.075f), M_GEM);
        sprite(&s, SMIN*powf(SMAX/(float)SMIN, z/(float)(SIZES-1)), r*(float)M_PI/GFR, img[z][r]);
    }
    f = out(dir, "coins.rgba"); fwrite(img, 1, sizeof img, f); fclose(f);
}

int main(int argc, char **argv)
{
    static unsigned char hm[HMN][HMN]; FILE *f; int i, j;
    if (argc < 2) return 1;
    build();
    for (j = 0; j < HMN; j++) for (i = 0; i < HMN; i++) {
        float h = solid((i-HMN/2+0.5f)/HMS, (j-HMN/2+0.5f)/HMS);
        hm[j][i] = h > 50 ? 255 : (unsigned char)clampf((h+0.5f)*32+0.5f, 0, 254);
    }
    f = out(argv[1], "height.bin"); fwrite(hm, 1, sizeof hm, f); fclose(f);
    sprites(argv[1]);
    coins(argv[1]);
    if (argc > 2) return 0;          /* "render DIR quick": no views */
    views(argv[1]);
    return 0;
}
