/* Shared by render.c and read by pack_world.py (keep "#define NAME number"). */
#define VIEWS 32     /* camera angles */
#define W 768        /* size of one pre-rendered view, multiples of 16 and 8 */
#define H 400
#define F 800        /* focal length in pixels */
#define TOP 80       /* rows cut between the true horizon and the view */
#define CAMR 26      /* camera orbit radius, world units (hero = 1 unit tall) */
#define CAMY 9.5     /* camera height */
#define SKYD 46      /* the water stops at this depth, painted sky above */
#define ISLE 9.7     /* island radius */
#define SIZES 16     /* sprite sizes */
#define SMIN 20      /* pixels per world unit of the smallest and largest size */
#define SMAX 52
#define DIRS 8       /* hero directions */
#define POSES 4      /* stand, walk A, walk B, jump */
#define GFR 4       /* coin: frames of half a turn */
#define SW 48        /* sprite canvas, feet at (SW/2, SH-2) */
#define SH 72
#define HMN 256      /* height map side, HMS cells per world unit */
#define HMS 12
